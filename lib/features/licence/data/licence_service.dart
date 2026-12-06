import 'dart:async';
import 'dart:convert';

import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/exceptions.dart';
import 'package:pharmagest/core/licence/jeton_licence.dart';
import 'package:pharmagest/core/sync/serveur_sync.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum MotifLicence {
  /// Seul le propriétaire active la licence.
  interdite,

  /// La saisie n'a pas la forme PHG-XXXX-XXXX-XXXX.
  formatInvalide,

  /// Clé inconnue du serveur.
  inconnue,

  /// Clé déjà utilisée par une autre pharmacie.
  dejaUtilisee,
  desactivee,
  expiree,

  /// Réponse du serveur illisible ou signature invalide.
  reponseInvalide,

  /// Version compilée sans serveur ou sans clé publique de vérification.
  indisponible,
}

class LicenceRefuseeException implements Exception {
  const LicenceRefuseeException(this.motif);
  final MotifLicence motif;
  @override
  String toString() => 'LicenceRefuseeException(${motif.name})';
}

/// Vérification EN LIGNE, une seule fois : le serveur contrôle la clé, la
/// lie à la pharmacie et renvoie un jeton signé.
abstract interface class ServeurLicence {
  Future<String> activer({
    required String cle,
    required String pharmacieId,
    required String appareilId,
  });
}

/// Fonction Supabase `activer-licence` (supabase/functions/activer-licence).
class ServeurLicenceSupabase implements ServeurLicence {
  ServeurLicenceSupabase(this._client);
  final SupabaseClient _client;

  @override
  Future<String> activer({
    required String cle,
    required String pharmacieId,
    required String appareilId,
  }) async {
    final FunctionResponse reponse;
    try {
      reponse = await _client.functions
          .invoke(
            'activer-licence',
            body: {
              'cle': cle,
              'pharmacie_id': pharmacieId,
              'appareil_id': appareilId,
            },
          )
          .timeout(const Duration(seconds: 30));
    } on FunctionException catch (e) {
      throw ServeurRefus('${e.status} ${e.reasonPhrase ?? ''}'.trim());
    } on Exception catch (e) {
      throw ServeurInjoignable(e);
    }
    final data = reponse.data is String
        ? jsonDecode(reponse.data as String)
        : reponse.data;
    if (data is! Map) {
      throw const LicenceRefuseeException(MotifLicence.reponseInvalide);
    }
    final jeton = data['jeton'];
    if (jeton is String) return jeton;
    throw LicenceRefuseeException(switch (data['erreur']) {
      'inconnue' => MotifLicence.inconnue,
      'deja_utilisee' => MotifLicence.dejaUtilisee,
      'desactivee' => MotifLicence.desactivee,
      'expiree' => MotifLicence.expiree,
      _ => MotifLicence.reponseInvalide,
    });
  }
}

/// État affiché (Paramètres › Licence, caisse, tableau de bord).
class EtatLicence {
  const EtatLicence({
    required this.active,
    required this.ventesDuMois,
    this.cle,
    this.expireLe,
  });

  final bool active;
  final int ventesDuMois;
  final String? cle;
  final DateTime? expireLe;

  int get quota => quotaVentesGratuitParMois;
  int get restantes => (quota - ventesDuMois).clamp(0, quota);
}

class LicenceService {
  LicenceService(this._db, {required this.verificateur, this.serveur});

  final AppDatabase _db;
  final VerificateurLicence verificateur;

  /// null : pas de serveur configuré (activation impossible).
  final ServeurLicence? serveur;

  /// État LOCAL, sans connexion : la licence enregistrée est revérifiée
  /// (signature, pharmacie, échéance) à chaque lecture.
  Future<EtatLicence> etat({DateTime? maintenant}) async {
    final p = await _db.parametresDao.obtenir();
    final ventes = await _db.ventesDao.nombreVentesEnregistreesDuMois(
      mois: maintenant,
    );
    final jeton = p?.licenceCle;
    if (p == null || !p.licenceActive || jeton == null) {
      return EtatLicence(active: false, ventesDuMois: ventes);
    }
    final j = await verificateur.verifier(
      jeton,
      pharmacieId: p.id,
      maintenant: maintenant,
    );
    return EtatLicence(
      active: j != null,
      ventesDuMois: ventes,
      cle: j?.cle,
      expireLe: j?.expireLe,
    );
  }

  /// Active la licence : vérification en ligne UNE fois, puis le jeton signé
  /// est enregistré et le logiciel fonctionne hors ligne.
  Future<EtatLicence> activer(
    String saisie, {
    required Utilisateur acteur,
  }) async {
    if (!aLaPermission(acteur.role, Permission.gererLicence)) {
      throw const LicenceRefuseeException(MotifLicence.interdite);
    }
    final cle = normaliserCleLicence(saisie);
    if (cle == null) {
      throw const LicenceRefuseeException(MotifLicence.formatInvalide);
    }
    final serveur = this.serveur;
    if (serveur == null || !verificateur.disponible) {
      throw const LicenceRefuseeException(MotifLicence.indisponible);
    }
    final p = await _db.parametresDao.obtenir();
    if (p == null) {
      throw const LicenceRefuseeException(MotifLicence.indisponible);
    }
    final jeton = await serveur.activer(
      cle: cle,
      pharmacieId: p.id,
      appareilId: await _db.appareilId(),
    );
    final j = await verificateur.verifier(jeton, pharmacieId: p.id);
    if (j == null || j.cle != cle) {
      throw const LicenceRefuseeException(MotifLicence.reponseInvalide);
    }
    await _db.transaction(() async {
      await _db.parametresDao.definirLicence(cle: jeton, active: true);
      await _db.journalAuditDao.enregistrer(
        action: ActionsAudit.activationLicence,
        nomTable: 'parametres',
        enregistrementId: p.id,
        utilisateurId: acteur.id,
        nouvelleValeur: jsonEncode({
          'cle': cle,
          'expire': j.expireLe?.toIso8601String(),
        }),
      );
    });
    return etat();
  }
}
