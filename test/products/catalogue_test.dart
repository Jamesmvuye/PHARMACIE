import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/ventes_dao.dart';
import 'package:pharmagest/features/products/data/catalogue_service.dart';

import '../database/outils_test_db.dart';

void main() {
  late AppDatabase db;
  late CatalogueService service;

  setUp(() {
    db = ouvrirBaseDeTest();
    service = CatalogueService(db);
  });
  tearDown(() => db.close());

  const paracetamol = FicheProduit(
    designation: 'Paracétamol',
    forme: 'Comprimé',
    dosage: '500 mg',
    nomUnite: 'comprimé',
    plaquettesParBoite: 3,
    unitesParPlaquetteOuBoite: 10,
    prixVenteBoite: 300,
    prixVentePlaquette: 110,
    prixVenteUnite: 12,
  );

  group('Enregistrement', () {
    test('seule la désignation est obligatoire', () async {
      final p = await service.enregistrer(
        const FicheProduit(designation: '  Sirop toux  '),
      );
      expect(p.designation, 'Sirop toux');
      expect(p.reference, isNull);
      expect(p.codeBarre, isNull);
      expect(
        () => service.enregistrer(const FicheProduit(designation: '   ')),
        throwsA(isA<ProduitInvalideException>()),
      );
    });

    test('conditionnement 3 plaquettes × 10 = 30 unités par boîte', () async {
      final p = await service.enregistrer(paracetamol);
      expect(p.unitesParBoite, 30);
      expect(p.unitesParPlaquette, 10);
      final relu = FicheProduit.depuis(p);
      expect(relu.plaquettesParBoite, 3);
      expect(relu.unitesParPlaquetteOuBoite, 10);
    });

    test('un code-barres ne peut servir qu\'à un produit', () async {
      await service.enregistrer(
        const FicheProduit(designation: 'A', codeBarre: '123'),
      );
      expect(
        () => service.enregistrer(
          const FicheProduit(designation: 'B', codeBarre: '123'),
        ),
        throwsA(
          isA<ProduitInvalideException>().having(
            (e) => e.motif,
            'motif',
            MotifProduit.codeBarreDejaUtilise,
          ),
        ),
      );
    });

    test('modifier le prix plaquette passe par le journal d\'audit', () async {
      final p = await service.enregistrer(paracetamol);
      await service.enregistrer(
        const FicheProduit(
          designation: 'Paracétamol',
          nomUnite: 'comprimé',
          plaquettesParBoite: 3,
          unitesParPlaquetteOuBoite: 10,
          prixVenteBoite: 300,
          prixVentePlaquette: 120,
          prixVenteUnite: 12,
        ),
        id: p.id,
      );
      final audit = (await db.journalAuditDao.rechercher())
          .where((e) => e.action == ActionsAudit.modificationPrix)
          .single;
      expect(jsonDecode(audit.ancienneValeur!)['prix_vente_plaquette'], 110);
      expect(jsonDecode(audit.nouvelleValeur!)['prix_vente_plaquette'], 120);
    });
  });

  group('Liste des produits', () {
    test('stock, prochaine expiration, catégorie', () async {
      final cat = await service.ajouterCategorie('Antalgiques');
      final p = await service.enregistrer(
        FicheProduit(
          designation: 'Paracétamol',
          categorieId: cat.id,
          plaquettesParBoite: 3,
          unitesParPlaquetteOuBoite: 10,
        ),
      );
      await creerLot(db, p.id, unites: 30, expiration: dansNJours(200));
      await creerLot(db, p.id, unites: 37, expiration: dansNJours(40));
      await creerLot(
        db,
        p.id,
        unites: 99,
        expiration: dansNJours(-2),
      ); // expiré

      final ligne = (await service.lister()).single;
      expect(ligne.categorie, 'Antalgiques');
      expect(ligne.stockUnites, 67);
      expect(ligne.prochaineExpiration, dansNJours(40));
    });

    test(
      'recherche rapide par désignation, sans accents ni majuscules',
      () async {
        await service.enregistrer(
          const FicheProduit(designation: 'Paracétamol'),
        );
        await service.enregistrer(
          const FicheProduit(designation: 'Amoxicilline', reference: 'PARA-01'),
        );
        final r = await service.lister(recherche: 'PARACETAMOL');
        expect(r.map((l) => l.produit.designation), ['Paracétamol']);
        // La référence n'est PAS un critère de recherche.
        expect(
          (await service.lister(recherche: 'PARA-01'))
              .map((l) => l.produit.designation),
          isEmpty,
        );
      },
    );

    test('filtre par catégorie et tri alphabétique', () async {
      final cat = await service.ajouterCategorie('Antibiotiques');
      await service.enregistrer(
        FicheProduit(designation: 'Zinnat', categorieId: cat.id),
      );
      await service.enregistrer(
        FicheProduit(designation: 'amoxicilline', categorieId: cat.id),
      );
      await service.enregistrer(const FicheProduit(designation: 'Doliprane'));
      final r = await service.lister(categorieId: cat.id);
      expect(r.map((l) => l.produit.designation), ['amoxicilline', 'Zinnat']);
    });
  });

  group('Catégories', () {
    test('pas de doublon de nom, renommage, suppression', () async {
      final c = await service.ajouterCategorie('Antalgiques');
      expect(
        () => service.ajouterCategorie('antalgiques'),
        throwsA(isA<ProduitInvalideException>()),
      );
      await service.renommerCategorie(c.id, 'Antidouleurs');
      expect((await db.categoriesDao.lister()).single.nom, 'Antidouleurs');

      final p = await service.enregistrer(
        FicheProduit(designation: 'Paracétamol', categorieId: c.id),
      );
      expect(await service.nombreProduitsParCategorie(), {c.id: 1});
      await service.supprimerCategorie(c.id);
      final ligne = (await service.lister()).single;
      expect(ligne.produit.id, p.id);
      expect(ligne.categorie, isNull); // produit conservé, sans catégorie
    });
  });

  group('Vente à la plaquette', () {
    test('une plaquette sort 10 unités du stock', () async {
      final p = await service.enregistrer(paracetamol);
      await creerLot(db, p.id, unites: 30, expiration: dansNJours(90));
      await db.ventesDao.enregistrerVente(
        lignes: [
          LigneVenteSaisie(
            produitId: p.id,
            quantite: 1,
            mode: UniteVente.plaquette,
            prixUnitaire: 110,
          ),
        ],
        devise: Devise.usd,
        tauxDuJour: 2800,
        modePaiement: ModePaiement.especes,
      );
      expect(await db.stockDao.stockProduit(p.id), 20);
    });

    test('refusée pour un produit sans plaquettes', () async {
      final p = await service.enregistrer(
        const FicheProduit(designation: 'Sirop', unitesParPlaquetteOuBoite: 1),
      );
      await creerLot(db, p.id, unites: 5, expiration: dansNJours(90));
      expect(
        () => vendre(db, p.id, quantite: 1, mode: UniteVente.plaquette),
        throwsArgumentError,
      );
    });
  });
}
