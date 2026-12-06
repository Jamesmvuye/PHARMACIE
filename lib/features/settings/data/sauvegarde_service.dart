import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:pharmagest/features/settings/data/ouvrir_copie.dart'
    if (dart.library.ffi) 'package:pharmagest/features/settings/data/ouvrir_copie_native.dart';
import 'package:path/path.dart' as p;
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';

/// Extension des fichiers de sauvegarde manuelle (base SQLite complète).
const extensionSauvegarde = 'pgsauv';

/// Nom proposé : pharmagest_2026-12-05.pgsauv
String nomFichierSauvegarde(DateTime jour) =>
    'pharmagest_${jour.year.toString().padLeft(4, '0')}-'
    '${jour.month.toString().padLeft(2, '0')}-'
    '${jour.day.toString().padLeft(2, '0')}.$extensionSauvegarde';

/// Fichier déposé à côté de la base : remplacé au PROCHAIN démarrage, avant
/// l'ouverture (on ne remplace jamais une base ouverte).
String cheminRestaurationEnAttente(String cheminBase) =>
    '$cheminBase.restauration';

enum MotifSauvegarde {
  /// Propriétaire uniquement.
  interdite,

  /// Ce n'est pas une base SQLite.
  fichierInvalide,

  /// Base SQLite sans pharmacie PharmaGest.
  pasPharmaGest,

  /// Sauvegarde faite par une version plus récente du logiciel.
  versionPlusRecente,
}

class SauvegardeRefuseeException implements Exception {
  const SauvegardeRefuseeException(this.motif);
  final MotifSauvegarde motif;
  @override
  String toString() => 'SauvegardeRefuseeException(${motif.name})';
}

/// Résumé d'une sauvegarde préparée pour la restauration.
class ApercuSauvegarde {
  const ApercuSauvegarde({
    required this.nomPharmacie,
    required this.nombreVentes,
    required this.nombreProduits,
  });
  final String nomPharmacie;
  final int nombreVentes;
  final int nombreProduits;
}

/// Sauvegarde et restauration MANUELLES (fichier sur clé USB, carte SD,
/// e-mail…), indépendantes de la sauvegarde en ligne.
class SauvegardeService {
  SauvegardeService(this._db);
  final AppDatabase _db;

  void _verifier(Utilisateur acteur) {
    if (!aLaPermission(acteur.role, Permission.gererLicence)) {
      throw const SauvegardeRefuseeException(MotifSauvegarde.interdite);
    }
  }

  /// Copie cohérente de la base (VACUUM INTO : compacte, sans fichier WAL),
  /// même pendant l'utilisation. Renvoie le chemin écrit.
  Future<String> exporter(
    String destination, {
    required Utilisateur acteur,
  }) async {
    _verifier(acteur);
    final fichier = File(destination);
    if (fichier.existsSync()) fichier.deleteSync();
    await _db.journalAuditDao.enregistrer(
      action: ActionsAudit.sauvegarde,
      nomTable: 'parametres',
      utilisateurId: acteur.id,
      nouvelleValeur: jsonEncode({'fichier': p.basename(destination)}),
    );
    await _db.customStatement('VACUUM INTO ?', [destination]);
    return destination;
  }

