import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';

import '../database/outils_test_db.dart';
import '../outils_app.dart';

const _recherche = ValueKey('recherche-produit');

Future<void> _rechercher(WidgetTester tester, String texte) async {
  await tester.enterText(find.byKey(_recherche), texte);
  await tester.pump(const Duration(milliseconds: 300)); // anti-rebond
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'nouveau produit avec la seule désignation → visible en rupture',
    (tester) async {
      final db = ouvrirBaseDeTest();
      addTearDown(db.close);
      await demarrerConnecte(tester, db);

      await tester.tap(find.byKey(const ValueKey('menu-/products')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('bouton-nouveau-produit')));
      await attendre(tester, find.byKey(const ValueKey('fiche-designation')));
      expect(find.text('Nouveau produit'), findsWidgets);

      // Désignation vide : refusée.
      await defilerJusqua(tester, 'fiche-enregistrer');
      await tester.tap(find.byKey(const ValueKey('fiche-enregistrer')));
      await tester.pumpAndSettle();
      await defilerJusqua(tester, 'fiche-designation', versLeHaut: true);
      expect(find.text('La désignation est obligatoire.'), findsOneWidget);

      // Seule la désignation est saisie (ni référence ni code-barres).
      await tester.enterText(
        find.byKey(const ValueKey('fiche-designation')),
        'Paracétamol 500 mg',
      );
      await defilerJusqua(tester, 'fiche-enregistrer');
      await tester.tap(find.byKey(const ValueKey('fiche-enregistrer')));
      await attendre(tester, find.text('Paracétamol 500 mg'));
      expect(find.byKey(_recherche), findsOneWidget); // retour à la liste
      expect(find.text('Rupture'), findsOneWidget);

      // Recherche rapide sans accent.
      await _rechercher(tester, 'PARACETAMOL');
      expect(find.text('Paracétamol 500 mg'), findsOneWidget);
      await _rechercher(tester, 'amoxi');
      expect(find.text('Paracétamol 500 mg'), findsNothing);
    },
  );

  testWidgets('la liste affiche le stock « 2 boîtes + 7 comprimés »', (
    tester,
  ) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    await tester.runAsync(() async {
      final p = await db.produitsDao.ajouter(
        ProduitsCompanion.insert(
          designation: 'Amoxicilline 500',
          unitesParBoite: const Value(30),
          nomUnite: const Value('comprimé'),
          prixVenteBoite: const Value(450),
        ),
      );
      await creerLot(db, p.id, unites: 67, expiration: dansNJours(120));
    });
    await demarrerConnecte(tester, db);

    await tester.tap(find.byKey(const ValueKey('menu-/products')));
    await attendre(tester, find.text('Amoxicilline 500'));
    expect(find.text('2 boîtes + 7 comprimés'), findsOneWidget);
  });

  testWidgets('modifier le prix depuis la fiche est tracé dans l\'audit', (
    tester,
  ) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    late String id;
    await tester.runAsync(() async {
      id = (await db.produitsDao.ajouter(
        ProduitsCompanion.insert(
          designation: 'Ibuprofène',
          prixVenteBoite: const Value(200),
        ),
      )).id;
    });
    await demarrerConnecte(tester, db);

    await tester.tap(find.byKey(const ValueKey('menu-/products')));
    await attendre(tester, find.byKey(ValueKey('produit-$id')));
    await tester.tap(find.byKey(ValueKey('produit-$id')));
    await attendre(tester, find.byKey(const ValueKey('fiche-designation')));

    await defilerJusqua(tester, 'fiche-prix-boite');
    await tester.enterText(
      find.byKey(const ValueKey('fiche-prix-boite')),
      '2,50',
    );
    await defilerJusqua(tester, 'fiche-enregistrer');
    await tester.tap(find.byKey(const ValueKey('fiche-enregistrer')));
    await attendre(tester, find.byKey(_recherche));

    final audit = await tester.runAsync(() => db.journalAuditDao.rechercher());
    final prix = audit!
        .where((e) => e.action == ActionsAudit.modificationPrix)
        .single;
    expect(jsonDecode(prix.ancienneValeur!)['prix_vente_boite'], 200);
    expect(jsonDecode(prix.nouvelleValeur!)['prix_vente_boite'], 250);
    expect(prix.utilisateurId, isNotNull); // auteur = utilisateur connecté
  });
}
