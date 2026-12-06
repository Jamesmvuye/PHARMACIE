import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/sync/sync_controller.dart';
import 'package:pharmagest/features/auth/data/auth_service.dart';
import 'package:pharmagest/features/auth/data/gestion_employes.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';

/// État de l'authentification.
class EtatAuth {
  const EtatAuth({
    required this.chargement,
    required this.configure,
    this.utilisateur,
    this.modePatron = false,
  });

  const EtatAuth.chargement()
    : chargement = true,
      configure = false,
      utilisateur = null,
      modePatron = false;

  final bool chargement;

  /// La pharmacie et le compte propriétaire existent.
  final bool configure;

  /// Téléphone du propriétaire en « Patron à distance » : tableau de bord
  /// en lecture seule, sans connexion par PIN.
  final bool modePatron;

  /// Utilisateur connecté (null = écran de connexion).
  final Utilisateur? utilisateur;

  bool peut(Permission p) =>
      utilisateur != null && aLaPermission(utilisateur!.role, p);
}

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.watch(appDatabaseProvider)),
);

final gestionEmployesProvider = Provider<GestionEmployes>(
  (ref) => GestionEmployes(ref.watch(appDatabaseProvider)),
);

/// Session en mémoire uniquement : à chaque démarrage, l'utilisateur
/// choisit son nom et saisit son PIN (appareil partagé au comptoir).
class AuthController extends Notifier<EtatAuth> {
  @override
  EtatAuth build() {
    _charger();
    return const EtatAuth.chargement();
  }

  AuthService get _service => ref.read(authServiceProvider);
  AppDatabase get _db => ref.read(appDatabaseProvider);

  Future<void> _charger() async {
    final configure = await _service.estConfigure();
    final patron = await ref.read(syncServiceProvider).estPatron();
    final p = await _db.parametresDao.obtenir();
    appliquerSeuilPeremption(
      p?.moisAlertePeremption ?? moisAlertePeremptionDefaut,
    );
    if (!ref.mounted) return;
    state = EtatAuth(
      chargement: false,
      configure: configure,
      modePatron: patron,
    );
  }

  /// Après une restauration ou l'activation du mode patron.
  Future<void> recharger() => _charger();

  Future<void> creerProprietaire({
    required String nomPharmacie,
    required String nom,
    required String pin,
  }) async {
    final u = await _service.creerProprietaire(
      nomPharmacie: nomPharmacie,
      nom: nom,
      pin: pin,
    );
    _ouvrirSession(u);
  }

  Future<ResultatConnexion> connecter(String utilisateurId, String pin) async {
    final resultat = await _service.connecter(utilisateurId, pin);
    if (resultat is ConnexionReussie) _ouvrirSession(resultat.utilisateur);
    return resultat;
  }

  void deconnecter() {
    _db.utilisateurCourantId = null;
    state = EtatAuth(chargement: false, configure: state.configure);
  }

  void _ouvrirSession(Utilisateur u) {
    _db.utilisateurCourantId = u.id;
    state = EtatAuth(chargement: false, configure: true, utilisateur: u);
  }
}

final authControllerProvider = NotifierProvider<AuthController, EtatAuth>(
  AuthController.new,
);
