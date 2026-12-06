import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/achats_dao.dart';
import 'package:pharmagest/core/database/daos/ventes_dao.dart';
import 'package:pharmagest/core/database/exceptions.dart';

import 'outils_test_db.dart';

/// Règle : le stock = somme de quantite_restante_unites des lots
/// non expirés et non supprimés. Il n'est jamais saisi à la main.
void main() {
  late AppDatabase db;
  late Produit produit;

  setUp(() async {
    db = ouvrirBaseDeTest();
    produit = await creerParacetamol(db);
  });
  tearDown(() => db.close());

  group('Calcul du stock à partir des lots', () {
    test('aucune colonne de stock dans la table produits', () {
      final colonnes = db.produits.$columns.map((c) => c.name).toList();
      expect(
        colonnes.where((c) => c.contains('stock') && c != 'seuil_alerte_stock'),
        isEmpty,
      );
      expect(colonnes.where((c) => c.contains('quantite')), isEmpty);
    });

    test('produit sans lot : stock 0', () async {
      expect(await db.stockDao.stockProduit(produit.id), 0);
    });

    test('somme des lots non expirés', () async {
      await creerLot(db, produit.id, unites: 30, expiration: dansNJours(90));
      await creerLot(db, produit.id, unites: 60, expiration: dansNJours(400));
      expect(await db.stockDao.stockProduit(produit.id), 90);
    });

    test(
      'un lot expiré est exclu, un lot expirant aujourd\'hui compte',
      () async {
        await creerLot(db, produit.id, unites: 30, expiration: dansNJours(-1));
        await creerLot(db, produit.id, unites: 12, expiration: dansNJours(0));
        expect(await db.stockDao.stockProduit(produit.id), 12);
      },
    );

    test('un lot supprimé (logiquement) est exclu', () async {
      final lot = await creerLot(
        db,
        produit.id,
        unites: 30,
        expiration: dansNJours(90),
      );
      await creerLot(db, produit.id, unites: 10, expiration: dansNJours(90));
      await db.lotsDao.supprimer(lot.id);
      expect(await db.stockDao.stockProduit(produit.id), 10);
    });

    test('le stock d\'un autre produit n\'est pas mélangé', () async {
      final autre = await db.produitsDao.ajouter(
        ProduitsCompanion.insert(designation: 'Amoxicilline 500 mg'),
      );
      await creerLot(db, produit.id, unites: 30, expiration: dansNJours(90));
      await creerLot(db, autre.id, unites: 7, expiration: dansNJours(90));
      expect(await db.stockDao.stockProduit(produit.id), 30);
      expect(await db.stockDao.stocksParProduit(), {
        produit.id: 30,
        autre.id: 7,
      });
    });

    test('le stock dépend de la date : un lot devient expiré', () async {
      await creerLot(db, produit.id, unites: 30, expiration: dansNJours(10));
      expect(await db.stockDao.stockProduit(produit.id), 30);
      expect(
        await db.stockDao.stockProduit(produit.id, aLaDate: dansNJours(11)),
        0,
      );
    });

    test('le flux de stock se met à jour après une vente', () async {
      await creerLot(db, produit.id, unites: 30, expiration: dansNJours(90));
      final flux = db.stockDao.surveillerStockProduit(produit.id);
      expect(await flux.first, 30);
      await vendre(db, produit.id, quantite: 5);
      expect(await flux.first, 25);
    });
  });

  group('Les achats augmentent le stock en créant des lots', () {
    test('un achat de 2 lignes crée 2 lots et 2 lignes d\'achat', () async {
      final achat = await db.achatsDao.enregistrerAchat(
        devise: Devise.usd,
        lignes: [
          LigneAchatSaisie(
            produitId: produit.id,
            quantiteUnites: 90,
            prixAchatUnitaire: 4,
            dateExpiration: dansNJours(300),
            numeroLot: 'A123',
          ),
          LigneAchatSaisie(
            produitId: produit.id,
            quantiteUnites: 30,
            prixAchatUnitaire: 5,
            dateExpiration: dansNJours(100),
          ),
        ],
      );
      expect(achat.totalUsd, 90 * 4 + 30 * 5);
      expect(achat.totalCdf, 0);
      expect(await db.stockDao.stockProduit(produit.id), 120);
      expect(await db.achatsDao.lignesDeAchat(achat.id), hasLength(2));
      expect(await db.lotsDao.lotsDuProduit(produit.id), hasLength(2));
    });
  });

  group('Les ventes diminuent le stock via les lots (FEFO)', () {
    test(
      'vente au détail : le lot qui expire en premier sort d\'abord',
      () async {
        final lotTardif = await creerLot(
          db,
          produit.id,
          unites: 30,
          expiration: dansNJours(300),
          prixAchat: 6,
        );
        final lotProche = await creerLot(
          db,
          produit.id,
          unites: 10,
          expiration: dansNJours(30),
          prixAchat: 4,
        );

        final vente = await vendre(db, produit.id, quantite: 15);

        expect(await db.stockDao.stockProduit(produit.id), 25);
        final lignes = await db.ventesDao.lignesDeVente(vente.id);
        expect(lignes, hasLength(2));
        final parLot = {for (final l in lignes) l.lotId: l};
        expect(parLot[lotProche.id]!.quantiteUnites, 10);
        expect(parLot[lotProche.id]!.prixAchatUnitaire, 4);
        expect(parLot[lotTardif.id]!.quantiteUnites, 5);
        expect(parLot[lotTardif.id]!.prixAchatUnitaire, 6);
        // Le total des lignes est exact malgré la répartition.
        expect(lignes.fold<int>(0, (s, l) => s + l.totalLigne), 15 * 15);
        expect(vente.total, 225);
      },
    );

    test('vente à la boîte : une boîte = unites_par_boite unités', () async {
      await creerLot(db, produit.id, unites: 90, expiration: dansNJours(90));
      await vendre(
        db,
        produit.id,
        quantite: 2,
        mode: UniteVente.boite,
        prix: 300,
      );
      expect(await db.stockDao.stockProduit(produit.id), 30);
    });

    test('stock insuffisant : exception et RIEN n\'est enregistré', () async {
      await creerLot(db, produit.id, unites: 10, expiration: dansNJours(90));
      await expectLater(
        vendre(db, produit.id, quantite: 11),
        throwsA(isA<StockInsuffisantException>()),
      );
      expect(await db.stockDao.stockProduit(produit.id), 10);
      expect(await db.select(db.ventes).get(), isEmpty);
      expect(await db.select(db.lignesVente).get(), isEmpty);
    });

    test('un lot expiré n\'est jamais vendu', () async {
      await creerLot(db, produit.id, unites: 50, expiration: dansNJours(-5));
      await creerLot(db, produit.id, unites: 5, expiration: dansNJours(60));
      await expectLater(
        vendre(db, produit.id, quantite: 6),
        throwsA(isA<StockInsuffisantException>()),
      );
      await vendre(db, produit.id, quantite: 5);
      expect(await db.stockDao.stockProduit(produit.id), 0);
    });

    test('même produit sur deux lignes : le stock est bien contrôlé', () async {
      await creerLot(db, produit.id, unites: 10, expiration: dansNJours(90));
      final ligne = LigneVenteSaisie(
        produitId: produit.id,
        quantite: 6,
        mode: UniteVente.detail,
        prixUnitaire: 15,
      );
      await expectLater(
        db.ventesDao.enregistrerVente(
          lignes: [ligne, ligne],
          devise: Devise.usd,
          tauxDuJour: 2800,
          modePaiement: ModePaiement.especes,
        ),
        throwsA(isA<StockInsuffisantException>()),
      );
      expect(await db.stockDao.stockProduit(produit.id), 10);
    });

    test('annuler une vente remet les unités dans leurs lots', () async {
      await creerLot(db, produit.id, unites: 10, expiration: dansNJours(30));
      await creerLot(db, produit.id, unites: 30, expiration: dansNJours(300));
      final vente = await vendre(db, produit.id, quantite: 15);
      expect(await db.stockDao.stockProduit(produit.id), 25);

      await db.ventesDao.annulerVente(vente.id, motif: 'erreur de saisie');

      expect(await db.stockDao.stockProduit(produit.id), 40);
      final lots = await db.lotsDao.lotsDuProduit(produit.id);
      expect(lots.map((l) => l.quantiteRestanteUnites), [10, 30]);
      // Annuler deux fois ne rajoute pas de stock.
      await db.ventesDao.annulerVente(vente.id, motif: 'erreur de saisie');
      expect(await db.stockDao.stockProduit(produit.id), 40);
    });
  });

  group('Alertes de stock', () {
    test('seuil exprimé en boîtes pour un produit vendu à la boîte', () async {
      // Seuil par défaut 3 boîtes × 30 = 90 unités.
      await creerLot(db, produit.id, unites: 90, expiration: dansNJours(90));
      var alertes = await db.stockDao.produitsSousSeuil();
      expect(alertes.single.produit.id, produit.id);
      expect(alertes.single.stockUnites, 90);

      await creerLot(db, produit.id, unites: 1, expiration: dansNJours(90));
      alertes = await db.stockDao.produitsSousSeuil();
      expect(alertes, isEmpty);
    });

    test('lots qui expirent bientôt', () async {
      await creerLot(db, produit.id, unites: 5, expiration: dansNJours(20));
      await creerLot(db, produit.id, unites: 5, expiration: dansNJours(200));
      final lots = await db.lotsDao.lotsExpirantAvant(dansNJours(30));
      expect(lots, hasLength(1));
    });
  });
}
