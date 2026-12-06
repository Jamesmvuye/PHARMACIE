import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/exceptions.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/products/data/catalogue_service.dart';
import 'package:pharmagest/features/sales/data/caisse_service.dart';
import 'package:pharmagest/features/sales/data/dettes_service.dart';
import 'package:pharmagest/features/sales/domain/panier.dart';

import '../database/outils_test_db.dart';

const _taux = 2800.0;

void main() {
  late AppDatabase db;
  late CaisseService caisse;
  late Produit para; // boîtes de 30, 3,00 $ la boîte, 0,15 $ l'unité
  late Utilisateur proprietaire, gerant, caissier, vendeur;

  setUpAll(() {});

  setUp(() async {
    db = ouvrirBaseDeTest();
    caisse = CaisseService(db);
    para = await creerParacetamol(db);
    proprietaire = await db.utilisateursDao.creer(
      nom: 'Pat',
      pin: '1111',
      role: RoleUtilisateur.proprietaire,
    );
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
    vendeur = await db.utilisateursDao.creer(
      nom: 'Victor',
      pin: '4444',
      role: RoleUtilisateur.vendeur,
    );
  });
  tearDown(() => db.close());

  Future<Vente> vendrePanier(
    List<LignePanier> lignes, {
    Encaissement encaissement = const Encaissement(
      mode: ModePaiement.especes,
      devise: Devise.usd,
    ),
    Utilisateur? par,
  }) => caisse.valider(
    lignes: lignes,
    encaissement: encaissement,
    taux: _taux,
    vendeur: par ?? vendeur,
  );

  LignePanier detail(Produit p, int n) =>
      LignePanier.pour(p, mode: UniteVente.detail, quantite: n);

  Future<int> compter(String table) async =>
      (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle())
          .read<int>('n');

  group('Le stock DIMINUE à chaque vente', () {
    test('stock 10, vente de 3 → stock affiché 7', () async {
      await creerLot(db, para.id, unites: 10, expiration: dansNJours(200));
      expect(await db.stockDao.stockProduit(para.id), 10);

      await vendrePanier([detail(para, 3)]);

      expect(await db.stockDao.stockProduit(para.id), 7);
      // Ce que l'écran Produits affiche :
      final ligne = (await CatalogueService(db).lister()).single;
      expect(ligne.stockUnites, 7);
    });

    test('vente à la boîte : 1 boîte = 30 unités sorties', () async {
      await creerLot(db, para.id, unites: 45, expiration: dansNJours(200));
      await vendrePanier([LignePanier.pour(para, mode: UniteVente.boite)]);
      expect(await db.stockDao.stockProduit(para.id), 15);
    });

    test('FEFO : le lot qui expire le plus tôt sort d\'abord', () async {
      final tardif = await creerLot(
        db,
        para.id,
        unites: 10,
        expiration: dansNJours(300),
        prixAchat: 9,
      );
      final proche = await creerLot(
        db,
        para.id,
        unites: 4,
        expiration: dansNJours(20),
        prixAchat: 6,
      );
      final vente = await vendrePanier([detail(para, 6)]);
      expect((await db.lotsDao.parId(proche.id))!.quantiteRestanteUnites, 0);
      expect((await db.lotsDao.parId(tardif.id))!.quantiteRestanteUnites, 8);

      // Le prix d'achat de chaque lot est copié sur la ligne de vente.
      final lignes = await db.ventesDao.lignesDeVente(vente.id);
      expect(
        {
          for (final l in lignes)
            l.lotId: (l.quantiteUnites, l.prixAchatUnitaire),
        },
        {proche.id: (4, 6), tardif.id: (2, 9)},
      );
    });

    test('stock insuffisant : vente refusée, rien n\'est enregistré', () async {
      await creerLot(db, para.id, unites: 10, expiration: dansNJours(200));
      await expectLater(
        vendrePanier([detail(para, 8), detail(para, 3)]), // 11 > 10
        throwsA(isA<StockInsuffisantException>()),
      );
      expect(await db.stockDao.stockProduit(para.id), 10);
      expect(await compter('ventes'), 0);
      expect(await compter('lignes_vente'), 0);
    });

    test('un lot périmé ne se vend pas', () async {
      await creerLot(db, para.id, unites: 10, expiration: dansNJours(-1));
      await expectLater(
        vendrePanier([detail(para, 1)]),
        throwsA(isA<StockInsuffisantException>()),
      );
    });
  });

  group('Deux monnaies', () {
    test('totaux du panier en USD et en CDF au taux du jour', () {
      final t = totauxPanier([
        LignePanier.pour(para, mode: UniteVente.boite, quantite: 2), // 6,00 $
        detail(para, 3), // 0,45 $
      ], _taux);
      expect(t.usd, 645);
      expect(
        t.cdf,
        2 * 840000 + 3 * 42000,
      ); // 8 400 FC la boîte, 420 FC l'unité
      expect(convertir(280000, Devise.cdf, Devise.usd, _taux), 100);
    });

    test(
      'payée en CDF : la vente est enregistrée en CDF au taux du jour',
      () async {
        await creerLot(db, para.id, unites: 30, expiration: dansNJours(200));
        final v = await vendrePanier(
          [detail(para, 3)],
          encaissement: const Encaissement(
            mode: ModePaiement.especes,
            devise: Devise.cdf,
          ),
        );
        expect(v.devise, Devise.cdf);
        expect(v.total, 3 * 42000);
        expect(v.tauxDuJour, _taux);
      },
    );
  });

  group('Encaissement', () {
    setUp(() => creerLot(db, para.id, unites: 30, expiration: dansNJours(200)));

    test('Mobile Money : référence obligatoire et enregistrée', () async {
      expect(
        () => vendrePanier(
          [detail(para, 1)],
          encaissement: const Encaissement(
            mode: ModePaiement.mpesa,
            devise: Devise.usd,
          ),
        ),
        throwsA(
          isA<VenteRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifCaisse.referenceObligatoire,
          ),
        ),
      );
      final v = await vendrePanier(
        [detail(para, 1)],
        encaissement: const Encaissement(
          mode: ModePaiement.airtelMoney,
          devise: Devise.usd,
          reference: ' AM-8812 ',
        ),
      );
      expect(v.referencePaiement, 'AM-8812');
      expect(v.modePaiement, ModePaiement.airtelMoney);
    });

    test('crédit : client obligatoire, une dette est créée', () async {
      expect(
        () => vendrePanier(
          [detail(para, 1)],
          encaissement: const Encaissement(
            mode: ModePaiement.credit,
            devise: Devise.usd,
          ),
        ),
        throwsA(isA<VenteRefuseeException>()),
      );
      final v = await vendrePanier(
        [detail(para, 4)],
        encaissement: const Encaissement(
          mode: ModePaiement.credit,
          devise: Devise.usd,
          client: NouveauClient(nom: 'Maman Ruth', telephone: '0990000000'),
        ),
      );
      final client = (await db.clientsDao.lister()).single;
      expect(client.nom, 'Maman Ruth');
      expect(v.clientId, client.id);
      final dette = (await db.dettesDao.dettesEnCours(clientId: client.id))
          .single;
      expect(dette.montant, 60);
      expect(dette.venteId, v.id);
      expect(await db.stockDao.stockProduit(para.id), 26);
    });

    test('prix modifié : refusé au vendeur, tracé pour le caissier', () async {
      final ligne = detail(para, 2).avecPrix(10);
      expect(
        () => vendrePanier([ligne], par: vendeur),
        throwsA(
          isA<VenteRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifCaisse.prixModificationInterdite,
          ),
        ),
      );
      final v = await vendrePanier([ligne], par: caissier);
      expect(v.total, 20);
      final audit = (await db.journalAuditDao.rechercher())
          .where((e) => e.action == ActionsAudit.prixModifieEnCaisse)
          .single;
      expect(jsonDecode(audit.ancienneValeur!)['prix'], 15);
      expect(jsonDecode(audit.nouvelleValeur!)['prix'], 10);
      expect(audit.utilisateurId, caissier.id);
    });

    test('produit sans prix : refusé', () async {
      final sansPrix = await db.produitsDao.ajouter(
        ProduitsCompanion.insert(designation: 'Sans prix'),
      );
      await creerLot(db, sansPrix.id, unites: 5, expiration: dansNJours(90));
      expect(
        () => vendrePanier([LignePanier.pour(sansPrix)]),
        throwsA(
          isA<VenteRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifCaisse.prixManquant,
          ),
        ),
      );
    });

    test('sur ordonnance : patient et prescripteur tracés', () async {
      await db.produitsDao.modifier(
        para.id,
        const ProduitsCompanion(surOrdonnance: Value(true)),
      );
      final p = (await db.produitsDao.parId(para.id))!;
      expect(contientOrdonnance([detail(p, 1)]), isTrue);
      final v = await vendrePanier(
        [detail(p, 1)],
        encaissement: const Encaissement(
          mode: ModePaiement.especes,
          devise: Devise.usd,
          nomPatient: 'Jean K.',
          nomPrescripteur: 'Dr Mbuyi',
        ),
      );
      expect(v.nomPatient, 'Jean K.');
      expect(v.nomPrescripteur, 'Dr Mbuyi');
      final creation = (await db.journalAuditDao.rechercher()).firstWhere(
        (e) => e.action == ActionsAudit.creation && e.nomTable == 'ventes',
      );
      expect(jsonDecode(creation.nouvelleValeur!)['nom_patient'], 'Jean K.');
    });
  });

  group('Annulation', () {
    late Lot lot;
    late Vente vente;
    setUp(() async {
      lot = await creerLot(
        db,
        para.id,
        unites: 10,
        expiration: dansNJours(200),
      );
      vente = await vendrePanier([detail(para, 3)]);
    });

    test('caissier et vendeur : refusé', () async {
      for (final u in [caissier, vendeur]) {
        await expectLater(
          caisse.annuler(venteId: vente.id, motif: 'erreur', acteur: u),
          throwsA(
            isA<VenteRefuseeException>().having(
              (e) => e.motif,
              'motif',
              MotifCaisse.annulationInterdite,
            ),
          ),
        );
      }
      expect(await db.stockDao.stockProduit(para.id), 7);
    });

    test('motif obligatoire', () {
      expect(
        () => caisse.annuler(venteId: vente.id, motif: ' ', acteur: gerant),
        throwsA(isA<VenteRefuseeException>()),
      );
    });

    test(
      'gérant : stock remis dans le lot d\'origine, audit avec motif',
      () async {
        await caisse.annuler(
          venteId: vente.id,
          motif: 'Client a changé d\'avis',
          acteur: gerant,
        );
        expect((await db.lotsDao.parId(lot.id))!.quantiteRestanteUnites, 10);
        final v = (await db.ventesDao.parId(vente.id))!;
        expect(v.statut, StatutVente.annulee);
        expect(v.motifAnnulation, 'Client a changé d\'avis');
        final audit = (await db.journalAuditDao.rechercher())
            .where((e) => e.action == ActionsAudit.annulation)
            .single;
        expect(audit.utilisateurId, gerant.id);
        expect(
          jsonDecode(audit.nouvelleValeur!)['motif'],
          'Client a changé d\'avis',
        );
        // Une vente annulée ne s'annule pas deux fois.
        expect(
          () => caisse.annuler(
            venteId: vente.id,
            motif: 'x',
            acteur: proprietaire,
          ),
          throwsA(isA<VenteRefuseeException>()),
        );
      },
    );
  });

  group('Licence (version gratuite)', () {
    Future<void> ventesDejaFaites(int n) async {
      await creerLot(db, para.id, unites: 1000, expiration: dansNJours(200));
      for (var i = 0; i < n; i++) {
        await vendrePanier([detail(para, 1)]);
      }
    }

    test('la 31e vente du mois est bloquée', () async {
      await db.parametresDao.enregistrer(nomPharmacie: 'Test');
      await ventesDejaFaites(30);
      await expectLater(
        vendrePanier([detail(para, 1)]),
        throwsA(
          isA<LicenceRequiseException>().having(
            (e) => e.ventesDuMois,
            'ventes',
            30,
          ),
        ),
      );
      expect(await db.stockDao.stockProduit(para.id), 970);
    });

    test('annuler une vente ne libère pas de place', () async {
      await ventesDejaFaites(30);
      final v = (await db.ventesDao.ventesDuJour(DateTime.now())).first;
      await caisse.annuler(venteId: v.id, motif: 'test', acteur: proprietaire);
      expect(
        () => vendrePanier([detail(para, 1)]),
        throwsA(isA<LicenceRequiseException>()),
      );
    });

    test('licence active : pas de limite', () async {
      await db.parametresDao.enregistrer(nomPharmacie: 'Test');
      await db.parametresDao.definirLicence(cle: 'ABC', active: true);
      await ventesDejaFaites(31);
      expect(await db.ventesDao.nombreVentesDuMois(), 31);
    });
  });

  group('Taux du jour', () {
    test('absent tant qu\'il n\'est pas saisi aujourd\'hui', () async {
      await db.tauxChangeDao.definirTaux(
        2750,
        date: DateTime.now().subtract(const Duration(days: 1)),
      );
      expect(await caisse.tauxDuJour(), isNull);
      expect(await caisse.dernierTaux(), 2750);
      await caisse.definirTauxDuJour(2800);
      expect(await caisse.tauxDuJour(), 2800);
      final audit = (await db.journalAuditDao.rechercher()).where(
        (e) => e.action == ActionsAudit.tauxDuJour,
      );
      expect(audit, hasLength(2));
    });
  });

  group('Dettes', () {
    late DettesService dettes;
    late Client client;

    setUp(() async {
      dettes = DettesService(db);
      await creerLot(db, para.id, unites: 100, expiration: dansNJours(200));
      client = await db.clientsDao.ajouter(nom: 'Mutuelle SNCC');
      Encaissement credit(Devise d) => Encaissement(
        mode: ModePaiement.credit,
        devise: d,
        client: ClientExistant(client),
      );
      await vendrePanier([
        detail(para, 10),
      ], encaissement: credit(Devise.usd)); // 1,50 $
      await vendrePanier([
        detail(para, 20),
      ], encaissement: credit(Devise.usd)); // 3,00 $
      await vendrePanier([
        detail(para, 2),
      ], encaissement: credit(Devise.cdf)); // 840 FC
    });

    test('liste des clients débiteurs', () async {
      final liste = await dettes.clientsDebiteurs();
      expect(liste, hasLength(1));
      expect(liste.single.client.nom, 'Mutuelle SNCC');
      expect(liste.single.resteParDevise, {Devise.usd: 450, Devise.cdf: 84000});
      expect(liste.single.nombreDettes, 3);
    });

    test('remboursement partiel : la plus ancienne dette d\'abord', () async {
      final reste = await dettes.rembourser(
        clientId: client.id,
        montant: 200,
        devise: Devise.usd,
        mode: ModePaiement.mpesa,
        reference: 'MP1',
      );
      expect(reste, 250);
      final h = (await dettes.historique(client.id))!;
      final usd = h.dettes.where((d) => d.dette.devise == Devise.usd).toList();
      // La plus récente est en tête de l'historique.
      expect(usd.last.dette.statut, StatutDette.payee); // 1,50 $ soldée
      expect(usd.first.dette.montantPaye, 50); // 0,50 $ sur 3,00 $
      expect(h.paiements, hasLength(2));
      expect(h.paiements.every((p) => p.encaissePar == null), isTrue);
      expect(h.resteParDevise[Devise.usd], 250);
      expect(h.resteParDevise[Devise.cdf], 84000);
    });

    test('rembourser plus que le dû : refusé', () async {
      expect(
        () => dettes.rembourser(
          clientId: client.id,
          montant: 451,
          devise: Devise.usd,
        ),
        throwsA(
          isA<RemboursementInvalideException>().having(
            (e) => e.resteDu,
            'reste',
            450,
          ),
        ),
      );
    });

    test('tout rembourser : le client sort de la liste', () async {
      db.utilisateurCourantId = caissier.id;
      await dettes.rembourser(
        clientId: client.id,
        montant: 450,
        devise: Devise.usd,
      );
      await dettes.rembourser(
        clientId: client.id,
        montant: 84000,
        devise: Devise.cdf,
      );
      expect(await dettes.clientsDebiteurs(), isEmpty);
      final h = (await dettes.historique(client.id))!;
      expect(h.paiements.first.encaissePar, 'Cathy');
    });
  });
}
