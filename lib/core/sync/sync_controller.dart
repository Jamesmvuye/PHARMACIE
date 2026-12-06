import 'dart:async';

import 'package:drift/drift.dart' show TableUpdateQuery;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/sync/compte_distant.dart';
import 'package:pharmagest/core/sync/compte_supabase.dart';
import 'package:pharmagest/core/sync/serveur_sync.dart';
import 'package:pharmagest/core/sync/supabase_config.dart';
import 'package:pharmagest/core/sync/sync_service.dart';
import 'package:pharmagest/core/sync/tables_sync.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

enum StatutSync {
  /// Appareil non lié à un compte : rien à afficher.
  inactif,
  horsLigne,
  enCours,
  aJour,

  /// Le serveur refuse (session expirée…) : se reconnecter.
  erreur,
}

@immutable
class EtatSync {
  const EtatSync({
    this.statut = StatutSync.inactif,
    this.mode,
    this.derniere,
    this.enAttente = 0,
    this.revision = 0,
    this.erreur,
  });

  final StatutSync statut;
  final ModeSync? mode;

  /// Dernière synchronisation réussie.
  final DateTime? derniere;

  /// Enregistrements locaux pas encore envoyés.
  final int enAttente;

  /// Augmente à chaque réception de données : les écrans calculés
  /// (tableau du patron…) se recalculent.
  final int revision;
  final String? erreur;

  EtatSync copie({
    StatutSync? statut,
    DateTime? derniere,
    int? enAttente,
    int? revision,
    String? erreur,
  }) => EtatSync(
    statut: statut ?? this.statut,
    mode: mode,
    derniere: derniere ?? this.derniere,
    enAttente: enAttente ?? this.enAttente,
    revision: revision ?? this.revision,
    erreur: erreur,
  );
}

final compteDistantProvider = Provider<CompteDistant>(
  (ref) => supabasePret
      ? CompteSupabase(Supabase.instance.client)
      : const CompteIndisponible(),
);

final syncServiceProvider = Provider<SyncService>(
  (ref) => SyncService(
    ref.watch(appDatabaseProvider),
    ref.watch(compteDistantProvider),
  ),
);

/// Synchronisation EN TÂCHE DE FOND, tant que l'application est ouverte :
/// - au démarrage, au retour au premier plan ([auPremierPlan]) ;
/// - quelques secondes après chaque écriture locale (ventes…) ;
/// - dès qu'un autre appareil envoie des données (temps réel) ;
/// - et à intervalle régulier par sécurité.
/// Sans internet : nouvel essai de plus en plus espacé (30 s → 10 min),
/// rien n'est perdu.
class SyncController extends Notifier<EtatSync> {
  static const intervalle = Duration(minutes: 5);
  static const intervallePatron = Duration(minutes: 2);
  static const delaiEcriture = Duration(seconds: 5);
  static const premierEssai = Duration(seconds: 30);
  static const essaiMax = Duration(minutes: 10);

  Timer? _prochain;
  Timer? _ecriture;
  StreamSubscription<void>? _tables;
  StreamSubscription<void>? _tempsReel;
  Duration _attente = premierEssai;
  Future<void>? _enCours;
  bool _relancer = false;
  ConfigSync? _config;

  SyncService get _service => ref.read(syncServiceProvider);

  @override
  EtatSync build() {
    ref.onDispose(_arreter);
    unawaited(_demarrer());
    return const EtatSync();
  }

  void _arreter() {
    _prochain?.cancel();
    _ecriture?.cancel();
    _tables?.cancel();
    _tempsReel?.cancel();
    _prochain = _ecriture = null;
    _tables = _tempsReel = null;
  }

  Future<void> _demarrer() async {
    final config = await _service.config();
    if (!ref.mounted || config == null) return;
    _config = config;
    final db = ref.read(appDatabaseProvider);
    state = EtatSync(
      statut: StatutSync.enCours,
      mode: config.mode,
      derniere: await _service.derniereSynchro(),
    );
    if (config.mode == ModeSync.pharmacie) {
      _tables = db
          .tableUpdates(TableUpdateQuery.onAllTables(tablesSynchronisees(db)))
          .listen((_) {
            _ecriture?.cancel();
            _ecriture = Timer(
              delaiEcriture,
              () => synchroniser(siEnAttente: true),
            );
          });
    }
    _tempsReel = _service.compte
        .changements(config.pharmacieId)
        .listen((_) => synchroniser());
    await synchroniser();
  }

  /// Relit la configuration (après liaison, restauration).
  void reconfigurer() => ref.invalidateSelf();

  void auPremierPlan() => unawaited(synchroniser());

  /// [siEnAttente] : ne contacte le serveur que s'il y a quelque chose à
  /// envoyer (réveil après une écriture locale).
  Future<void> synchroniser({bool siEnAttente = false}) async {
    final config = _config;
    if (config == null || !ref.mounted) return;
    if (_enCours != null) {
      _relancer = true;
      return _enCours;
    }
    final tache = _executer(config, siEnAttente: siEnAttente);
    _enCours = tache;
    try {
      await tache;
    } finally {
      _enCours = null;
    }
    if (_relancer && ref.mounted) {
      _relancer = false;
      await synchroniser();
    }
  }

  Future<void> _executer(ConfigSync config, {required bool siEnAttente}) async {
    final moteur = await _service.moteur(config);
    if (siEnAttente && await moteur.enAttente() == 0) return;
    if (!ref.mounted) return;
    state = state.copie(statut: StatutSync.enCours);
    try {
      final r = await moteur.synchroniser();
      final maintenant = DateTime.now();
      await _service.noterSynchro(maintenant);
      _attente = premierEssai;
      if (!ref.mounted) return;
      state = state.copie(
        statut: StatutSync.aJour,
        derniere: maintenant,
        enAttente: await moteur.enAttente(),
        revision: r.recus > 0 ? state.revision + 1 : null,
      );
      _planifier(
        config.mode == ModeSync.patron ? intervallePatron : intervalle,
      );
    } on ServeurInjoignable {
      if (!ref.mounted) return;
      state = state.copie(
        statut: StatutSync.horsLigne,
        enAttente: await moteur.enAttente(),
      );
      _planifier(_attente);
      final suivante = _attente * 2;
      _attente = suivante > essaiMax ? essaiMax : suivante;
    } on Exception catch (e) {
      // ServeurRefus, CompteException… : on garde les données, on signale.
      if (!ref.mounted) return;
      state = state.copie(
        statut: StatutSync.erreur,
        enAttente: await moteur.enAttente(),
        erreur: '$e',
      );
      _planifier(essaiMax);
    }
  }

  void _planifier(Duration d) {
    _prochain?.cancel();
    _prochain = Timer(d, () => unawaited(synchroniser()));
  }
}

final syncControllerProvider = NotifierProvider<SyncController, EtatSync>(
  SyncController.new,
);
