import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/alerts/presentation/marquage.dart';
import 'package:pharmagest/features/alerts/presentation/providers.dart';

import '../database/outils_test_db.dart';
import '../outils_app.dart';

Future<Produit> _produit(AppDatabase db, String nom) => db.produitsDao.ajouter(
  ProduitsCompanion.insert(
    designation: nom,
    unitesParBoite: const Value(30),
    prixVenteBoite: const Value(300),
    prixVenteUnite: const Value(15),
  ),
);

/// Libellé du badge du menu « Alertes » (null : pas de badge).
String? _badge(WidgetTester tester) {
  final f = find.descendant(
    of: find.byKey(const ValueKey('badge-alertes')),
    matching: find.byType(Text),
  );
  return f.evaluate().isEmpty ? null : tester.widget<Text>(f).data;
}

BoxDecoration? _decoration(WidgetTester tester, String id) =>
    tester
            .widget<Container>(find.byKey(ValueKey('ligne-produit-$id')))
            .decoration
        as BoxDecoration?;

void main() {
  testWidgets(
    'liste des produits : bordure rouge (≤ 3 mois), fond rouge (périmé), '
    'stock orange (≤ seuil)',
    (tester) async {
      final db = ouvrirBaseDeTest();
      addTearDown(db.close);
      late Produit bientot, perime, normal;
      await tester.runAsync(() async {
        bientot = await _produit(db, 'Amoxicilline');
        await creerLot(db, bientot.id, unites: 10, expiration: dansNJours(20));
        perime = await _produit(db, 'Ibuprofène');
        await creerLot(db, perime.id, unites: 200, expiration: dansNJours(200));
        await creerLot(db, perime.id, unites: 6, expiration: dansNJours(-3));
        normal = await _produit(db, 'Zinc');
        await creerLot(db, normal.id, unites: 200, expiration: dansNJours(200));
      });
      await demarrerConnecte(tester, db);
      await tester.tap(find.byKey(const ValueKey('menu-/products')));
      await attendre(
        tester,
        find.byKey(ValueKey('ligne-produit-${normal.id}')),
      );

      final b = _decoration(tester, bientot.id)!;
      expect((b.border! as Border).top.color, rougeAlerte);
      expect(b.color, isNull);
      expect(
        tester
            .widget<Text>(find.byKey(ValueKey('stock-${bientot.id}')))
            .style
            ?.color,
        orangeStockBas,
      );

      final p = _decoration(tester, perime.id)!;
      expect(p.color, fondPerime);
      expect((p.border! as Border).top.color, rougeAlerte);
      expect(find.textContaining('dont périmé'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(ValueKey('stock-${perime.id}')))
            .style
            ?.color,
        isNot(orangeStockBas), // 200 unités > seuil de 90
      );

      final n = _decoration(tester, normal.id);
      expect(n?.color, isNull);
      // Simple trait de séparation gris, pas de bordure rouge.
      expect((n!.border! as Border).top.style, BorderStyle.none);
      expect((n.border! as Border).bottom.color, isNot(rougeAlerte));
      expect(
        tester
            .widget<Text>(find.byKey(ValueKey('stock-${normal.id}')))
            .style
            ?.color,
        isNull,
      );

      // Fiche produit : le lot périmé est affiché, fond rouge, bloqué.
      late Lot lotPerime;
      await tester.runAsync(() async {
        lotPerime = (await db.lotsDao.lotsDuProduit(perime.id)).first;
      });
      await tester.tap(find.text('Ibuprofène'));
      await attendre(tester, find.byKey(const ValueKey('fiche-liste')));
      await defilerJusqua(tester, 'fiche-lot-${lotPerime.id}');
      expect(
        find.descendant(
          of: find.byKey(ValueKey('fiche-lot-${lotPerime.id}')),
          matching: find.text('PÉRIMÉ — bloqué à la vente'),
        ),
        findsOneWidget,
      );
      final cadre = tester.widget<Container>(
        find
            .descendant(
              of: find.byKey(ValueKey('fiche-lot-${lotPerime.id}')),
              matching: find.byType(Container),
            )
            .first,
      );
      expect((cadre.decoration! as BoxDecoration).color, fondPerime);
    },
  );

  testWidgets('compteur sur le menu et le tableau de bord, onglets triés, '
      'réquisition par WhatsApp', (tester) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    final liens = <Uri>[];
    late Produit amox, ibu;
    late Lot lotPerime;
    await tester.runAsync(() async {
      amox = await _produit(db, 'Amoxicilline');
      await creerLot(db, amox.id, unites: 30, expiration: dansNJours(20));
      ibu = await _produit(db, 'Ibuprofène');
      await creerLot(db, ibu.id, unites: 200, expiration: dansNJours(200));
      lotPerime = await creerLot(
        db,
        ibu.id,
        unites: 6,
        expiration: dansNJours(-3),
      );
    });
    await demarrerConnecte(
      tester,
      db,
      overrides: [
        ouvrirLienProvider.overrideWithValue((uri) async {
          liens.add(uri);
          return true;
        }),
      ],
    );

    // 2 lots (péremption) + 1 produit en stock bas (Amoxicilline : 1 boîte).
    await attendre(tester, find.byKey(const ValueKey('badge-alertes')));
    expect(_badge(tester), '3');
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('tableau-peremption')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );
    expect(find.text('dont 1 lot périmé'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('tableau-stock-bas')),
        matching: find.text('1'),
      ),
      findsOneWidget,
    );

    // Onglet Péremption : le périmé d'abord.
    await tester.tap(find.byKey(const ValueKey('tableau-peremption')));
    await attendre(tester, find.byKey(const ValueKey('liste-peremption')));
    expect(find.text('Péremption (2)'), findsOneWidget);
    expect(find.text('Stock bas (1)'), findsOneWidget);
    final yPerime = tester
        .getTopLeft(find.byKey(ValueKey('alerte-lot-${lotPerime.id}')))
        .dy;
    final yAmox = tester.getTopLeft(find.text('Amoxicilline')).dy;
    expect(yPerime, lessThan(yAmox));

    // Onglet Stock bas.
    await tester.tap(find.byKey(const ValueKey('onglet-stock')));
    await tester.pumpAndSettle();
    expect(find.byKey(ValueKey('alerte-stock-${amox.id}')), findsOneWidget);

    // Réquisition : 5 boîtes suggérées (2 × 3 − 1), puis 6.
    await tester.tap(find.byKey(const ValueKey('bouton-requisition')));
    await attendre(
      tester,
      find.byKey(ValueKey('requisition-quantite-${amox.id}')),
    );
    expect(
      tester
          .widget<Text>(find.byKey(ValueKey('requisition-quantite-${amox.id}')))
          .data,
      '5 boîtes',
    );
    await tester.tap(find.byKey(ValueKey('requisition-plus-${amox.id}')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('requisition-whatsapp')));
    await tester.pumpAndSettle();
    expect(liens, hasLength(1));
    expect(liens.single.host, 'wa.me');
    final texte = liens.single.queryParameters['text']!;
    expect(texte, contains('Pharmacie Test'));
    expect(texte, contains('1. Amoxicilline : *6 boîtes*'));
  });

  testWidgets('après une vente, le compteur d\'alertes est recalculé', (
    tester,
  ) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    late Produit para;
    await tester.runAsync(() async {
      para = await creerParacetamol(db); // seuil 3 boîtes = 90 unités
      await creerLot(db, para.id, unites: 100, expiration: dansNJours(200));
      await db.tauxChangeDao.definirTaux(2800);
    });
    await demarrerConnecte(tester, db);
    await tester.tap(find.byKey(const ValueKey('menu-/sales')));
    await attendre(tester, find.byKey(const ValueKey('caisse-recherche')));
    expect(_badge(tester), isNull); // 100 > 90 : aucune alerte

    // Vente de 11 unités → 89 ≤ 90 : stock bas.
    await tester.enterText(
      find.byKey(const ValueKey('caisse-recherche')),
      'parac',
    );
    await tester.pump(const Duration(milliseconds: 250));
    await attendre(tester, find.byKey(ValueKey('caisse-produit-${para.id}')));
    await tester.tap(find.byKey(ValueKey('caisse-produit-${para.id}')));
    await attendre(tester, find.byKey(const ValueKey('panier-0')));
    await tester.tap(find.byKey(const ValueKey('panier-0-mode-detail')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('panier-0-quantite')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('saisie-nombre')), '11');
    await tester.tap(find.byKey(const ValueKey('saisie-nombre-valider')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('bouton-encaisser')));
    await attendre(tester, find.byKey(const ValueKey('paiement-valider')));
    await tester.tap(find.byKey(const ValueKey('paiement-valider')));
    await attendre(tester, find.byKey(const ValueKey('vente-nouvelle')));
    await tester.tap(find.byKey(const ValueKey('vente-nouvelle')));
    await attendre(tester, find.byKey(const ValueKey('badge-alertes')));
    expect(_badge(tester), '1');
  });
}
