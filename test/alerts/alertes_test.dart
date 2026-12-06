import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/achats_dao.dart';
import 'package:pharmagest/core/database/exceptions.dart';
import 'package:pharmagest/features/alerts/data/alertes_service.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/alerts/domain/requisition.dart';
import 'package:pharmagest/features/products/data/catalogue_service.dart';

import '../database/outils_test_db.dart';

Future<Produit> _produit(
  AppDatabase db,
  String nom, {
  int unitesParBoite = 30,
  int seuil = 3,
  UniteVente vente = UniteVente.boite,
}) => db.produitsDao.ajouter(
  ProduitsCompanion.insert(
    designation: nom,
    unitesParBoite: Value(unitesParBoite),
    seuilAlerteStock: Value(seuil),
    uniteVente: Value(vente),
    prixVenteBoite: const Value(300),
    prixVenteUnite: const Value(15),
  ),
);

/// Lot déjà expiré (impossible via l'achat, qui refuse les lots périmés).
Future<Lot> _lotExpire(
  AppDatabase db,
  String produitId,
  int unites,
  int jours,
) => creerLot(db, produitId, unites: unites, expiration: dansNJours(-jours));

void main() {
  group('Règles de péremption', () {
    test('limite : aujourd\'hui + 3 mois, fin de mois respectée', () {
      expect(limitePeremption(DateTime(2026, 12, 4)), DateTime(2027, 3, 4));
      expect(limitePeremption(DateTime(2026, 11, 30)), DateTime(2027, 2, 28));
      expect(limitePeremption(DateTime(2027, 11, 30)), DateTime(2028, 2, 29));
    });

    test('états : périmé / bientôt (≤ 3 mois) / normal', () {
      final m = DateTime(2026, 12, 4, 15, 30);
      expect(
        etatPeremption(DateTime(2026, 12, 3), maintenant: m),
        EtatPeremption.perime,
      );
      // Utilisable jusqu'à la fin du jour d'expiration.
      expect(
        etatPeremption(DateTime(2026, 12, 4), maintenant: m),
        EtatPeremption.bientot,
      );
      expect(
        etatPeremption(DateTime(2027, 3, 4), maintenant: m),
        EtatPeremption.bientot,
      );
      expect(
        etatPeremption(DateTime(2027, 3, 5), maintenant: m),
        EtatPeremption.normal,
      );
      expect(joursAvantExpiration(DateTime(2026, 12, 24), maintenant: m), 20);
      expect(joursAvantExpiration(DateTime(2026, 11, 29), maintenant: m), -5);
    });
  });

  group('Alertes calculées en local', () {
    late AppDatabase db;
    late AlertesService service;
    setUp(() {
      db = ouvrirBaseDeTest();
      service = AlertesService(db);
    });
    tearDown(() => db.close());

    test('péremption : lots ≤ 3 mois et expirés, triés par urgence', () async {
      final a = await _produit(db, 'Amoxicilline');
      final b = await _produit(db, 'Ibuprofène');
      final perime = await _lotExpire(db, a.id, 4, 5);
      final bientot = await creerLot(
        db,
        b.id,
        unites: 30,
        expiration: dansNJours(20),
      );
      final plusTard = await creerLot(
        db,
        a.id,
        unites: 30,
        expiration: dansNJours(80),
      );
      await creerLot(
        db,
        a.id,
        unites: 30,
        expiration: dansNJours(200),
      ); // > 3 mois

      // Exclus : lot vide (retiré), produit supprimé.
      final retire = await creerLot(
        db,
        b.id,
        unites: 5,
        expiration: dansNJours(10),
      );
      await db.lotsDao.retirerLot(retire.id, motif: 'rappel');
      final supprime = await _produit(db, 'Ancien sirop');
      await creerLot(db, supprime.id, unites: 5, expiration: dansNJours(10));
      await db.produitsDao.supprimer(supprime.id);

      final alertes = await service.calculer();
      expect(alertes.peremption.map((x) => x.lot.id), [
        perime.id,
        bientot.id,
        plusTard.id,
      ]);
      expect(alertes.peremption.first.etat, EtatPeremption.perime);
      expect(alertes.peremption.first.jours, -5);
      expect(alertes.peremption[1].etat, EtatPeremption.bientot);
      expect(alertes.peremption[1].jours, 20);
      expect(alertes.nombrePerimes, 1);
    });

    test(
      'stock bas : stock ≤ seuil (3 par défaut), ruptures d\'abord',
      () async {
        final ok = await _produit(db, 'Bien fourni'); // seuil 3 boîtes = 90
        await creerLot(db, ok.id, unites: 91, expiration: dansNJours(200));
        final limite = await _produit(db, 'Juste au seuil');
        await creerLot(db, limite.id, unites: 90, expiration: dansNJours(200));
        final bas = await _produit(db, 'Presque vide');
        await creerLot(db, bas.id, unites: 10, expiration: dansNJours(200));
        final rupture = await _produit(db, 'Rupture');
        // Stock seulement périmé = rupture (il ne compte pas).
        await _lotExpire(db, rupture.id, 50, 2);

        final alertes = await service.calculer();
        expect(alertes.stockBas.map((a) => a.produit.designation), [
          'Rupture',
          'Presque vide',
          'Juste au seuil',
        ]);
        expect(alertes.stockBas.first.rupture, isTrue);
        expect(alertes.total, alertes.peremption.length + 3);
      },
    );

    test('seuil modifiable par produit (dans son unité de vente)', () async {
      final p = await _produit(
        db,
        'Sirop',
        unitesParBoite: 1,
        vente: UniteVente.detail,
      );
      await creerLot(db, p.id, unites: 4, expiration: dansNJours(200));
      expect((await service.calculer()).stockBas, isEmpty); // 4 > 3

      await CatalogueService(db)
          .enregistrer(FicheProduit.depuis(p).copieSeuil(5), id: p.id);
      expect((await service.calculer()).stockBas.single.produit.id, p.id);
    });

    test(
      'liste du catalogue : drapeaux péremption, périmés, stock bas',
      () async {
        final a = await _produit(db, 'A');
        await creerLot(db, a.id, unites: 10, expiration: dansNJours(20));
        final b = await _produit(db, 'B');
        await creerLot(db, b.id, unites: 200, expiration: dansNJours(200));
        await _lotExpire(db, b.id, 6, 3);
        final c = await _produit(db, 'C');
        await creerLot(db, c.id, unites: 200, expiration: dansNJours(200));

        final lignes = {
          for (final l in await CatalogueService(db).lister())
            l.produit.designation: l,
        };
        expect(lignes['A']!.expireBientot, isTrue);
        expect(lignes['A']!.stockBas, isTrue);
        expect(lignes['A']!.aDesPerimes, isFalse);
        expect(lignes['B']!.aDesPerimes, isTrue);
        expect(lignes['B']!.unitesPerimees, 6);
        expect(lignes['B']!.stockUnites, 200); // le périmé ne compte pas
        expect(lignes['B']!.expireBientot, isFalse);
        expect(
          lignes['C']!.expireBientot ||
              lignes['C']!.aDesPerimes ||
              lignes['C']!.stockBas,
          isFalse,
        );
      },
    );
  });

  group('Lots expirés bloqués à la vente', () {
    late AppDatabase db;
    late Produit p;
    setUp(() async {
      db = ouvrirBaseDeTest();
      p = await creerParacetamol(db);
    });
    tearDown(() => db.close());

    test('seulement du stock périmé : vente refusée', () async {
      await _lotExpire(db, p.id, 10, 1);
      expect(await db.stockDao.stockProduit(p.id), 0);
      await expectLater(
        vendre(db, p.id, quantite: 1),
        throwsA(isA<StockInsuffisantException>()),
      );
    });

    test('périmé + valide : seul le lot valide est vendu', () async {
      final perime = await _lotExpire(db, p.id, 5, 1);
      final valide = await creerLot(
        db,
        p.id,
        unites: 2,
        expiration: dansNJours(100),
      );
      await vendre(db, p.id, quantite: 2);
      expect((await db.lotsDao.parId(valide.id))!.quantiteRestanteUnites, 0);
      expect((await db.lotsDao.parId(perime.id))!.quantiteRestanteUnites, 5);
      await expectLater(
        vendre(db, p.id, quantite: 1),
        throwsA(isA<StockInsuffisantException>()),
      );
    });
  });

  group('Liste de réquisition', () {
    test('quantité suggérée : remonter à 2 × le seuil, au moins 1', () async {
      final db = ouvrirBaseDeTest();
      addTearDown(db.close);
      final boite = await _produit(db, 'Boîte'); // seuil 3 boîtes de 30
      expect(quantiteSuggeree(boite, 30), 5); // 1 boîte → 6 - 1
      expect(quantiteSuggeree(boite, 0), 6);
      expect(quantiteSuggeree(boite, 89), 4); // 2 boîtes entières
      final detail = await _produit(
        db,
        'Détail',
        unitesParBoite: 1,
        seuil: 0,
        vente: UniteVente.detail,
      );
      expect(quantiteSuggeree(detail, 0), 1);
    });

    test('produits en stock bas avec leur dernier fournisseur', () async {
      final db = ouvrirBaseDeTest();
      addTearDown(db.close);
      final p = await _produit(db, 'Amoxicilline');
      final ancien = await db.fournisseursDao.ajouter(nom: 'Ancien');
      final recent = await db.fournisseursDao.ajouter(nom: 'Pharmakina');
      LigneAchatSaisie ligne() => LigneAchatSaisie(
        produitId: p.id,
        quantiteUnites: 5,
        prixAchatUnitaire: 5,
        dateExpiration: dansNJours(300),
      );
      await db.achatsDao.enregistrerAchat(
        devise: Devise.usd,
        lignes: [ligne()],
        fournisseurId: ancien.id,
        date: DateTime.now().subtract(const Duration(days: 30)),
      );
      await db.achatsDao.enregistrerAchat(
        devise: Devise.usd,
        lignes: [ligne()],
        fournisseurId: recent.id,
      );
      final sansAchat = await _produit(db, 'Zinc');

      final lignes = await AlertesService(db).requisition();
      final parNom = {for (final l in lignes) l.produit.designation: l};
      expect(parNom['Amoxicilline']!.fournisseur, 'Pharmakina');
      expect(parNom['Amoxicilline']!.stockUnites, 10);
      expect(parNom['Amoxicilline']!.quantite, 6);
      expect(parNom['Zinc']!.fournisseur, isNull);
      expect(parNom['Zinc']!.produit.id, sansAchat.id);
    });

    test(
      'texte WhatsApp : groupé par fournisseur, lignes décochées exclues',
      () async {
        final db = ouvrirBaseDeTest();
        addTearDown(db.close);
        final a = await _produit(db, 'Paracétamol');
        final b = await _produit(db, 'Amoxicilline');
        final c = await _produit(db, 'Zinc');
        final d = await _produit(db, 'Exclu');
        final texte = texteRequisition(
          pharmacie: 'Pharmacie Test',
          date: DateTime(2026, 12, 4),
          lignes: [
            LigneRequisition(
              produit: a,
              stockUnites: 0,
              quantite: 6,
              fournisseur: 'Zenufa',
            ),
            LigneRequisition(
              produit: b,
              stockUnites: 30,
              quantite: 5,
              fournisseur: 'Pharmakina',
            ),
            LigneRequisition(produit: c, stockUnites: 0, quantite: 2),
            LigneRequisition(
              produit: d,
              stockUnites: 0,
              quantite: 1,
              incluse: false,
            ),
          ],
          libelles: LibellesRequisition(
            titre: 'Réquisition',
            date: (s) => 'Date : $s',
            fournisseur: (n) => 'Fournisseur : $n',
            sansFournisseur: 'Fournisseur non renseigné',
            quantite: (l) => '${l.quantite} boîtes',
            stock: (l) => 'stock : ${l.stockUnites}',
            total: (n) => '$n produits',
          ),
        );
        expect(
          texte,
          '*Réquisition — Pharmacie Test*\n'
          'Date : 04/12/2026\n'
          '\n'
          '*Fournisseur : Pharmakina*\n'
          '1. Amoxicilline : *5 boîtes* (stock : 30)\n'
          '\n'
          '*Fournisseur : Zenufa*\n'
          '2. Paracétamol : *6 boîtes* (stock : 0)\n'
          '\n'
          '_Fournisseur non renseigné_\n'
          '3. Zinc : *2 boîtes* (stock : 0)\n'
          '\n'
          '3 produits',
        );
        expect(texte, isNot(contains('Exclu')));
      },
    );
  });
}

extension on FicheProduit {
  FicheProduit copieSeuil(int seuil) => FicheProduit(
    designation: designation,
    categorieId: categorieId,
    forme: forme,
    dosage: dosage,
    reference: reference,
    codeBarre: codeBarre,
    surOrdonnance: surOrdonnance,
    nomUnite: nomUnite,
    plaquettesParBoite: plaquettesParBoite,
    unitesParPlaquetteOuBoite: unitesParPlaquetteOuBoite,
    uniteVente: uniteVente,
    devise: devise,
    prixVenteBoite: prixVenteBoite,
    prixVentePlaquette: prixVentePlaquette,
    prixVenteUnite: prixVenteUnite,
    seuilAlerteStock: seuil,
  );
}
