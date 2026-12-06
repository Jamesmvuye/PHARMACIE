import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/ventes_dao.dart';
import 'package:pharmagest/features/inventory/data/inventaire_service.dart';

import '../database/outils_test_db.dart';

void main() {
  late AppDatabase db;
  late InventaireService service;
  late Produit para; // boîtes de 30
  late Utilisateur gerant, caissier;

  setUp(() async {
    db = ouvrirBaseDeTest();
    service = InventaireService(db);
    para = await creerParacetamol(db);
    gerant = await db.utilisateursDao.creer(
      nom: 'Gil',
      pin: '2222',
      role: RoleUtilisateur.gerant,
    );
    caissier = await db.utilisateursDao.creer(
      nom: 'Cathy',
      pin: '3333',
      role: RoleUtilisateur.caissier,
    );
  });
  tearDown(() => db.close());

  Future<List<EntreeAudit>> audits() async =>
      (await db.journalAuditDao.rechercher())
          .where((e) => e.action == ActionsAudit.ajustementInventaire)
          .toList();

  group('Inventaire physique : correction', () {
    test(
      'manque retiré FEFO (le lot qui expire le plus tôt d\'abord)',
      () async {
        final tot = await creerLot(
          db,
          para.id,
          unites: 20,
          expiration: dansNJours(200),
        );
        final tard = await creerLot(
          db,
          para.id,
          unites: 40,
          expiration: dansNJours(500),
        );
        final ecart = await service.corriger(
          acteur: gerant,
          produitId: para.id,
          compteUnites: 35,
          motif: 'Casse',
        );
        expect(ecart, -25);
        expect(await db.stockDao.stockProduit(para.id), 35);
        expect((await db.lotsDao.parId(tot.id))!.quantiteRestanteUnites, 0);
        expect((await db.lotsDao.parId(tard.id))!.quantiteRestanteUnites, 35);

        final a = await audits();
        expect(a, hasLength(2));
        final nouvelle = jsonDecode(a.first.nouvelleValeur!) as Map;
        expect(nouvelle['motif'], 'Casse');
        expect(nouvelle['ecart'], -25);
        expect(nouvelle['stock_compte'], 35);
        final ancienne = jsonDecode(a.first.ancienneValeur!) as Map;
        expect(ancienne['stock_theorique'], 60);
      },
    );

    test(
      'excédent : nouveau lot INVENTAIRE au dernier prix d\'achat',
      () async {
        await creerLot(
          db,
          para.id,
          unites: 30,
          expiration: dansNJours(300),
          prixAchat: 7,
        );
        final expiration = dansNJours(600);
        final ecart = await service.corriger(
          acteur: gerant,
          produitId: para.id,
          compteUnites: 42,
          motif: 'Erreur de saisie',
          expirationExcedent: expiration,
        );
        expect(ecart, 12);
        expect(await db.stockDao.stockProduit(para.id), 42);
        final nouveau = (await db.lotsDao.lotsDuProduit(para.id))
            .singleWhere((l) => l.numeroLot == 'INVENTAIRE');
        expect(nouveau.quantiteRestanteUnites, 12);
        expect(nouveau.prixAchatUnitaire, 7);
        expect(nouveau.dateExpiration, expiration);
        expect(await audits(), hasLength(1));
      },
    );

    test('excédent sans date d\'expiration ou périmé : refusé', () async {
      await creerLot(db, para.id, unites: 10, expiration: dansNJours(300));
      expect(
        () => service.corriger(
          acteur: gerant,
          produitId: para.id,
          compteUnites: 20,
          motif: 'Autre',
        ),
        throwsArgumentError,
      );
      expect(
        () => service.corriger(
          acteur: gerant,
          produitId: para.id,
          compteUnites: 20,
          motif: 'Autre',
          expirationExcedent: dansNJours(-1),
        ),
        throwsArgumentError,
      );
      expect(await db.stockDao.stockProduit(para.id), 10);
    });

    test('pas d\'écart : rien ne change, rien n\'est tracé', () async {
      await creerLot(db, para.id, unites: 10, expiration: dansNJours(300));
      expect(
        await service.corriger(
          acteur: gerant,
          produitId: para.id,
          compteUnites: 10,
          motif: 'Contrôle',
        ),
        0,
      );
      expect(await audits(), isEmpty);
    });

    test('motif vide ou quantité négative : refusé', () async {
      await creerLot(db, para.id, unites: 10, expiration: dansNJours(300));
      expect(
        () => service.corriger(
          acteur: gerant,
          produitId: para.id,
          compteUnites: 5,
          motif: '   ',
        ),
        throwsArgumentError,
      );
      expect(
        () => service.corriger(
          acteur: gerant,
          produitId: para.id,
          compteUnites: -1,
          motif: 'Casse',
        ),
        throwsArgumentError,
      );
    });

    test('un caissier ne peut pas corriger le stock', () async {
      await creerLot(db, para.id, unites: 10, expiration: dansNJours(300));
      expect(
        () => service.corriger(
          acteur: caissier,
          produitId: para.id,
          compteUnites: 5,
          motif: 'Casse',
        ),
        throwsA(isA<CorrectionRefuseeException>()),
      );
      expect(await db.stockDao.stockProduit(para.id), 10);
    });
  });

  group('Inventaire journalier', () {
    test(
      'désignation, totaux par mode et par monnaie, annulées exclues',
      () async {
        await creerLot(db, para.id, unites: 500, expiration: dansNJours(300));
        final jour = DateTime(2026, 12, 1);
        Future<Vente> vente(
          int heure, {
          int quantite = 2,
          UniteVente mode = UniteVente.detail,
          int prix = 15,
          Devise devise = Devise.usd,
          ModePaiement paiement = ModePaiement.especes,
          DateTime? autreJour,
        }) => db.ventesDao.enregistrerVente(
          lignes: [
            LigneVenteSaisie(
              produitId: para.id,
              quantite: quantite,
              mode: mode,
              prixUnitaire: prix,
            ),
          ],
          devise: devise,
          tauxDuJour: 2800,
          modePaiement: paiement,
          referencePaiement: paiement == ModePaiement.especes ? null : 'R1',
          utilisateurId: caissier.id,
          date: (autreJour ?? jour).add(Duration(hours: heure)),
        );

        await vente(9, quantite: 1, mode: UniteVente.boite, prix: 300); // 300
        await vente(10); // 30 USD espèces
        await vente(11, prix: 500, devise: Devise.cdf); // 1 000 CDF espèces
        await vente(12, paiement: ModePaiement.mpesa); // 30 USD M-Pesa
        final annulee = await vente(13, quantite: 10); // 150, annulée
        await db.ventesDao.annulerVente(annulee.id, motif: 'Erreur');
        await vente(9, autreJour: DateTime(2026, 11, 30)); // autre jour

        final inv = await service.journee(jour);
        expect(inv.lignes, hasLength(5));
        expect(inv.lignes.first.produit.designation, 'Paracétamol 500 mg');
        expect(inv.lignes.first.mode, UniteVente.boite);
        expect(inv.lignes.first.quantite, 1);
        expect(inv.lignes.first.total, 300);
        expect(inv.lignes.first.vendeur, 'Cathy');
        expect(inv.lignes.last.annulee, isTrue);

        expect(inv.totauxParMode[ModePaiement.especes], {
          Devise.usd: 330,
          Devise.cdf: 1000,
        });
        expect(inv.totauxParMode[ModePaiement.mpesa], {Devise.usd: 30});
        expect(inv.totauxParDevise, {Devise.usd: 360, Devise.cdf: 1000});
        expect(inv.nombreVentes, 4);
        expect(inv.nombreAnnulees, 1);
      },
    );
  });
}
