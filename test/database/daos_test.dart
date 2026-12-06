import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/sync/tables_sync.dart';
import 'package:pharmagest/core/utils/pin_hasher.dart';

import 'outils_test_db.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = ouvrirBaseDeTest());
  tearDown(() => db.close());

  group('Colonnes de synchronisation', () {
    test('toutes les tables synchronisées ont id, created_at, updated_at, '
        'deleted, synced', () {
      const attendues = {'id', 'created_at', 'updated_at', 'deleted', 'synced'};
      // Réglages propres à l'appareil (imprimante…) : jamais synchronisés.
      const locales = {'reglages_appareil'};
      for (final table in db.allTables) {
        if (locales.contains(table.actualTableName)) continue;
        final noms = table.$columns.map((c) => c.name).toSet();
        expect(
          noms.containsAll(attendues),
          isTrue,
          reason: table.actualTableName,
        );
      }
      expect(db.allTables, hasLength(19)); // 18 synchronisées + 1 locale
      // Toute table synchronisable figure dans la liste du moteur.
      expect(tablesSynchronisees(db).map((t) => t.actualTableName).toSet(), {
        for (final t in db.allTables)
          if (!locales.contains(t.actualTableName)) t.actualTableName,
      });
      expect(
        db.allTables.map((t) => t.actualTableName),
        contains('reglages_appareil'),
      );
    });

    test('valeurs par défaut : UUID, non supprimé, non synchronisé', () async {
      final c = await db.categoriesDao.ajouter('Antalgiques');
      expect(c.id, matches(RegExp(r'^[0-9a-f-]{36}$')));
      expect(c.deleted, isFalse);
      expect(c.synced, isFalse);
    });

    test('une modification remet synced à false', () async {
      final c = await db.categoriesDao.ajouter('Antalgiques');
      await (db.update(db.categories)..where((t) => t.id.equals(c.id))).write(
        const CategoriesCompanion(synced: Value(true)),
      );
      await db.categoriesDao.renommer(c.id, 'Antidouleurs');
      final relu = await (db.select(
        db.categories,
      )..where((t) => t.id.equals(c.id))).getSingle();
      expect(relu.nom, 'Antidouleurs');
      expect(relu.synced, isFalse);
    });

    test(
      'suppression logique : la ligne reste mais disparaît des listes',
      () async {
        final c = await db.categoriesDao.ajouter('Antalgiques');
        await db.categoriesDao.supprimer(c.id);
        expect(await db.categoriesDao.lister(), isEmpty);
        final brut = await db.select(db.categories).getSingle();
        expect(brut.deleted, isTrue);
        expect(brut.synced, isFalse);
      },
    );
  });

  group('Produits', () {
    test('valeurs par défaut et champs facultatifs', () async {
      final p = await db.produitsDao.ajouter(
        ProduitsCompanion.insert(designation: 'Ibuprofène 400 mg'),
      );
      expect(p.seuilAlerteStock, 3);
      expect(p.uniteVente, UniteVente.boite);
      expect(p.unitesParBoite, 1);
      expect(p.surOrdonnance, isFalse);
      expect(p.reference, isNull);
      expect(p.codeBarre, isNull);
    });

    test('la désignation est obligatoire', () async {
      expect(
        () => db.produitsDao.ajouter(ProduitsCompanion.insert(designation: '')),
        throwsA(anything),
      );
    });

    test('recherche par désignation et code-barre', () async {
      await db.produitsDao.ajouter(
        ProduitsCompanion.insert(
          designation: 'Amoxicilline 500 mg',
          codeBarre: const Value('6001234567890'),
        ),
      );
      expect(await db.produitsDao.rechercher('amoxi'), hasLength(1));
      expect(await db.produitsDao.parCodeBarre('6001234567890'), isNotNull);
    });
  });

  group('Ventes, crédit et quota', () {
    test(
      'numérotation, mode de paiement en code texte, quota du mois',
      () async {
        final p = await creerParacetamol(db);
        await creerLot(db, p.id, unites: 100, expiration: dansNJours(90));
        final v1 = await vendre(db, p.id, quantite: 1);
        final v2 = await vendre(
          db,
          p.id,
          quantite: 1,
          paiement: ModePaiement.orangeMoney,
        );
        expect(v1.numero, endsWith('-0001'));
        expect(v2.numero, endsWith('-0002'));
        final brut = await db
            .customSelect(
              'SELECT mode_paiement FROM ventes WHERE id = ?',
              variables: [Variable<String>(v2.id)],
            )
            .getSingle();
        expect(brut.read<String>('mode_paiement'), 'orange_money');
        expect(await db.ventesDao.nombreVentesDuMois(), 2);

        await db.ventesDao.annulerVente(v1.id, motif: 'erreur de saisie');
        expect(await db.ventesDao.nombreVentesDuMois(), 1);
      },
    );

    test('vente à crédit : crée une dette, remboursée en deux fois', () async {
      final p = await creerParacetamol(db);
      final client = await db.clientsDao.ajouter(
        nom: 'Mutuelle Gécamines',
        type: TypeClient.mutuelle,
      );
      await creerLot(db, p.id, unites: 100, expiration: dansNJours(90));
      final vente = await vendre(
        db,
        p.id,
        quantite: 10,
        paiement: ModePaiement.credit,
        clientId: client.id,
      );
      var dettes = await db.dettesDao.dettesEnCours(clientId: client.id);
      expect(dettes.single.montant, vente.total);

      await db.dettesDao.enregistrerPaiement(
        detteId: dettes.single.id,
        montant: 100,
      );
      await db.dettesDao.enregistrerPaiement(
        detteId: dettes.single.id,
        montant: 50,
      );
      dettes = await db.dettesDao.dettesEnCours(clientId: client.id);
      expect(dettes, isEmpty);
      final dette = await db.select(db.dettes).getSingle();
      expect(dette.statut, StatutDette.payee);
      expect(await db.dettesDao.paiementsDe(dette.id), hasLength(2));
    });

    test('vente à crédit sans client refusée', () async {
      final p = await creerParacetamol(db);
      await creerLot(db, p.id, unites: 10, expiration: dansNJours(90));
      expect(
        () => vendre(db, p.id, quantite: 1, paiement: ModePaiement.credit),
        throwsArgumentError,
      );
    });
  });

  group('Taux de change', () {
    test('un seul taux par jour, le dernier connu est utilisé', () async {
      await db.tauxChangeDao.definirTaux(2750, date: dansNJours(-3));
      await db.tauxChangeDao.definirTaux(2800);
      await db.tauxChangeDao.definirTaux(2850); // correction du jour
      expect((await db.tauxChangeDao.tauxDuJour())!.usdVersCdf, 2850);
      expect(
        (await db.tauxChangeDao.tauxDuJour(aLaDate: dansNJours(-1)))!
            .usdVersCdf,
        2750,
      );
      expect(await db.select(db.tauxChange).get(), hasLength(2));
    });
  });

  group('Utilisateurs', () {
    test('PIN haché, jamais en clair, vérifiable', () async {
      final u = await db.utilisateursDao.creer(
        nom: 'Caissier',
        pin: '4821',
        role: RoleUtilisateur.caissier,
      );
      expect(u.codePinHache, isNot(contains('4821')));
      expect(await db.utilisateursDao.verifierPin(u.id, '4821'), isTrue);
      expect(await db.utilisateursDao.verifierPin(u.id, '0000'), isFalse);

      await db.utilisateursDao.definirActif(u.id, actif: false);
      expect(await db.utilisateursDao.verifierPin(u.id, '4821'), isFalse);
    });

    test('format de PIN refusé', () {
      expect(() => PinHasher.hacher('12'), throwsArgumentError);
      expect(() => PinHasher.hacher('abcd'), throwsArgumentError);
    });
  });

  group('Caisse, charges, paramètres, audit', () {
    test('clôture de caisse : écarts calculés par devise', () async {
      final c = await db.cloturesCaisseDao.enregistrer(
        attenduUsd: 10000,
        attenduCdf: 5000000,
        compteUsd: 9500,
        compteCdf: 5000000,
      );
      expect(c.ecartUsd, -500);
      expect(c.ecartCdf, 0);
    });

    test('charges listées par période', () async {
      await db.chargesDao.ajouter(
        type: TypeCharge.loyer,
        montant: 20000,
        devise: Devise.usd,
      );
      final liste = await db.chargesDao.listerEntre(
        dansNJours(0),
        dansNJours(1),
      );
      expect(liste.single.type, TypeCharge.loyer);
    });

    test('paramètres : une seule ligne pour la pharmacie', () async {
      await db.parametresDao.enregistrer(nomPharmacie: 'Pharmacie du Lac');
      await db.parametresDao.enregistrer(
        nomPharmacie: 'Pharmacie du Lac',
        adresse: 'Goma',
      );
      await db.parametresDao.definirLicence(cle: 'ABC-123', active: true);
      expect(await db.select(db.parametres).get(), hasLength(1));
      final p = (await db.parametresDao.obtenir())!;
      expect(p.adresse, 'Goma');
      expect(p.licenceActive, isTrue);
    });

    test('une vente est tracée dans le journal d\'audit', () async {
      final p = await creerParacetamol(db);
      await creerLot(db, p.id, unites: 10, expiration: dansNJours(90));
      final v = await vendre(db, p.id, quantite: 1);
      final journal = await db.journalAuditDao.dernieres();
      final ventes = journal.where((j) => j.nomTable == 'ventes');
      expect(ventes.single.action, ActionsAudit.creation);
      expect(ventes.single.enregistrementId, v.id);
    });

    test('les clés étrangères sont actives', () async {
      expect(
        () => db.lotsDao.ajouterLot(
          produitId: 'inexistant',
          dateExpiration: dansNJours(10),
          quantiteUnites: 1,
          prixAchatUnitaire: 1,
          devise: Devise.cdf,
        ),
        throwsA(anything),
      );
    });
  });
}
