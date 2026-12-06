import 'dart:async';

import 'package:pharmagest/core/sync/compte_distant.dart';
import 'package:pharmagest/core/sync/serveur_supabase.dart';
import 'package:pharmagest/core/sync/serveur_sync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Tables qui réveillent la synchronisation en temps réel.
const _tablesTempsReel = [
  'ventes',
  'journal_audit',
  'clotures_caisse',
  'lots',
  'charges',
];

/// [CompteDistant] Supabase : Auth (e-mail + mot de passe), fonctions
/// `mes_pharmacies` / `creer_pharmacie`, Realtime.
class CompteSupabase implements CompteDistant {
  CompteSupabase(this._client) : serveur = ServeurSupabase(_client);

  final SupabaseClient _client;

  @override
  final ServeurSync serveur;

  @override
  bool get disponible => true;

  @override
  String? get emailConnecte => _client.auth.currentUser?.email;

  @override
  Future<void> connecter(String email, String motDePasse) => _auth(
    () => _client.auth.signInWithPassword(
      email: email.trim(),
      password: motDePasse,
    ),
  );

  @override
  Future<void> creerCompte(String email, String motDePasse) async {
    final r = await _auth(
      () => _client.auth.signUp(email: email.trim(), password: motDePasse),
    );
    // Projet avec confirmation d'e-mail : pas de session tout de suite.
    if (r.session == null) {
      throw const CompteException(MotifCompte.confirmationEmail);
    }
  }

  Future<AuthResponse> _auth(Future<AuthResponse> Function() f) async {
    try {
      return await f().timeout(const Duration(seconds: 30));
    } on AuthWeakPasswordException catch (e) {
      throw CompteException(MotifCompte.motDePasseTropCourt, e.message);
    } on AuthException catch (e) {
      if (e.code == 'email_not_confirmed') {
        throw const CompteException(MotifCompte.confirmationEmail);
      }
      if (e.statusCode == '400' || e.code == 'invalid_credentials') {
        throw CompteException(MotifCompte.identifiantsInvalides, e.message);
      }
      throw ServeurRefus(e.message);
    } on TimeoutException catch (e) {
      throw ServeurInjoignable(e);
    } on Exception catch (e) {
      throw ServeurInjoignable(e);
    }
  }

  @override
  Future<void> deconnecter() async {
    try {
      await _client.auth.signOut();
    } on Exception {
      // Hors ligne : la session locale est quand même effacée.
    }
  }

  void _exigerSession() {
    if (_client.auth.currentUser == null) {
      throw const CompteException(MotifCompte.nonConnecte);
    }
  }

  @override
  Future<List<PharmacieDistante>> mesPharmacies() async {
    _exigerSession();
    final lignes = await _rpc(
      () => _client.rpc<List<dynamic>>('mes_pharmacies'),
    );
    return [
      for (final l in lignes.cast<Map<String, dynamic>>())
        PharmacieDistante(
          id: l['id'] as String,
          nom: l['nom'] as String,
          lectureSeule: l['role'] != 'proprietaire',
        ),
    ];
  }

  @override
  Future<void> creerPharmacie(String id, String nom) async {
    _exigerSession();
    await _rpc(
      () => _client.rpc<void>(
        'creer_pharmacie',
        params: {'p_id': id, 'p_nom': nom},
      ),
    );
  }

  Future<T> _rpc<T>(Future<T> Function() f) async {
    try {
      return await f().timeout(const Duration(seconds: 30));
    } on PostgrestException catch (e) {
      throw ServeurRefus(e.message);
    } on Exception catch (e) {
      throw ServeurInjoignable(e);
    }
  }

  @override
  Stream<void> changements(String pharmacieId) {
    RealtimeChannel? canal;
    late final StreamController<void> flux;
    flux = StreamController<void>(
      onListen: () {
        var c = _client.channel('pharmacie-$pharmacieId');
        for (final table in _tablesTempsReel) {
          c = c.onPostgresChanges(
            event: PostgresChangeEvent.all,
            schema: 'public',
            table: table,
            filter: PostgresChangeFilter(
              type: PostgresChangeFilterType.eq,
              column: 'pharmacie_id',
              value: pharmacieId,
            ),
            callback: (_) {
              if (!flux.isClosed) flux.add(null);
            },
          );
        }
        canal = c..subscribe();
      },
      onCancel: () async {
        final c = canal;
        canal = null;
        if (c != null) await _client.removeChannel(c);
      },
    );
    return flux.stream;
  }
}