  /// Vérifie [source], la met à niveau, garde les réglages de CET appareil
  /// (imprimante, identifiant…) et la dépose pour le prochain démarrage.
  /// La base actuelle n'est pas touchée avant le redémarrage.
  Future<ApercuSauvegarde> preparerRestauration(
    String source, {
    required String cheminBase,
    required Utilisateur acteur,
  }) async {
    _verifier(acteur);
    _verifierEntete(File(source));
    final attente = File(cheminRestaurationEnAttente(cheminBase));
    if (attente.existsSync()) attente.deleteSync();
    File(source).copySync(attente.path);

    // Réglages de cet appareil, à recopier dans la base restaurée.
    final reglages = await _db.select(_db.reglagesAppareil).get();
    final pharmacieActuelle = await _db.parametresDao.obtenir();

    final copie = AppDatabase(ouvrirCopieBase(attente.path));
    ApercuSauvegarde? apercu;
    Object? erreur;
    try {
      final pharmacie = await copie.parametresDao.obtenir();
      if (pharmacie == null) {
        throw const SauvegardeRefuseeException(MotifSauvegarde.pasPharmaGest);
      }
      final memePharmacie = pharmacie.id == pharmacieActuelle?.id;
      await copie.transaction(() async {
        await copie.delete(copie.reglagesAppareil).go();
        for (final r in reglages) {
          // Curseurs remis à zéro : tout est revérifié avec le serveur.
          if (r.cle.startsWith('sync.curseur.') ||
              r.cle == 'sync.derniere' ||
              r.cle == cleApplicationSync) {
            continue;
          }
          // Autre pharmacie : l'appareil n'est plus lié au compte en ligne.
          if (!memePharmacie && r.cle.startsWith('sync.')) continue;
          await copie.into(copie.reglagesAppareil).insert(r);
        }
        // L'auteur n'existe peut-être pas dans la sauvegarde (compte créé
        // après) : l'entrée reste alors sans auteur, avec son nom en clair.
        final auteurConnu = await copie.utilisateursDao.parId(acteur.id);
        await copie.journalAuditDao.enregistrer(
          action: ActionsAudit.restauration,
          nomTable: 'parametres',
          enregistrementId: pharmacie.id,
          utilisateurId: auteurConnu?.id,
          nouvelleValeur: jsonEncode({
            'fichier': p.basename(source),
            'par': acteur.nom,
          }),
        );
      });
      Future<int> compter(String table) async =>
          (await copie
                  .customSelect(
                    'SELECT COUNT(*) AS n FROM $table WHERE deleted = 0',
                  )
                  .getSingle())
              .read<int>('n');
      apercu = ApercuSauvegarde(
        nomPharmacie: pharmacie.nomPharmacie,
        nombreVentes: await compter('ventes'),
        nombreProduits: await compter('produits'),
      );
    } catch (e) {
      erreur = e;
    } finally {
      await copie.close();
    }
    if (erreur != null || apercu == null) {
      _supprimer(attente);
      throw erreur is SauvegardeRefuseeException
          ? erreur
          : const SauvegardeRefuseeException(MotifSauvegarde.pasPharmaGest);
    }
    return apercu;
  }

  /// En-tête SQLite (16 octets) et version du schéma (user_version, octets
  /// 60–63) lus sans ouvrir la base.
  void _verifierEntete(File f) {
    final Uint8List entete;
    try {
      final r = f.openSync();
      try {
        entete = r.readSync(100);
      } finally {
        r.closeSync();
      }
    } on FileSystemException {
      throw const SauvegardeRefuseeException(MotifSauvegarde.fichierInvalide);
    }
    if (entete.length < 100 ||
        ascii.decode(entete.sublist(0, 15), allowInvalid: true) !=
            'SQLite format 3') {
      throw const SauvegardeRefuseeException(MotifSauvegarde.fichierInvalide);
    }
    final version = ByteData.sublistView(entete, 60, 64).getUint32(0);
    if (version > _db.schemaVersion) {
      throw const SauvegardeRefuseeException(
        MotifSauvegarde.versionPlusRecente,
      );
    }
  }
}

void _supprimer(File f) {
  try {
    if (f.existsSync()) f.deleteSync();
  } on FileSystemException {
    // Le fichier sera écrasé à la prochaine tentative.
  }
}

bool restaurationEnAttente(String cheminBase) =>
    File(cheminRestaurationEnAttente(cheminBase)).existsSync();

/// Renonce à une restauration préparée (avant le redémarrage).
void annulerRestaurationEnAttente(String cheminBase) =>
    _supprimer(File(cheminRestaurationEnAttente(cheminBase)));

/// Appelé AVANT d'ouvrir la base : si une restauration attend, elle
/// remplace la base (l'ancienne est gardée en `.avant-restauration`).
/// Renvoie true si une restauration a été appliquée.
bool appliquerRestaurationEnAttente(String cheminBase) {
  final attente = File(cheminRestaurationEnAttente(cheminBase));
  if (!attente.existsSync()) return false;
  final base = File(cheminBase);
  if (base.existsSync()) {
    base.copySync('$cheminBase.avant-restauration');
    base.deleteSync();
  }
  for (final suffixe in const ['-wal', '-shm', '-journal']) {
    _supprimer(File('$cheminBase$suffixe'));
  }
  attente.renameSync(cheminBase);
  return true;
}
