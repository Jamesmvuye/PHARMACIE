import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/sync/compte_distant.dart';
import 'package:pharmagest/core/sync/moteur_sync.dart';

/// Réglages de l'appareil (jamais synchronisés).
const cleSyncPharmacie = 'sync.pharmacie_id';
const cleSyncMode = 'sync.mode';
const cleSyncDerniere = 'sync.derniere';

enum ModeSync {
  /// Appareil de la pharmacie : envoie et reçoit.
  pharmacie,

  /// « Patron à distance » : téléphone du propriétaire, lecture seule.
  patron,
}

class ConfigSync {
  const ConfigSync(this.pharmacieId, this.mode);
  final String pharmacieId;
  final ModeSync mode;
}

enum MotifLiaison {
  /// La pharmacie n'est pas encore créée sur cet appareil.
  pharmacieAbsente,

  /// Ce compte est déjà lié à une AUTRE pharmacie : on ne mélange jamais
  /// deux bases (utiliser « Restaurer » sur un appareil neuf).
  compteAutrePharmacie,

  /// Restauration / mode patron : l'appareil contient déjà une pharmacie.
  appareilNonVide,

  /// Aucune sauvegarde sur ce compte.
  aucuneSauvegarde,
}

class LiaisonRefuseeException implements Exception {
  const LiaisonRefuseeException(this.motif);
  final MotifLiaison motif;
  @override
  String toString() => 'LiaisonRefuseeException(${motif.name})';
}

/// Liaison de l'appareil au serveur, restauration et mode patron.
class SyncService {
  SyncService(this._db, this.compte);

  final AppDatabase _db;
  final CompteDistant compte;

  Future<ConfigSync?> config() async {
    if (!compte.disponible) return null;
    final id = await _db.lireReglage(cleSyncPharmacie);
    if (id == null) return null;
    final mode = await _db.lireReglage(cleSyncMode) == ModeSync.patron.name
        ? ModeSync.patron
        : ModeSync.pharmacie;
    return ConfigSync(id, mode);
  }

  Future<bool> estPatron() async => (await config())?.mode == ModeSync.patron;

  Future<DateTime?> derniereSynchro() async =>
      switch (await _db.lireReglage(cleSyncDerniere)) {
        null => null,
        final s => DateTime.tryParse(s),
      };

  Future<void> noterSynchro(DateTime quand) =>
      _db.ecrireReglage(cleSyncDerniere, quand.toIso8601String());

  Future<MoteurSync> moteur(ConfigSync c) async => MoteurSync(
    _db,
    compte.serveur,
    pharmacieId: c.pharmacieId,
    appareilId: await _db.appareilId(),
    lectureSeule: c.mode == ModeSync.patron,
  );

  /// Appareil de la pharmacie (déjà en service) : crée la pharmacie sur le
  /// serveur au nom du compte connecté. Tout l'historique local partira à
  /// la première synchronisation (sauvegarde complète).
  Future<ConfigSync> lierCettePharmacie() async {
    final parametres = await _db.parametresDao.obtenir();
    if (parametres == null) {
      throw const LiaisonRefuseeException(MotifLiaison.pharmacieAbsente);
    }
    final pharmacies = await compte.mesPharmacies();
    if (pharmacies.any((p) => p.id != parametres.id)) {
      throw const LiaisonRefuseeException(MotifLiaison.compteAutrePharmacie);
    }
    await compte.creerPharmacie(parametres.id, parametres.nomPharmacie);
    return _enregistrer(ConfigSync(parametres.id, ModeSync.pharmacie));
  }

  /// Sauvegardes accessibles au compte connecté.
  Future<List<PharmacieDistante>> sauvegardes() async {
    final liste = await compte.mesPharmacies();
    if (liste.isEmpty) {
      throw const LiaisonRefuseeException(MotifLiaison.aucuneSauvegarde);
    }
    return liste;
  }

  /// Appareil NEUF : récupère toute la pharmacie depuis le serveur.
  /// [ModeSync.pharmacie] = restauration (nouvel appareil de comptoir) ;
  /// [ModeSync.patron] = consultation à distance, lecture seule.
  /// Une coupure en cours de route n'est pas grave : la synchronisation
  /// reprend où elle s'était arrêtée.
  Future<ResultatSync> restaurer(
    PharmacieDistante pharmacie, {
    required ModeSync mode,
  }) async {
    final dejaCommencee =
        await _db.lireReglage(cleSyncPharmacie) == pharmacie.id;
    if (!dejaCommencee && await _db.parametresDao.obtenir() != null) {
      throw const LiaisonRefuseeException(MotifLiaison.appareilNonVide);
    }
    final c = await _enregistrer(
      ConfigSync(pharmacie.id, pharmacie.lectureSeule ? ModeSync.patron : mode),
    );
    final r = await (await moteur(c)).recevoir();
    await noterSynchro(DateTime.now());
    return r;
  }

  Future<ConfigSync> _enregistrer(ConfigSync c) async {
    await _db.ecrireReglage(cleSyncPharmacie, c.pharmacieId);
    await _db.ecrireReglage(cleSyncMode, c.mode.name);
    return c;
  }
}
