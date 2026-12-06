import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/auth/data/gestion_employes.dart';
import 'package:pharmagest/features/auth/domain/erreurs_auth.dart';

import '../database/outils_test_db.dart';

Matcher _refus(MotifRefus motif) => throwsA(
  isA<ActionRefuseeException>().having((e) => e.motif, 'motif', motif),
);

void main() {
  late AppDatabase db;
  late GestionEmployes gestion;
  late Utilisateur proprietaire;
  late Utilisateur gerant;

  setUp(() async {
    db = ouvrirBaseDeTest();
    gestion = GestionEmployes(db);
    proprietaire = await db.utilisateursDao.creer(
      nom: 'Propriétaire',
      pin: '1111',
      role: RoleUtilisateur.proprietaire,
    );
    gerant = await gestion.ajouter(
      acteur: proprietaire,
      nom: 'Gérant',
      pin: '2222',
      role: RoleUtilisateur.gerant,
    );
  });
  tearDown(() => db.close());

  test('le gérant ajoute un caissier, change son rôle, le désactive', () async {
    final c = await gestion.ajouter(
      acteur: gerant,
      nom: 'Caissier',
      pin: '3333',
      role: RoleUtilisateur.caissier,
    );
    await gestion.changerRole(
      acteur: gerant,
      cibleId: c.id,
      nouveauRole: RoleUtilisateur.vendeur,
    );
    await gestion.definirActif(acteur: gerant, cibleId: c.id, actif: false);
    final relu = (await db.utilisateursDao.parId(c.id))!;
    expect(relu.role, RoleUtilisateur.vendeur);
    expect(relu.actif, isFalse);

    final actions = (await db.journalAuditDao.rechercher(
      utilisateurId: gerant.id,
    )).map((e) => e.action);
    expect(
      actions,
      containsAll([
        ActionsAudit.creation,
        ActionsAudit.changementRole,
        ActionsAudit.desactivation,
      ]),
    );
  });

  test('le gérant ne peut pas toucher au propriétaire', () async {
    expect(
      () => gestion.definirActif(
        acteur: gerant,
        cibleId: proprietaire.id,
        actif: false,
      ),
      _refus(MotifRefus.permission),
    );
    expect(
      () => gestion.changerRole(
        acteur: gerant,
        cibleId: proprietaire.id,
        nouveauRole: RoleUtilisateur.vendeur,
      ),
      _refus(MotifRefus.permission),
    );
    expect(
      () => gestion.ajouter(
        acteur: gerant,
        nom: 'Faux patron',
        pin: '4444',
        role: RoleUtilisateur.proprietaire,
      ),
      _refus(MotifRefus.permission),
    );
  });

  test('le gérant ne peut pas promouvoir quelqu\'un propriétaire', () async {
    final v = await gestion.ajouter(
      acteur: gerant,
      nom: 'Vendeur',
      pin: '5555',
      role: RoleUtilisateur.vendeur,
    );
    expect(
      () => gestion.changerRole(
        acteur: gerant,
        cibleId: v.id,
        nouveauRole: RoleUtilisateur.proprietaire,
      ),
      _refus(MotifRefus.permission),
    );
  });

  test('personne ne modifie son propre compte', () async {
    expect(
      () => gestion.definirActif(
        acteur: proprietaire,
        cibleId: proprietaire.id,
        actif: false,
      ),
      _refus(MotifRefus.soiMeme),
    );
    expect(
      () => gestion.changerRole(
        acteur: gerant,
        cibleId: gerant.id,
        nouveauRole: RoleUtilisateur.proprietaire,
      ),
      _refus(MotifRefus.soiMeme),
    );
  });

  test('caissier et vendeur ne gèrent pas les employés', () async {
    final c = await gestion.ajouter(
      acteur: proprietaire,
      nom: 'Caissier',
      pin: '3333',
      role: RoleUtilisateur.caissier,
    );
    expect(
      () => gestion.ajouter(
        acteur: c,
        nom: 'Ami',
        pin: '6666',
        role: RoleUtilisateur.vendeur,
      ),
      _refus(MotifRefus.permission),
    );
  });

  test('deux employés actifs ne peuvent pas avoir le même nom', () async {
    expect(
      () => gestion.ajouter(
        acteur: proprietaire,
        nom: '  gérant ',
        pin: '7777',
        role: RoleUtilisateur.vendeur,
      ),
      _refus(MotifRefus.nomDejaUtilise),
    );
  });
}
