import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/router/app_destinations.dart';
import 'package:pharmagest/core/router/redirection.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';

Utilisateur _u(RoleUtilisateur role) => Utilisateur(
  id: 'u-${role.code}',
  createdAt: DateTime(2026),
  updatedAt: DateTime(2026),
  deleted: false,
  synced: false,
  nom: role.code,
  codePinHache: 'x',
  role: role,
  actif: true,
);

EtatAuth _connecte(RoleUtilisateur role) =>
    EtatAuth(chargement: false, configure: true, utilisateur: _u(role));

void main() {
  group('Matrice des droits', () {
    test('propriétaire : tout', () {
      for (final p in Permission.values) {
        expect(aLaPermission(RoleUtilisateur.proprietaire, p), isTrue);
      }
    });

    test('gérant : tout sauf propriétaire et licence', () {
      for (final p in Permission.values) {
        final attendu =
            p != Permission.gererProprietaire && p != Permission.gererLicence;
        expect(aLaPermission(RoleUtilisateur.gerant, p), attendu, reason: '$p');
      }
    });

    test('caissier : ventes, encaissement, clôture de caisse', () {
      final autorise = Permission.values
          .where((p) => aLaPermission(RoleUtilisateur.caissier, p))
          .toSet();
      expect(autorise, {
        Permission.ventes,
        Permission.modifierPrixVente,
        Permission.encaissement,
        Permission.clotureCaisse,
      });
    });

    test('annuler une vente : propriétaire ou gérant uniquement', () {
      expect(
        RoleUtilisateur.values
            .where((r) => aLaPermission(r, Permission.annulerVente))
            .toSet(),
        {RoleUtilisateur.proprietaire, RoleUtilisateur.gerant},
      );
    });

    test('vendeur : ventes uniquement (ni prix ni suppression)', () {
      final autorise = Permission.values
          .where((p) => aLaPermission(RoleUtilisateur.vendeur, p))
          .toSet();
      expect(autorise, {Permission.ventes});
    });

    test('seul le propriétaire gère un propriétaire', () {
      expect(
        peutGererRole(
          RoleUtilisateur.proprietaire,
          RoleUtilisateur.proprietaire,
        ),
        isTrue,
      );
      expect(
        peutGererRole(RoleUtilisateur.gerant, RoleUtilisateur.proprietaire),
        isFalse,
      );
      expect(rolesAttribuables(RoleUtilisateur.gerant), [
        RoleUtilisateur.gerant,
        RoleUtilisateur.caissier,
        RoleUtilisateur.vendeur,
      ]);
      expect(rolesAttribuables(RoleUtilisateur.caissier), isEmpty);
    });
  });

  group('Menus masqués selon le rôle', () {
    test('propriétaire et gérant voient les 8 entrées', () {
      expect(destinationsPour(RoleUtilisateur.proprietaire), hasLength(8));
      expect(destinationsPour(RoleUtilisateur.gerant), hasLength(8));
    });

    test('caissier et vendeur ne voient que Ventes', () {
      for (final r in [RoleUtilisateur.caissier, RoleUtilisateur.vendeur]) {
        expect(destinationsPour(r).map((d) => d.path), ['/sales']);
      }
    });
  });

  group('Redirections', () {
    test('chargement, premier lancement, connexion', () {
      expect(
        calculerRedirection(const EtatAuth.chargement(), '/dashboard'),
        Chemins.chargement,
      );
      expect(
        calculerRedirection(
          const EtatAuth(chargement: false, configure: false),
          '/dashboard',
        ),
        Chemins.premierLancement,
      );
      expect(
        calculerRedirection(
          const EtatAuth(chargement: false, configure: true),
          '/sales',
        ),
        Chemins.connexion,
      );
    });

    test('après connexion : vers la première page autorisée', () {
      expect(
        calculerRedirection(
          _connecte(RoleUtilisateur.proprietaire),
          Chemins.connexion,
        ),
        '/dashboard',
      );
      expect(
        calculerRedirection(
          _connecte(RoleUtilisateur.vendeur),
          Chemins.connexion,
        ),
        '/sales',
      );
    });

    test('une URL interdite renvoie à l\'accueil du rôle', () {
      final vendeur = _connecte(RoleUtilisateur.vendeur);
      expect(calculerRedirection(vendeur, '/finance'), '/sales');
      expect(calculerRedirection(vendeur, Chemins.journal), '/sales');
      expect(calculerRedirection(vendeur, '/sales'), isNull);

      final gerant = _connecte(RoleUtilisateur.gerant);
      expect(calculerRedirection(gerant, Chemins.employes), isNull);
      expect(calculerRedirection(gerant, Chemins.journal), isNull);
    });
  });
}
