import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/auth/data/auth_service.dart';
import 'package:pharmagest/features/auth/domain/erreurs_auth.dart';

import '../database/outils_test_db.dart';

void main() {
  late AppDatabase db;
  late DateTime maintenant;
  late AuthService service;

  setUp(() {
    db = ouvrirBaseDeTest();
    maintenant = DateTime(2026, 12, 4, 9);
    service = AuthService(db, horloge: () => maintenant);
  });
  tearDown(() => db.close());

  test('premier lancement : crée la pharmacie et le propriétaire', () async {
    expect(await service.estConfigure(), isFalse);
    final u = await service.creerProprietaire(
      nomPharmacie: 'Pharmacie Tujenge',
      nom: 'Maman Alice',
      pin: '2580',
    );
    expect(u.role, RoleUtilisateur.proprietaire);
    expect(await service.estConfigure(), isTrue);
    expect(
      (await db.parametresDao.obtenir())!.nomPharmacie,
      'Pharmacie Tujenge',
    );
  });

  test('le premier lancement ne peut pas être refait', () async {
    await service.creerProprietaire(nomPharmacie: 'P', nom: 'A', pin: '2580');
    await expectLater(
      service.creerProprietaire(nomPharmacie: 'P2', nom: 'Pirate', pin: '1111'),
      throwsA(
        isA<ActionRefuseeException>().having(
          (e) => e.motif,
          'motif',
          MotifRefus.dejaConfigure,
        ),
      ),
    );
    expect(await db.utilisateursDao.listerTous(), hasLength(1));
  });

  test('PIN mal formé refusé au premier lancement', () {
    expect(
      () => service.creerProprietaire(nomPharmacie: 'P', nom: 'A', pin: '12'),
      throwsArgumentError,
    );
  });

  test('connexion : PIN correct, puis PIN faux avec essais restants', () async {
    final u = await service.creerProprietaire(
      nomPharmacie: 'P',
      nom: 'A',
      pin: '2580',
    );
    expect(await service.connecter(u.id, '2580'), isA<ConnexionReussie>());
    final r = await service.connecter(u.id, '0000');
    expect(r, isA<PinIncorrect>());
    expect((r as PinIncorrect).essaisRestants, AuthService.essaisMax - 1);
  });

  test(
    'blocage après 5 essais, même avec le bon PIN, puis déblocage',
    () async {
      final u = await service.creerProprietaire(
        nomPharmacie: 'P',
        nom: 'A',
        pin: '2580',
      );
      ResultatConnexion? r;
      for (var i = 0; i < AuthService.essaisMax; i++) {
        r = await service.connecter(u.id, '0000');
      }
      expect(r, isA<CompteBloque>());
      expect(await service.connecter(u.id, '2580'), isA<CompteBloque>());

      maintenant = maintenant.add(AuthService.dureeBlocage);
      expect(await service.connecter(u.id, '2580'), isA<ConnexionReussie>());
    },
  );

  test('un compte désactivé ne peut pas se connecter', () async {
    final u = await db.utilisateursDao.creer(
      nom: 'V',
      pin: '1234',
      role: RoleUtilisateur.vendeur,
    );
    await db.utilisateursDao.definirActif(u.id, actif: false);
    expect(
      await service.connecter(u.id, '1234'),
      isA<UtilisateurIndisponible>(),
    );
  });

  test('chaque connexion réussie est tracée', () async {
    final u = await service.creerProprietaire(
      nomPharmacie: 'P',
      nom: 'A',
      pin: '2580',
    );
    await service.connecter(u.id, '2580');
    final journal = await db.journalAuditDao.rechercher(utilisateurId: u.id);
    expect(journal.map((e) => e.action), contains(ActionsAudit.connexion));
  });
}
