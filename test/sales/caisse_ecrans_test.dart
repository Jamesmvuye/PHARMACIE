import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/sales/data/caisse_service.dart';
import 'package:pharmagest/features/sales/domain/panier.dart';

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

Future<void> _ouvrirCaisse(WidgetTester tester) async {
  await tester.tap(find.byKey(const ValueKey('menu-/sales')));
  await attendre(tester, find.byKey(const ValueKey('caisse-recherche')));
}

/// Cherche [texte] et ajoute le produit [p] au panier.
Future<void> _ajouter(WidgetTester tester, String texte, Produit p) async {
  await tester.enterText(find.byKey(const ValueKey('caisse-recherche')), texte);
  await _laisserChercher(tester);
  await attendre(tester, find.byKey(ValueKey('caisse-produit-${p.id}')));
  await tester.tap(find.byKey(ValueKey('caisse-produit-${p.id}')));
  await attendre(tester, find.byKey(const ValueKey('panier-0')));
}

String _texte(WidgetTester tester, String cle) =>
    tester.widget<Text>(find.byKey(ValueKey(cle))).data!;

void main() {
  testWidgets(
    'caisse : taux demandé, stock 10, vente de 3 → l\'écran Produits affiche 7',
    (tester) async {
      final db = ouvrirBaseDeTest();
      addTearDown(db.close);
      late Produit para;
      await tester.runAsync(() async {
        para = await creerParacetamol(db);
        await creerLot(db, para.id, unites: 10, expiration: dansNJours(200));
      });
      await demarrerConnecte(tester, db);
      await _ouvrirCaisse(tester);

      // Aucun taux aujourd'hui : il est demandé avant la première vente.
      await attendre(tester, find.byKey(const ValueKey('taux-saisie')));
      await tester.enterText(find.byKey(const ValueKey('taux-saisie')), '2800');
      await tester.tap(find.byKey(const ValueKey('taux-valider')));
      await attendre(tester, find.textContaining('Taux : 1'));
      expect(await tester.runAsync(() => CaisseService(db).tauxDuJour()), 2800);

      // Recherche par désignation, vente au détail, 3 unités.
      await _ajouter(tester, 'parac', para);
      await tester.tap(find.byKey(const ValueKey('panier-0-mode-detail')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('panier-0-plus')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('panier-0-plus')));
      await tester.pumpAndSettle();
      expect(_texte(tester, 'caisse-total-usd'), 'Total : 0,45 \$');
      expect(_texte(tester, 'caisse-total-cdf'), contains('1'));
      expect(_texte(tester, 'caisse-total-cdf'), contains('260'));
      expect(_texte(tester, 'caisse-total-cdf'), contains('FC'));

      // Encaissement en espèces.
      await tester.tap(find.byKey(const ValueKey('bouton-encaisser')));
      await attendre(tester, find.byKey(const ValueKey('paiement-valider')));
      await tester.tap(find.byKey(const ValueKey('paiement-valider')));
      await attendre(
        tester,
        find.byKey(const ValueKey('dialogue-vente-terminee')),
      );

      // LE stock a diminué.
      expect(await tester.runAsync(() => db.stockDao.stockProduit(para.id)), 7);

      // Aperçu du reçu : nom de la pharmacie, total, paiement, vendeur.
      await tester.tap(find.byKey(const ValueKey('recu-apercu')));
      await attendre(tester, find.byKey(const ValueKey('recu-texte')));
      final recu = _texte(tester, 'recu-texte').replaceAll(' ', ' ');
      expect(recu, contains('Pharmacie Test'));
      expect(recu, contains('Paracétamol 500 mg'));
      expect(recu, contains('3 unités x 0,15 \$'));
      expect(recu, contains('1 260 FC')); // total dans les deux monnaies
      expect(recu, contains('Espèces'));
      expect(recu, contains('Test'));
      await tester.tap(find.text('Fermer'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('vente-nouvelle')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('panier-0')), findsNothing);

      // L'écran Produits affiche 7.
      await tester.tap(find.byKey(const ValueKey('menu-/products')));
      await attendre(tester, find.text('7 unités'));
    },
  );

  testWidgets('stock insuffisant : la caisse refuse, rien n\'est écrit', (
    tester,
  ) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    late Produit para;
    await tester.runAsync(() async {
      para = await creerParacetamol(db);
      await creerLot(db, para.id, unites: 10, expiration: dansNJours(200));
      await db.tauxChangeDao.definirTaux(2800);
    });
    await demarrerConnecte(tester, db);
    await _ouvrirCaisse(tester);
    await _ajouter(tester, 'parac', para);
    // Par défaut à la boîte (30 unités) alors qu'il n'en reste que 10.
    expect(find.byKey(const ValueKey('panier-0-stock')), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bouton-encaisser')));
    await attendre(tester, find.textContaining('Stock insuffisant'));
    expect(find.byKey(const ValueKey('paiement-valider')), findsNothing);
    expect(await tester.runAsync(() => db.stockDao.stockProduit(para.id)), 10);
  });

  testWidgets('annulation par le gérant, avec motif : le stock revient à 10', (
    tester,
  ) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    late Produit para;
    late Vente vente;
    await tester.runAsync(() async {
      para = await creerParacetamol(db);
      await creerLot(db, para.id, unites: 10, expiration: dansNJours(200));
      await db.tauxChangeDao.definirTaux(2800);
      vente = await vendre(db, para.id, quantite: 3);
    });
    await demarrerConnecte(tester, db, role: RoleUtilisateur.gerant);
    await _ouvrirCaisse(tester);
    await tester.tap(find.byKey(const ValueKey('bouton-ventes-jour')));
    await attendre(tester, find.byKey(ValueKey('vente-${vente.id}')));
    await tester.tap(find.byKey(ValueKey('vente-${vente.id}')));
    await attendre(tester, find.byKey(const ValueKey('vente-annuler')));

    await tester.tap(find.byKey(const ValueKey('vente-annuler')));
    await tester.pumpAndSettle();
    // Motif obligatoire.
    await tester.tap(find.byKey(const ValueKey('annulation-confirmer')));
    await tester.pumpAndSettle();
    expect(
      find.text('Le motif de l\'annulation est obligatoire.'),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('annulation-motif')),
      'Erreur de produit',
    );
    await tester.tap(find.byKey(const ValueKey('annulation-confirmer')));
    await attendre(tester, find.byKey(const ValueKey('vente-annulee')));

    expect(await tester.runAsync(() => db.stockDao.stockProduit(para.id)), 10);
    expect(find.byKey(const ValueKey('vente-annuler')), findsNothing);
    final audit = await tester.runAsync(() => db.journalAuditDao.rechercher());
    expect(
      audit!.any(
        (e) =>
            e.action == ActionsAudit.annulation &&
            e.nouvelleValeur!.contains('Erreur de produit'),
      ),
      isTrue,
    );
  });

  testWidgets('caissier : pas de bouton « Annuler la vente »', (tester) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    late Vente vente;
    await tester.runAsync(() async {
      final para = await creerParacetamol(db);
      await creerLot(db, para.id, unites: 10, expiration: dansNJours(200));
      await db.tauxChangeDao.definirTaux(2800);
      vente = await vendre(db, para.id, quantite: 3);
    });
    await demarrerConnecte(tester, db, role: RoleUtilisateur.caissier);
    await _ouvrirCaisse(tester);
    await tester.tap(find.byKey(const ValueKey('bouton-ventes-jour')));
    await attendre(tester, find.byKey(ValueKey('vente-${vente.id}')));
    await tester.tap(find.byKey(ValueKey('vente-${vente.id}')));
    await attendre(tester, find.byKey(const ValueKey('vente-reimprimer')));
    expect(find.byKey(const ValueKey('vente-annuler')), findsNothing);
  });

  testWidgets('dettes : remboursement partiel, historique du client', (
    tester,
  ) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    late Vente vente;
    await tester.runAsync(() async {
      final para = await creerParacetamol(db);
      await creerLot(db, para.id, unites: 45, expiration: dansNJours(200));
      await db.tauxChangeDao.definirTaux(2800);
      final victor = await db.utilisateursDao.creer(
        nom: 'Victor',
        pin: '4444',
        role: RoleUtilisateur.vendeur,
      );
      vente = await CaisseService(db).valider(
        lignes: [LignePanier.pour(para, mode: UniteVente.boite)],
        encaissement: const Encaissement(
          mode: ModePaiement.credit,
          devise: Devise.usd,
          client: NouveauClient(nom: 'Maman Fifi', telephone: '0810000000'),
        ),
        taux: 2800,
        vendeur: victor,
      );
    });
    await demarrerConnecte(tester, db);
    await _ouvrirCaisse(tester);
    await tester.tap(find.byKey(const ValueKey('bouton-dettes')));
    final debiteur = find.byKey(ValueKey('debiteur-${vente.clientId}'));
    await attendre(tester, debiteur);
    expect(
      find.descendant(of: debiteur, matching: find.text('3,00 \$')),
      findsOneWidget,
    );
    await tester.tap(debiteur);
    await attendre(tester, find.byKey(const ValueKey('bouton-rembourser')));
    expect(_texte(tester, 'dette-reste'), 'Reste dû : 3,00 \$');

    await tester.tap(find.byKey(const ValueKey('bouton-rembourser')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('remboursement-montant')),
      '1',
    );
    await tester.tap(find.byKey(const ValueKey('remboursement-valider')));
    await attendre(tester, find.text('Reste dû : 2,00 \$'));
    expect(find.text('1,00 \$'), findsOneWidget); // le remboursement

    // Plus que ce qui est dû : refusé dans la boîte de dialogue.
    await tester.tap(find.byKey(const ValueKey('bouton-rembourser')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const ValueKey('remboursement-montant')),
      '5',
    );
    await tester.tap(find.byKey(const ValueKey('remboursement-valider')));
    await tester.pumpAndSettle();
    expect(find.textContaining('dépasse ce qui est dû'), findsOneWidget);
  });

  testWidgets('licence gratuite : la 31e vente du mois est bloquée', (
    tester,
  ) async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    late Produit para;
    await tester.runAsync(() async {
      para = await creerParacetamol(db);
      await creerLot(db, para.id, unites: 1000, expiration: dansNJours(200));
      await db.tauxChangeDao.definirTaux(2800);
      for (var i = 0; i < 30; i++) {
        await vendre(db, para.id, quantite: 1);
      }
    });
    await demarrerConnecte(tester, db);
    await _ouvrirCaisse(tester);
    await _ajouter(tester, 'parac', para);
    await tester.tap(find.byKey(const ValueKey('bouton-encaisser')));
    await attendre(tester, find.byKey(const ValueKey('paiement-valider')));
    await tester.tap(find.byKey(const ValueKey('paiement-valider')));
    await attendre(tester, find.byKey(const ValueKey('dialogue-licence')));
    expect(find.textContaining('Activez la licence'), findsOneWidget);
    expect(
      await tester.runAsync(() => db.stockDao.stockProduit(para.id)),
      1000 - 30,
    );
  });
}
