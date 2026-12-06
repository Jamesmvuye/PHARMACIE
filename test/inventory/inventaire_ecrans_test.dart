import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/ventes_dao.dart';
import 'package:pharmagest/features/sales/data/caisse_service.dart';
import 'package:pharmagest/features/sales/data/cloture_service.dart';

import '../database/outils_test_db.dart';
import '../outils_app.dart';

String _texte(WidgetTester tester, String cle) => tester
    .widget<Text>(find.byKey(ValueKey(cle)))
    .data!
    .replaceAll(' ', ' ')
    .replaceAll(' ', ' ');

/// Vente datée d'une minute plus tôt (les dates sont stockées à la
/// seconde : la période de clôture [début, maintenant) l'inclut à coup sûr).
Future<Vente> _vente(
  AppDatabase db,
  Produit p, {
  required int quantite,
  int prix = 15,
  Devise devise = Devise.usd,
  ModePaiement paiement = ModePaiement.especes,
  String? utilisateurId,
}) => db.ventesDao.enregistrerVente(
  lignes: [
    LigneVenteSaisie(
      produitId: p.id,
      quantite: quantite,
      mode: UniteVente.detail,
      prixUnitaire: prix,
    ),
  ],
  devise: devise,
  tauxDuJour: 2800,
  modePaiement: paiement,
  referencePaiement: paiement == ModePaiement.especes ? null : 'MP42',
  utilisateurId: utilisateurId,
  date: DateTime.now().subtract(const Duration(minutes: 1)),
);

