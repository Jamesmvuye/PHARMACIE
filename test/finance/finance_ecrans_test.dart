import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart' as xl;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DateUtils;
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/ventes_dao.dart';
import 'package:pharmagest/features/finance/presentation/providers.dart';

import '../database/outils_test_db.dart';
import '../outils_app.dart';

String _texte(WidgetTester tester, String cle) => tester
    .widget<Text>(find.byKey(ValueKey(cle)))
    .data!
    .replaceAll(' ', ' ')
    .replaceAll(' ', ' ');

/// Fait défiler la liste des finances jusqu'à [cle] (bas puis haut).
Future<void> _voir(WidgetTester tester, String cle) async {
  final cible = find.byKey(ValueKey(cle));
  if (cible.evaluate().isEmpty) {
    try {
      await defilerJusqua(tester, cle, liste: 'finance-liste');
    } on StateError {
      await defilerJusqua(
        tester,
        cle,
        liste: 'finance-liste',
        versLeHaut: true,
      );
    }
  }
  await tester.ensureVisible(cible);
  await tester.pumpAndSettle();
}

/// Attend que [n] fichiers aient été exportés, puis laisse les messages
/// (SnackBar) se fermer.
Future<void> _attendreFichiers(
  WidgetTester tester,
  Map<String, Uint8List> fichiers,
  int n,
) async {
  for (var i = 0; i < 100 && fichiers.length < n; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  expect(fichiers, hasLength(n));
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'finances : rapport du jour en USD + CDF, ajout d\'une charge, gain net, '
    'graphique du mois, exports PDF et Excel',
    (tester) async {
      final db = ouvrirBaseDeTest();
      addTearDown(db.close);
      final fichiers = <String, Uint8List>{};
      await tester.runAsync(() async {
        final para = await creerParacetamol(db);
        await creerLot(db, para.id, unites: 100, expiration: dansNJours(400));
        await db.tauxChangeDao.definirTaux(2800);
        await db.ventesDao.enregistrerVente(
          lignes: [
            LigneVenteSaisie(
              produitId: para.id,
              quantite: 20,
              mode: UniteVente.detail,
              prixUnitaire: 50,
            ),
          ],
          devise: Devise.usd,
          tauxDuJour: 2800,
          modePaiement: ModePaiement.especes,
          date: DateTime.now().subtract(const Duration(minutes: 1)),
        ); // 10,00 $ ; coût 20 × 0,05 = 1,00 $
      });
      await demarrerConnecte(
        tester,
        db,
        overrides: [
          enregistrerFichierProvider.overrideWithValue((nom, octets, _) async {
            fichiers[nom] = octets;
            return true;
          }),
        ],
      );
      await tester.tap(find.byKey(const ValueKey('menu-/finance')));
      await attendre(tester, find.byKey(const ValueKey('finance-usd-ca')));

      expect(_texte(tester, 'finance-usd-ca'), '10,00 \$');
      expect(_texte(tester, 'finance-cdf-ca'), contains('28 000 FC'));
      expect(_texte(tester, 'finance-usd-cout'), '1,00 \$');
      expect(_texte(tester, 'finance-usd-brut'), '9,00 \$');
      expect(_texte(tester, 'finance-usd-stock'), '4,00 \$'); // 80 × 0,05 $
      expect(_texte(tester, 'finance-usd-net'), '9,00 \$');

      // Charge : transport 2,50 $.
      await _voir(tester, 'charge-ajouter');
      await tester.tap(find.byKey(const ValueKey('charge-ajouter')));
      await attendre(tester, find.byKey(const ValueKey('charge-montant')));
      await tester.tap(find.byKey(const ValueKey('charge-type-transport')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('charge-montant')),
        '2,50',
      );
      await tester.enterText(
        find.byKey(const ValueKey('charge-description')),
        'Taxi dépôt',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('charge-valider')));
      await attendre(tester, find.textContaining('Taxi dépôt'));
      await attendre(tester, find.text('6,50 \$'));
      expect(_texte(tester, 'finance-usd-charges'), '2,50 \$');
      expect(_texte(tester, 'finance-usd-net'), '6,50 \$');

      // Export PDF du rapport du jour.
      await _voir(tester, 'finance-export-pdf');
      await tester.tap(find.byKey(const ValueKey('finance-export-pdf')));
      await _attendreFichiers(tester, fichiers, 1);
      final pdf = fichiers.entries.single;
      expect(pdf.key, startsWith('rapport_'));
      expect(pdf.key, endsWith('.pdf'));
      expect(ascii.decode(pdf.value.sublist(0, 5)), '%PDF-');

      // Mois : graphique + tableau par jour.
      await _voir(tester, 'finance-mode-mois');
      await tester.tap(find.byKey(const ValueKey('finance-mode-mois')));
      await attendre(tester, find.byKey(const ValueKey('finance-graphique')));
      final aujourdhui = DateTime.now().day;
      final graphique = find.byKey(const ValueKey('finance-graphique'));
      await _voir(tester, 'finance-graphique');
      final zone = tester.getRect(graphique);
      final jours = DateUtils.getDaysInMonth(
        DateTime.now().year,
        DateTime.now().month,
      );
      final largeur = (zone.width - 72) / jours;
      await tester.tapAt(
        Offset(zone.left + 64 + (aujourdhui - 0.5) * largeur, zone.center.dy),
      );
      await tester.pump();
      expect(_texte(tester, 'finance-graphique-detail'), contains('10,00 \$'));
      expect(_texte(tester, 'finance-graphique-detail'), contains('9,00 \$'));
      await _voir(tester, 'finance-jour-$aujourdhui');
      expect(find.byKey(ValueKey('finance-jour-$aujourdhui')), findsOneWidget);

      // Excel du mois et inventaire des lots.
      await _voir(tester, 'finance-export-excel');
      await tester.tap(find.byKey(const ValueKey('finance-export-excel')));
      await _attendreFichiers(tester, fichiers, 2);

      await tester.tap(find.byKey(const ValueKey('finance-inventaire-excel')));
      await _attendreFichiers(tester, fichiers, 3);

      final lots = fichiers.entries.singleWhere(
        (e) => e.key.startsWith('inventaire_lots_'),
      );
      final feuille = xl.Excel.decodeBytes(lots.value).tables['Lots']!;
      expect(
        feuille.rows.expand((l) => l).map((c) => c?.value.toString()),
        contains('Paracétamol 500 mg'),
      );
    },
  );

  testWidgets('finances : invisibles pour un caissier', (tester) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    await demarrerConnecte(tester, db, role: RoleUtilisateur.caissier);
    expect(find.byKey(const ValueKey('menu-/finance')), findsNothing);
  });
}
