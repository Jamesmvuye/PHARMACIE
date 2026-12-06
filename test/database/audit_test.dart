import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';

import 'outils_test_db.dart';

/// Journal d'audit AUTOMATIQUE : prix, suppressions, annulations, stock,
/// avec l'utilisateur connecté, la date, l'ancienne et la nouvelle valeur.
void main() {
  late AppDatabase db;
  late Utilisateur gerant;

  setUp(() async {
    db = ouvrirBaseDeTest();
    gerant = await db.utilisateursDao.creer(
      nom: 'Gérant',
      pin: '1234',
      role: RoleUtilisateur.gerant,
    );
    db.utilisateurCourantId = gerant.id; // comme après une connexion
  });
  tearDown(() => db.close());

  Future<List<EntreeAudit>> entrees(String action) async =>
      (await db.journalAuditDao.rechercher())
          .where((e) => e.action == action)
          .toList();

  Map<String, dynamic> json(String? s) =>
      jsonDecode(s!) as Map<String, dynamic>;

  test('modification de prix : ancienne et nouvelle valeur, auteur', () async {
    final p = await creerParacetamol(db);
    await db.produitsDao.modifier(
      p.id,
      const ProduitsCompanion(prixVenteBoite: Value(350)),
    );
    final e = (await entrees(ActionsAudit.modificationPrix)).single;
    expect(e.utilisateurId, gerant.id);
    expect(e.enregistrementId, p.id);
    expect(json(e.ancienneValeur)['prix_vente_boite'], 300);
    expect(json(e.nouvelleValeur)['prix_vente_boite'], 350);
    expect(e.date.difference(DateTime.now()).inMinutes.abs(), lessThan(1));
  });

  test(
    'modifier autre chose que le prix ne crée pas d\'entrée « prix »',
    () async {
      final p = await creerParacetamol(db);
      await db.produitsDao.modifier(
        p.id,
        const ProduitsCompanion(dosage: Value('500 mg')),
      );
      expect(await entrees(ActionsAudit.modificationPrix), isEmpty);
    },
  );

  test('suppression : ancienne valeur complète conservée', () async {
    final p = await creerParacetamol(db);
    await db.produitsDao.supprimer(p.id);
    final e = (await entrees(ActionsAudit.suppression)).single;
    expect(e.nomTable, 'produits');
    expect(e.utilisateurId, gerant.id);
    expect(json(e.ancienneValeur)['designation'], 'Paracétamol 500 mg');
    expect(json(e.ancienneValeur)['deleted'], 0);
  });

  test(
    'entrée de lot et vente : chaque mouvement de stock est tracé',
    () async {
      final p = await creerParacetamol(db);
      final lot = await creerLot(
        db,
        p.id,
        unites: 30,
        expiration: dansNJours(90),
      );
      final vente = await vendre(db, p.id, quantite: 4);

      final mouvements = await entrees(ActionsAudit.modificationStock);
      expect(mouvements, hasLength(2));
      final sortie = mouvements.firstWhere(
        (m) => json(m.nouvelleValeur)['motif'] == 'vente ${vente.numero}',
      );
      expect(sortie.enregistrementId, lot.id);
      expect(json(sortie.ancienneValeur)['quantite_restante_unites'], 30);
      expect(json(sortie.nouvelleValeur)['quantite_restante_unites'], 26);
      expect(mouvements.every((m) => m.utilisateurId == gerant.id), isTrue);
    },
  );

  test('annulation de vente : tracée avec le stock remis en place', () async {
    final p = await creerParacetamol(db);
    await creerLot(db, p.id, unites: 30, expiration: dansNJours(90));
    final vente = await vendre(db, p.id, quantite: 4);
    await db.ventesDao.annulerVente(vente.id, motif: 'erreur de saisie');

    final annulation = (await entrees(ActionsAudit.annulation)).single;
    expect(annulation.enregistrementId, vente.id);
    expect(json(annulation.ancienneValeur)['statut'], 'validee');
    expect(json(annulation.nouvelleValeur)['statut'], 'annulee');
    final retour = (await entrees(ActionsAudit.modificationStock)).firstWhere(
      (m) =>
          (json(m.nouvelleValeur)['motif'] as String).startsWith('annulation'),
    );
    expect(json(retour.nouvelleValeur)['quantite_restante_unites'], 30);
  });

  test('le hash du PIN n\'apparaît jamais dans le journal', () async {
    final u = await db.utilisateursDao.creer(
      nom: 'Vendeur',
      pin: '5678',
      role: RoleUtilisateur.vendeur,
    );
    await db.utilisateursDao.changerPin(u.id, '8765');
    await db.supprimerLogiquement(db.utilisateurs, u.id);
    for (final e in await db.journalAuditDao.rechercher()) {
      expect(
        '${e.ancienneValeur}${e.nouvelleValeur}',
        isNot(contains('pbkdf2')),
      );
    }
  });

  test('filtres par utilisateur et par date', () async {
    final caissier = await db.utilisateursDao.creer(
      nom: 'Caissier',
      pin: '1111',
      role: RoleUtilisateur.caissier,
    );
    final p = await creerParacetamol(db);
    db.utilisateurCourantId = caissier.id;
    await creerLot(db, p.id, unites: 5, expiration: dansNJours(90));

    final duCaissier = await db.journalAuditDao.rechercher(
      utilisateurId: caissier.id,
    );
    expect(duCaissier, hasLength(1));
    expect(duCaissier.single.action, ActionsAudit.modificationStock);

    expect(await db.journalAuditDao.rechercher(du: dansNJours(1)), isEmpty);
    expect(await db.journalAuditDao.rechercher(avant: dansNJours(0)), isEmpty);
    expect(
      await db.journalAuditDao.rechercher(
        du: dansNJours(0),
        avant: dansNJours(1),
      ),
      isNotEmpty,
    );
  });
}
