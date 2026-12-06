import 'package:pharmagest/core/sync/serveur_sync.dart';

/// Pharmacie liée à un compte en ligne.
class PharmacieDistante {
  const PharmacieDistante({
    required this.id,
    required this.nom,
    required this.lectureSeule,
  });
  final String id;
  final String nom;

  /// Compte « lecteur » : ne peut pas écrire (patron uniquement).
  final bool lectureSeule;
}

enum MotifCompte {
  /// Supabase non configuré dans cette version de l'application.
  indisponible,
  identifiantsInvalides,

  /// Compte créé : confirmer l'adresse e-mail puis se connecter.
  confirmationEmail,
  motDePasseTropCourt,
  nonConnecte,
}

class CompteException implements Exception {
  const CompteException(this.motif, [this.detail]);
  final MotifCompte motif;
  final String? detail;
  @override
  String toString() => 'CompteException(${motif.name}, $detail)';
}

/// Compte en ligne du propriétaire (e-mail + mot de passe). Distinct des
/// comptes PIN du comptoir : il sert à lier la pharmacie au serveur, à la
/// restaurer, et au mode « Patron à distance ».
abstract interface class CompteDistant {
  /// Faux si l'application a été compilée sans configuration Supabase.
  bool get disponible;

  /// Adresse e-mail du compte connecté (null : pas de session).
  String? get emailConnecte;

  Future<void> connecter(String email, String motDePasse);
  Future<void> creerCompte(String email, String motDePasse);
  Future<void> deconnecter();

  Future<List<PharmacieDistante>> mesPharmacies();

  /// Lie la pharmacie [id] au compte connecté (refusé si elle appartient
  /// déjà à un autre compte).
  Future<void> creerPharmacie(String id, String nom);

  ServeurSync get serveur;

  /// Signale (sans détail) qu'une autre machine a envoyé des données :
  /// le moteur va les chercher. Flux vide si le temps réel est absent.
  Stream<void> changements(String pharmacieId);
}

/// Application compilée sans Supabase : 100 % local.
class CompteIndisponible implements CompteDistant {
  const CompteIndisponible();

  static const _refus = CompteException(MotifCompte.indisponible);

  @override
  bool get disponible => false;
  @override
  String? get emailConnecte => null;
  @override
  Future<void> connecter(String email, String motDePasse) =>
      Future.error(_refus);
  @override
  Future<void> creerCompte(String email, String motDePasse) =>
      Future.error(_refus);
  @override
  Future<void> deconnecter() async {}
  @override
  Future<List<PharmacieDistante>> mesPharmacies() => Future.error(_refus);
  @override
  Future<void> creerPharmacie(String id, String nom) => Future.error(_refus);
  @override
  ServeurSync get serveur => throw _refus;
  @override
  Stream<void> changements(String pharmacieId) => const Stream.empty();
}