void main() {
  testWidgets(
    'inventaire journalier : désignation, vendeur, mode, totaux par mode '
    'et par monnaie, sélecteur de date',
    (tester) async {
      final db = ouvrirBaseDeTest();
      addTearDown(db.close);
      await tester.runAsync(() async {
        final para = await creerParacetamol(db);
        await creerLot(db, para.id, unites: 500, expiration: dansNJours(300));
        final vic = await db.utilisateursDao.creer(
          nom: 'Victor',
          pin: '4444',
          role: RoleUtilisateur.vendeur,
        );
        await _vente(db, para, quantite: 2, utilisateurId: vic.id); // 0,30 $
        await _vente(
          db,
          para,
          quantite: 1,
          prix: 50000,
          devise: Devise.cdf,
          utilisateurId: vic.id,
        ); // 500 FC
        await _vente(
          db,
          para,
          quantite: 4,
          paiement: ModePaiement.mpesa,
          utilisateurId: vic.id,
        ); // 0,60 $
        final annulee = await _vente(db, para, quantite: 10);
        await db.ventesDao.annulerVente(annulee.id, motif: 'Erreur');
      });
      await demarrerConnecte(tester, db);
      await tester.tap(find.byKey(const ValueKey('menu-/inventory')));
      await attendre(tester, find.byKey(const ValueKey('journalier-ligne-0')));

      // La DÉSIGNATION est affichée, jamais de code.
      expect(find.text('Paracétamol 500 mg'), findsWidgets);
      expect(find.text('Victor'), findsNWidgets(3));
      expect(find.text('M-Pesa'), findsWidgets);

      expect(_texte(tester, 'journalier-total-especes-USD'), contains('0,30'));
      expect(_texte(tester, 'journalier-total-especes-CDF'), contains('500'));
      expect(_texte(tester, 'journalier-total-mpesa-USD'), contains('0,60'));
      // Total par monnaie : l'annulée (1,50 $) est exclue.
      expect(_texte(tester, 'journalier-total-USD'), contains('0,90'));
      expect(_texte(tester, 'journalier-total-CDF'), contains('500'));

      // La vente annulée est listée, barrée.
      await defilerJusqua(
        tester,
        'journalier-ligne-3',
        liste: 'journalier-liste',
      );
      final barree = tester.widgetList<Text>(
        find.descendant(
          of: find.byKey(const ValueKey('journalier-ligne-3')),
          matching: find.byType(Text),
        ),
      );
      expect(
        barree.any((t) => t.style?.decoration == TextDecoration.lineThrough),
        isTrue,
      );

      // Jour précédent : aucune vente.
      await defilerJusqua(
        tester,
        'journalier-precedent',
        versLeHaut: true,
        liste: 'journalier-liste',
      );
      await tester.tap(find.byKey(const ValueKey('journalier-precedent')));
      await attendre(tester, find.text('Aucune vente ce jour-là.'));
      expect(find.byKey(const ValueKey('journalier-ligne-0')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('journalier-suivant')));
      await attendre(tester, find.byKey(const ValueKey('journalier-ligne-0')));
    },
  );

  testWidgets(
    'inventaire physique : comptage, écart affiché, correction avec motif '
    'et journal d\'audit',
    (tester) async {
      final db = ouvrirBaseDeTest();
      addTearDown(db.close);
      late Produit para;
      await tester.runAsync(() async {
        para = await creerParacetamol(db);
        await creerLot(db, para.id, unites: 60, expiration: dansNJours(300));
      });
      await demarrerConnecte(tester, db, role: RoleUtilisateur.gerant);
      await tester.tap(find.byKey(const ValueKey('menu-/inventory')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('onglet-physique')));
      await attendre(
        tester,
        find.byKey(ValueKey('inventaire-compter-${para.id}')),
      );

      // On compte 1 boîte + 20 unités = 50 (théorique : 60).
      await tester.tap(find.byKey(ValueKey('inventaire-compter-${para.id}')));
      await attendre(tester, find.byKey(const ValueKey('comptage-boites')));
      await tester.enterText(
        find.byKey(const ValueKey('comptage-boites')),
        '1',
      );
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('comptage-unites')),
        '20',
      );
      await tester.pump();
      expect(_texte(tester, 'comptage-ecart'), contains('−'));
      await tester.tap(find.byKey(const ValueKey('comptage-valider')));
      await tester.pumpAndSettle();

      expect(_texte(tester, 'inventaire-ecart-${para.id}'), contains('−'));
      expect(_texte(tester, 'inventaire-ecart-${para.id}'), contains('10'));

      // Correction : motif obligatoire.
      await tester.tap(find.byKey(ValueKey('inventaire-corriger-${para.id}')));
      await attendre(tester, find.byKey(const ValueKey('correction-valider')));
      await tester.tap(find.byKey(const ValueKey('correction-valider')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('correction-valider')), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('correction-motif-casse')));
      await tester.pump();
      await tester.enterText(
        find.byKey(const ValueKey('correction-details')),
        'flacon tombé',
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('correction-valider')));
      await attendre(tester, find.textContaining('Stock corrigé'));

      expect(
        await tester.runAsync(() => db.stockDao.stockProduit(para.id)),
        50,
      );
      final audit = (await tester.runAsync(db.journalAuditDao.rechercher))!
          .where((e) => e.action == ActionsAudit.ajustementInventaire)
          .single;
      expect(audit.nouvelleValeur, contains('Casse : flacon tombé'));
      await attendre(tester, find.textContaining('Pas d\'écart'));
    },
  );

  testWidgets('un caissier n\'accède pas à l\'inventaire', (tester) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    await demarrerConnecte(tester, db, role: RoleUtilisateur.caissier);
    expect(find.byKey(const ValueKey('menu-/inventory')), findsNothing);
  });

  testWidgets(
    'clôture de caisse : attendu espèces, écart, confirmation, ticket, '
    'historique',
    (tester) async {
      final db = ouvrirBaseDeTest();
      addTearDown(db.close);
      await tester.runAsync(() async {
        final para = await creerParacetamol(db);
        await creerLot(db, para.id, unites: 500, expiration: dansNJours(300));
        await CaisseService(db).definirTauxDuJour(2800);
        await _vente(db, para, quantite: 100); // 15,00 $ espèces
        await _vente(db, para, quantite: 20, paiement: ModePaiement.mpesa);
      });
      await demarrerConnecte(tester, db, role: RoleUtilisateur.caissier);
      await tester.tap(find.byKey(const ValueKey('menu-/sales')));
      await attendre(tester, find.byKey(const ValueKey('bouton-cloture')));
      await tester.tap(find.byKey(const ValueKey('bouton-cloture')));
      await attendre(tester, find.byKey(const ValueKey('cloture-attendu-USD')));

      // Mobile Money n'est PAS dans l'attendu.
      expect(_texte(tester, 'cloture-attendu-USD'), contains('15,00'));
      expect(find.text('M-Pesa'), findsWidgets);

      await tester.enterText(
        find.byKey(const ValueKey('cloture-compte-USD')),
        '14,50',
      );
      await tester.pump();
      expect(_texte(tester, 'cloture-ecart-USD'), contains('0,50'));

      await defilerJusqua(tester, 'cloture-valider', liste: 'cloture-liste');
      await tester.drag(
        find.byKey(const ValueKey('cloture-liste')),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('cloture-valider')));
      await attendre(tester, find.byKey(const ValueKey('cloture-confirmer')));
      await tester.tap(find.byKey(const ValueKey('cloture-confirmer')));
      await attendre(
        tester,
        find.byKey(const ValueKey('dialogue-cloture-terminee')),
      );

      final c = (await tester.runAsync(() => ClotureService(db).historique()))!
          .single
          .$1;
      expect(c.attenduUsd, 1500);
      expect(c.compteUsd, 1450);
      expect(c.ecartUsd, -50);
      expect(c.compteCdf, 0);

      // Aperçu du ticket de clôture.
      await tester.tap(find.byKey(const ValueKey('cloture-apercu')));
      await attendre(tester, find.byKey(const ValueKey('recu-texte')));
      final ticket = _texte(tester, 'recu-texte');
      expect(ticket, contains('Pharmacie Test'));
      expect(ticket, contains('CLOTURE DE CAISSE'));
      expect(ticket, contains('Test'));
      expect(ticket, contains('-0,50'));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      if (find
          .byKey(const ValueKey('dialogue-cloture-terminee'))
          .evaluate()
          .isNotEmpty) {
        await tester.tapAt(const Offset(5, 5));
        await tester.pumpAndSettle();
      }

      // Nouvelle période : attendu remis à zéro ; la clôture est listée.
      await attendre(tester, find.byKey(ValueKey('cloture-${c.id}')));
      expect(_texte(tester, 'cloture-attendu-USD'), contains('0,00'));
    },
  );
}
