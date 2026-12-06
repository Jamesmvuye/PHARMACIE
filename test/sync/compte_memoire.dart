import 'dart:async';

import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/sync/compte_distant.dart';
import 'package:pharmagest/core/sync/moteur_sync.dart';
import 'package:pharmagest/core/sync/serveur_sync.dart';

import 'serveur_memoire.dart';

/// Compte en ligne simulé (mêmes règles que `creer_pharmacie` /
/// `mes_pharmacies` côté Supabase).
class CompteMemoire implements CompteDistant {
  CompteMemoire([ServeurMemoire? serveur])
    : serveur = serveur ?? ServeurMemoire();

  @override
  final ServeurMemoire serveur;

  /// e-mail → mot de passe.
  final Map<String, String> comptes = {};

  /// id → (nom, e-mail du propriétaire).
  final Map<String, ({String nom, String proprietaire})> pharmacies = {};

  final _changements = StreamController<void>.broadcast();

  /// Simule un événement temps réel (un autre appareil a envoyé).
  void signalerChangement() => _changements.add(null);

  @override
  String? emailConnecte;

  @override
  bool get disponible => true;

  @override
  Future<void> connecter(String email, String motDePasse) async {
    if (serveur.horsLigne) throw const ServeurInjoignable();
    if (comptes[email.trim()] != motDePasse) {
      throw const CompteException(MotifCompte.identifiantsInvalides);
    }
    emailConnecte = email.trim();
  }

  @override
  Future<void> creerCompte(String email, String motDePasse) async {
    if (motDePasse.length < 8) {
      throw const CompteException(MotifCompte.motDePasseTropCourt);
    }
    comptes[email.trim()] = motDePasse;
    emailConnecte = email.trim();
  }

  @override
  Future<void> deconnecter() async => emailConnecte = null;

  String _session() =>
      emailConnecte ?? (throw const CompteException(MotifCompte.nonConnecte));

  @override
  Future<List<PharmacieDistante>> mesPharmacies() async {
    final moi = _session();
    if (serveur.horsLigne) throw const ServeurInjoignable();
    return [
      for (final e in pharmacies.entries)
        if (e.value.proprietaire == moi)
          PharmacieDistante(id: e.key, nom: e.value.nom, lectureSeule: false),
    ];
  }

  @override
  Future<void> creerPharmacie(String id, String nom) async {
    final moi = _session();
    final existante = pharmacies[id];
    if (existante != null && existante.proprietaire != moi) {
      throw const ServeurRefus('pharmacie liée à un autre compte');
    }
    pharmacies[id] = (nom: nom, proprietaire: moi);
  }

  @override
  Stream<void> changements(String pharmacieId) => _changements.stream;

  /// Prépare un serveur contenant la pharmacie de [db] (déjà synchronisée),
  /// propriété de [email] / [motDePasse].
  Future<String> publier(
    AppDatabase db, {
    String email = 'patron@exemple.cd',
    String motDePasse = 'secret123',
  }) async {
    final p = (await db.parametresDao.obtenir())!;
    comptes[email] = motDePasse;
    pharmacies[p.id] = (nom: p.nomPharmacie, proprietaire: email);
    await MoteurSync(
      db,
      serveur,
      pharmacieId: p.id,
      appareilId: await db.appareilId(),
    ).synchroniser();
    return p.id;
  }

  Future<void> fermer() => _changements.close();
}
