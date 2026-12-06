import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/achats_dao.dart';
import 'package:pharmagest/core/database/daos/ventes_dao.dart';
import 'package:pharmagest/features/purchases/data/achats_service.dart';
import 'package:pharmagest/features/purchases/data/historique_service.dart';
import 'package:pharmagest/features/purchases/domain/brouillon_achat.dart';

import '../database/outils_test_db.dart';

void main() {
  late AppDatabase db;
  late AchatsService service;
  late Produit para; // boîtes de 30

  setUp(() async {
    db = ouvrirBaseDeTest();
    service = AchatsService(db);
    para = await creerParacetamol(db);
  });
  tearDown(() => db.close());

  LigneBrouillon ligne(
    Produit p, {
    int quantite = 10,
    bool enBoites = false,
    int prix = 10,
    Devise devise = Devise.usd,
    int jours = 365,
    String? numeroLot,
  }) => LigneBrouillon(
    produit: p,
    quantite: quantite,
    enBoites: enBoites,
    prixSaisi: prix,
    devise: devise,
    dateExpiration: dansNJours(jours),
    numeroLot: numeroLot,
  );

  Future<int> compter(String table) async =>
      (await db.customSelect('SELECT COUNT(*) AS n FROM $table').getSingle())
          .read<int>('n');

  group('Un achat augmente le stock disponible', () {
    test('achat de 10 unités : le stock passe de 0 à 10', () async {
      expect(await db.stockDao.stockProduit(para.id), 0);
      await service.valider(lignes: [ligne(para, quantite: 10)]);
      expect(await db.stockDao.stockProduit(para.id), 10);
    });

    test('achat de 10 unités directement par le DAO : stock = 10', () async {
      final ibu = await db.produitsDao.ajouter(
        ProduitsCompanion.insert(designation: 'Ibuprofène'),
      );
      await db.achatsDao.enregistrerAchat(
        devise: Devise.usd,
        lignes: [
          LigneAchatSaisie(
            produitId: ibu.id,
            quantiteUnites: 10,
            prixAchatUnitaire: 8,
            dateExpiration: dansNJours(200),
          ),
        ],
      );
      expect(await db.stockDao.stockProduit(ibu.id), 10);
    });

    test(
      'achat en boîtes : 2 boîtes de 30 = 60 unités, montant exact',
      () async {
        final achat = await service.valider(
          lignes: [ligne(para, quantite: 2, enBoites: true, prix: 350)],
        );
        expect(await db.stockDao.stockProduit(para.id), 60);
        expect(achat.totalUsd, 700); // 2 × 3,50 $
        final l = (await db.achatsDao.lignesDeAchat(achat.id)).single;
        expect(l.quantite, 60);
        expect(l.totalLigne, 700);
        expect(l.prixAchat, 12); // 700 / 60 arrondi
        final lot = (await db.lotsDao.lotsDuProduit(para.id)).single;
        expect(lot.quantiteInitialeUnites, 60);
      },
    );

    test('lignes en USD et en CDF : un total par devise', () async {
      final achat = await service.valider(
        lignes: [
          ligne(para, quantite: 10, prix: 10),
          ligne(para, quantite: 5, prix: 30000, devise: Devise.cdf),
        ],
      );
      expect(achat.totalUsd, 100);
      expect(achat.totalCdf, 150000);
      final lots = await db.lotsDao.lotsDuProduit(para.id);
      expect(lots.map((l) => l.devise).toSet(), {Devise.usd, Devise.cdf});
    });

    test('code et référence ne sont pas obligatoires ; utilisateur et '
        'fournisseur enregistrés', () async {
      final vendeur = await db.utilisateursDao.creer(
        nom: 'Marie',
        pin: '1234',
        role: RoleUtilisateur.gerant,
      );
      db.utilisateurCourantId = vendeur.id;
      final achat = await service.valider(
        lignes: [ligne(para, numeroLot: 'L-778')],
        fournisseur: const NouveauFournisseur(nom: 'Pharmakina'),
        commentaire: 'Facture 1203',
      );
      expect(para.reference, isNull);
      expect(para.codeBarre, isNull);
      expect(achat.utilisateurId, vendeur.id);
      expect(achat.commentaire, 'Facture 1203');
      final f = (await db.fournisseursDao.lister()).single;
      expect(f.nom, 'Pharmakina');
      expect(achat.fournisseurId, f.id);
      expect(
        (await db.lotsDao.lotsDuProduit(para.id)).single.numeroLot,
        'L-778',
      );
    });

    test('produit absent du catalogue : créé une seule fois', () async {
      await service.valider(
        lignes: [
          LigneBrouillon.nouveauProduit(
            designation: 'Sirop Toux',
            quantite: 4,
            enBoites: false,
            prixSaisi: 200,
            devise: Devise.usd,
            dateExpiration: dansNJours(300),
          ),
          LigneBrouillon.nouveauProduit(
            designation: 'sirop toux',
            quantite: 6,
            enBoites: false,
            prixSaisi: 200,
            devise: Devise.usd,
            dateExpiration: dansNJours(400),
          ),
        ],
      );
      final sirop = (await db.produitsDao.rechercher('sirop')).single;
      expect(sirop.designation, 'Sirop Toux');
      expect(await db.stockDao.stockProduit(sirop.id), 10);
    });
  });

  group('Tout ou rien', () {
    test(
      'une ligne en échec : ni achat, ni lot, ni fournisseur, ni produit',
      () async {
        final fantome = para.copyWith(id: 'produit-inexistant');
        await expectLater(
          service.valider(
            lignes: [
              ligne(para, quantite: 10),
              LigneBrouillon.nouveauProduit(
                designation: 'Nouveau produit',
                quantite: 1,
                enBoites: false,
                prixSaisi: 1,
                devise: Devise.usd,
                dateExpiration: dansNJours(100),
              ),
              ligne(fantome, quantite: 5), // clé étrangère invalide
            ],
            fournisseur: const NouveauFournisseur(nom: 'Fournisseur X'),
          ),
          throwsA(anything),
        );
        expect(await db.stockDao.stockProduit(para.id), 0);
        expect(await compter('achats'), 0);
        expect(await compter('lignes_achat'), 0);
        expect(await compter('lots'), 0);
        expect(await compter('fournisseurs'), 0);
        expect(await db.produitsDao.rechercher('nouveau'), isEmpty);
      },
    );

    test('contrôles avant écriture', () {
      expect(
        () => service.valider(lignes: []),
        throwsA(
          isA<AchatInvalideException>().having(
            (e) => e.motif,
            'motif',
            MotifAchat.aucuneLigne,
          ),
        ),
      );
      expect(
        () => service.valider(lignes: [ligne(para), ligne(para, jours: -1)]),
        throwsA(
          isA<AchatInvalideException>()
              .having((e) => e.motif, 'motif', MotifAchat.dateExpirationPassee)
              .having((e) => e.ligne, 'ligne', 2),
        ),
      );
      expect(
        () => service.valider(lignes: [ligne(para, quantite: 0)]),
        throwsA(isA<AchatInvalideException>()),
      );
      expect(
        () => service.valider(
          lignes: [ligne(para)],
          fournisseur: const NouveauFournisseur(nom: '  '),
        ),
        throwsA(isA<AchatInvalideException>()),
      );
    });

    test('un lot qui expire aujourd\'hui est accepté', () async {
      await service.valider(lignes: [ligne(para, jours: 0)]);
      expect(await db.stockDao.stockProduit(para.id), 10);
    });
  });

  group('Retrait d\'un lot', () {
    test('le stock du lot passe à 0, motif dans l\'audit', () async {
      await service.valider(lignes: [ligne(para, quantite: 30, jours: 200)]);
      await service.valider(lignes: [ligne(para, quantite: 12, jours: 400)]);
      final lot = (await db.lotsDao.lotsDuProduit(para.id)).first;
      expect(await db.stockDao.stockProduit(para.id), 42);

      final retire = await db.lotsDao.retirerLot(
        lot.id,
        motif: 'Rappel du fabricant',
      );
      expect(retire.quantiteRestanteUnites, 0);
      expect(retire.motifRetrait, 'Rappel du fabricant');
      expect(retire.retireLe, isNotNull);
      expect(await db.stockDao.stockProduit(para.id), 12);

      final audit = (await db.journalAuditDao.rechercher())
          .where((e) => e.action == ActionsAudit.retraitLot)
          .single;
      expect(audit.enregistrementId, lot.id);
      expect(jsonDecode(audit.ancienneValeur!)['quantite_restante_unites'], 30);
      final apres = jsonDecode(audit.nouvelleValeur!);
      expect(apres['quantite_restante_unites'], 0);
      expect(apres['motif'], 'Rappel du fabricant');
    });

    test('motif obligatoire, pas de double retrait', () async {
      final lot = await creerLot(
        db,
        para.id,
        unites: 5,
        expiration: dansNJours(90),
      );
      expect(
        () => db.lotsDao.retirerLot(lot.id, motif: '  '),
        throwsArgumentError,
      );
      await db.lotsDao.retirerLot(lot.id, motif: 'Contrefaçon');
      expect(
        () => db.lotsDao.retirerLot(lot.id, motif: 'encore'),
        throwsStateError,
      );
    });

    test('annuler une vente d\'un lot retiré ne remet pas le stock', () async {
      final lot = await creerLot(
        db,
        para.id,
        unites: 10,
        expiration: dansNJours(90),
      );
      final vente = await vendre(db, para.id, quantite: 4);
      await db.lotsDao.retirerLot(lot.id, motif: 'Contrefaçon');
      await db.ventesDao.annulerVente(vente.id, motif: 'erreur de saisie');
      expect(await db.stockDao.stockProduit(para.id), 0);
      expect((await db.lotsDao.parId(lot.id))!.quantiteRestanteUnites, 0);
    });
  });

  group('Historique', () {
    test('achats et ventes, filtre Achat / Vente / Tous', () async {
      final caissier = await db.utilisateursDao.creer(
        nom: 'Paul',
        pin: '1234',
        role: RoleUtilisateur.caissier,
      );
      final cat = await db.categoriesDao.ajouter('Antalgiques');
      await db.produitsDao.modifier(
        para.id,
        ProduitsCompanion(categorieId: Value(cat.id)),
      );
      db.utilisateurCourantId = caissier.id;
      await service.valider(
        lignes: [
          ligne(para, quantite: 2, enBoites: true, prix: 350, jours: 300),
        ],
        fournisseur: const NouveauFournisseur(nom: 'Pharmakina'),
        commentaire: 'Facture 12',
      );
      await db.ventesDao.enregistrerVente(
        lignes: [
          LigneVenteSaisie(
            produitId: para.id,
            quantite: 3,
            mode: UniteVente.detail,
            prixUnitaire: 15,
          ),
        ],
        devise: Devise.usd,
        tauxDuJour: 2800,
        modePaiement: ModePaiement.especes,
        utilisateurId: caissier.id,
      );

      final historique = HistoriqueService(db);
      final tous = await historique.lister();
      expect(tous, hasLength(2));
      expect(tous.map((m) => m.type).toSet(), {
        TypeMouvement.achat,
        TypeMouvement.vente,
      });

      final achat = (await historique.lister(filtre: FiltreMouvements.achats))
          .single;
      expect(achat.categorie, 'Antalgiques');
      expect(achat.utilisateur, 'Paul');
      expect(achat.fournisseur, 'Pharmakina');
      expect(achat.produit.designation, 'Paracétamol 500 mg');
      expect(achat.montant, 700);
      expect(achat.quantiteUnites, 60);
      expect(achat.commentaire, 'Facture 12');
      expect(achat.dateExpiration, dansNJours(300));

      final vente = (await historique.lister(filtre: FiltreMouvements.ventes))
          .single;
      expect(vente.quantiteUnites, 3);
      expect(vente.montant, 45);
      expect(vente.utilisateur, 'Paul');
      expect(vente.fournisseur, 'Pharmakina'); // fournisseur du lot vendu
      expect(vente.numeroVente, isNotNull);
    });

    test('détail d\'un lot', () async {
      await service.valider(
        lignes: [ligne(para, quantite: 30, numeroLot: 'A1')],
        fournisseur: const NouveauFournisseur(nom: 'Zenufa'),
      );
      final lot = (await db.lotsDao.lotsDuProduit(para.id)).single;
      await vendre(db, para.id, quantite: 4);
      final d = (await HistoriqueService(db).detailLot(lot.id))!;
      expect(d.produit.id, para.id);
      expect(d.fournisseur, 'Zenufa');
      expect(d.dateAchat, isNotNull);
      expect(d.unitesVendues, 4);
      expect(d.lot.quantiteRestanteUnites, 26);
      expect(d.retire, isFalse);
      expect(await HistoriqueService(db).detailLot('inconnu'), isNull);
    });
  });

  test('lecture de la date d\'expiration saisie', () {
    expect(lireDateExpiration('31/05/2027'), DateTime(2027, 5, 31));
    expect(lireDateExpiration('1-6-27'), DateTime(2027, 6, 1));
    expect(lireDateExpiration('05/2027'), DateTime(2027, 5, 31)); // fin de mois
    expect(lireDateExpiration('2/28'), DateTime(2028, 2, 29)); // bissextile
    expect(lireDateExpiration('31/02/2027'), isNull);
    expect(lireDateExpiration('13/2027'), isNull);
    expect(lireDateExpiration('demain'), isNull);
    expect(lireDateExpiration(''), isNull);
  });
}
