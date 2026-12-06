import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';

import '../database/outils_test_db.dart';
import '../outils_app.dart';

/// Laisse passer l'anti-rebond de la recherche et la requête en base.
Future<void> _laisserChercher(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 250));
  for (var i = 0; i < 5; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
}

void main() {
  testWidgets(
    'nouvel achat de 10 unités → stock à 10, visible dans l\'historique',
    (tester) async {
      final db = ouvrirBaseDeTest();
      addTearDown(db.close);
      late Produit para;
      await tester.runAsync(() async => para = await creerParacetamol(db));
      await demarrerConnecte(tester, db);

      await tester.tap(find.byKey(const ValueKey('menu-/purchases')));
      await attendre(tester, find.byKey(const ValueKey('bouton-nouvel-achat')));
      await tester.tap(find.byKey(const ValueKey('bouton-nouvel-achat')));
      await attendre(
        tester,
        find.byKey(const ValueKey('bouton-ajouter-ligne')),
      );

      // Nouveau fournisseur (créé seulement à la validation).
      await tester.tap(
        find.byKey(const ValueKey('bouton-nouveau-fournisseur')),
      );
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('fournisseur-nom')),
        'Pharmakina',
      );
      await tester.tap(find.byKey(const ValueKey('fournisseur-valider')));
      await tester.pumpAndSettle();
      expect(find.text('Pharmakina (nouveau fournisseur)'), findsOneWidget);

      // Ligne : produit cherché par sa désignation, 10 unités.
      await tester.tap(find.byKey(const ValueKey('bouton-ajouter-ligne')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('ligne-recherche')),
        'parac',
      );
      await _laisserChercher(tester);
      await tester.tap(find.byKey(ValueKey('ligne-produit-${para.id}')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unités (unité)'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const ValueKey('ligne-quantite')),
        '10',
      );
      await tester.enterText(find.byKey(const ValueKey('ligne-prix')), '0,10');
      await tester.enterText(
        find.byKey(const ValueKey('ligne-numero-lot')),
        'LOT-42',
      );
      await tester.enterText(
        find.byKey(const ValueKey('ligne-expiration')),
        '12/2030',
      );
      await tester.pumpAndSettle();
      expect(find.text('= 10 unités · total 1,00 \$'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const ValueKey('ligne-valider')));
      await tester.tap(find.byKey(const ValueKey('ligne-valider')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('ligne-achat-0')), findsOneWidget);

      // Rien n'est encore enregistré avant la validation.
      expect(await tester.runAsync(() => db.stockDao.stockProduit(para.id)), 0);

      await tester.enterText(
        find.byKey(const ValueKey('achat-commentaire')),
        'Facture 77',
      );
      await defilerJusqua(tester, 'achat-valider', liste: 'achat-liste');
      await tester.tap(find.byKey(const ValueKey('achat-valider')));
      await attendre(tester, find.byKey(const ValueKey('filtre-mouvements')));
      await attendre(tester, find.text('Paracétamol 500 mg'));

      // Le stock disponible est passé à 10.
      expect(
        await tester.runAsync(() => db.stockDao.stockProduit(para.id)),
        10,
      );

      // Historique (filtre « Achat » par défaut).
      expect(find.text('Pharmakina'), findsOneWidget);
      final ligneHistorique = find.ancestor(
        of: find.text('Pharmakina'),
        matching: find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('mouvement-'),
        ),
      );
      expect(
        find.descendant(of: ligneHistorique, matching: find.text('Test')),
        findsOneWidget, // utilisateur connecté = « Vendeur »
      );
      expect(find.text('10 unités'), findsOneWidget);
      expect(find.text('1,00 \$'), findsOneWidget);
      expect(find.text('Facture 77'), findsOneWidget);
      expect(find.text('31/12/2030'), findsOneWidget);
    },
  );

  testWidgets('détail d\'un lot : « Retirer ce lot » met son stock à 0', (
    tester,
  ) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    late Produit para;
    late Lot lot;
    await tester.runAsync(() async {
      para = await creerParacetamol(db);
      lot = await creerLot(
        db,
        para.id,
        unites: 45,
        expiration: dansNJours(200),
      );
    });
    await demarrerConnecte(tester, db);

    // Accès depuis la fiche produit (liste des lots).
    await tester.tap(find.byKey(const ValueKey('menu-/products')));
    await attendre(tester, find.byKey(ValueKey('produit-${para.id}')));
    await tester.tap(find.byKey(ValueKey('produit-${para.id}')));
    await attendre(tester, find.byKey(const ValueKey('fiche-designation')));
    await defilerJusqua(tester, 'fiche-lot-${lot.id}');
    await tester.tap(find.byKey(ValueKey('fiche-lot-${lot.id}')));
    await attendre(tester, find.byKey(const ValueKey('lot-retirer')));
    expect(find.text('1 boîte + 15 unités'), findsWidgets);

    await tester.tap(find.byKey(const ValueKey('lot-retirer')));
    await tester.pumpAndSettle();
    // Sans motif : refusé.
    await tester.tap(find.byKey(const ValueKey('retrait-confirmer')));
    await tester.pumpAndSettle();
    expect(find.text('Choisissez ou écrivez un motif.'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('motif-contrefacon')));
    await tester.enterText(
      find.byKey(const ValueKey('retrait-details')),
      'emballage suspect',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('retrait-confirmer')));
    await attendre(tester, find.byKey(const ValueKey('lot-retire')));

    expect(find.byKey(const ValueKey('lot-retirer')), findsNothing);
    expect(
      tester.widget<Text>(find.byKey(const ValueKey('lot-restant'))).data,
      'Rupture',
    );
    expect(await tester.runAsync(() => db.stockDao.stockProduit(para.id)), 0);
    final audit = await tester.runAsync(() => db.journalAuditDao.rechercher());
    final retrait = audit!
        .where((e) => e.action == ActionsAudit.retraitLot)
        .single;
    expect(
      jsonDecode(retrait.nouvelleValeur!)['motif'],
      'Produit contrefait : emballage suspect',
    );
    expect(retrait.utilisateurId, isNotNull);
  });

  testWidgets('filtre Achat / Vente / Tous', (tester) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    await tester.runAsync(() async {
      final para = await creerParacetamol(db);
      await creerLot(db, para.id, unites: 30, expiration: dansNJours(200));
      await vendre(db, para.id, quantite: 4);
    });
    await demarrerConnecte(tester, db);

    await tester.tap(find.byKey(const ValueKey('menu-/purchases')));
    await attendre(tester, find.byKey(const ValueKey('filtre-mouvements')));
    // Lot de stock initial : pas une ligne d'achat → aucun achat.
    expect(find.textContaining('Aucun mouvement'), findsOneWidget);

    await tester.tap(find.text('Vente').first);
    await attendre(tester, find.text('Paracétamol 500 mg'));
    expect(find.text('4 unités'), findsOneWidget);

    await tester.tap(find.text('Tous'));
    await attendre(tester, find.text('Paracétamol 500 mg'));
    expect(find.text('1 ligne'), findsOneWidget);
  });
}
