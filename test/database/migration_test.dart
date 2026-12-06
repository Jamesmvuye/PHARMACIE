import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';

/// Tables lots / achats / lignes_achat telles qu'en v1 et v2.
void _tablesAchatsV2(dynamic brute) {
  brute.execute('''
    CREATE TABLE lots (
      id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0,
      synced INTEGER NOT NULL DEFAULT 0,
      produit_id TEXT NOT NULL REFERENCES produits (id),
      numero_lot TEXT NULL, date_expiration INTEGER NOT NULL,
      quantite_initiale_unites INTEGER NOT NULL,
      quantite_restante_unites INTEGER NOT NULL,
      prix_achat_unitaire INTEGER NOT NULL DEFAULT 0, devise TEXT NOT NULL)''');
  brute.execute('''
    CREATE TABLE achats (
      id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0,
      synced INTEGER NOT NULL DEFAULT 0, fournisseur_id TEXT NULL,
      date INTEGER NOT NULL, utilisateur_id TEXT NULL, commentaire TEXT NULL,
      total INTEGER NOT NULL, devise TEXT NOT NULL)''');
  brute.execute('''
    CREATE TABLE lignes_achat (
      id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0,
      synced INTEGER NOT NULL DEFAULT 0,
      achat_id TEXT NOT NULL REFERENCES achats (id),
      produit_id TEXT NOT NULL REFERENCES produits (id),
      lot_id TEXT NOT NULL REFERENCES lots (id),
      quantite INTEGER NOT NULL, prix_achat INTEGER NOT NULL)''');
  _tableVentesV3(brute);
}

/// Table ventes telle qu'en v1 à v3 (avant ordonnance et motif d'annulation).
void _tableVentesV3(dynamic brute) {
  brute.execute('''
    CREATE TABLE ventes (
      id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0,
      synced INTEGER NOT NULL DEFAULT 0, numero TEXT NOT NULL UNIQUE,
      date INTEGER NOT NULL, utilisateur_id TEXT NULL, client_id TEXT NULL,
      total INTEGER NOT NULL, devise TEXT NOT NULL,
      taux_du_jour REAL NOT NULL, mode_paiement TEXT NOT NULL,
      reference_paiement TEXT NULL,
      statut TEXT NOT NULL DEFAULT 'validee')''');
  _tableCloturesV4(brute);
}

/// Table parametres telle qu'en v1 à v6 (toute vraie base en a une).
void _tableParametresV6(dynamic brute) {
  brute.execute('''
    CREATE TABLE IF NOT EXISTS parametres (
      id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0,
      synced INTEGER NOT NULL DEFAULT 0, nom_pharmacie TEXT NOT NULL,
      adresse TEXT NULL, telephone TEXT NULL, licence_cle TEXT NULL,
      licence_active INTEGER NOT NULL DEFAULT 0)''');
}

/// Table clotures_caisse telle qu'en v1 à v4 (sans période ni détail).
void _tableCloturesV4(dynamic brute) {
  brute.execute('''
    CREATE TABLE clotures_caisse (
      id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0,
      synced INTEGER NOT NULL DEFAULT 0, date INTEGER NOT NULL,
      utilisateur_id TEXT NULL, attendu_usd INTEGER NOT NULL,
      attendu_cdf INTEGER NOT NULL, compte_usd INTEGER NOT NULL,
      compte_cdf INTEGER NOT NULL, ecart_usd INTEGER NOT NULL,
      ecart_cdf INTEGER NOT NULL, commentaire TEXT NULL)''');
  _tableParametresV6(brute);
}

/// Table lots telle qu'en v3 à v5 (toute vraie base en a une depuis v1).
void _tableLotsV5(dynamic brute) {
  brute.execute('''
    CREATE TABLE lots (
      id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL,
      updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0,
      synced INTEGER NOT NULL DEFAULT 0, produit_id TEXT NOT NULL,
      numero_lot TEXT NULL, date_expiration INTEGER NOT NULL,
      quantite_initiale_unites INTEGER NOT NULL,
      quantite_restante_unites INTEGER NOT NULL,
      prix_achat_unitaire INTEGER NOT NULL DEFAULT 0, devise TEXT NOT NULL,
      motif_retrait TEXT NULL, retire_le INTEGER NULL)''');
  _tableParametresV6(brute);
}

/// Migration v1 → v2 : une base créée par l'étape 2 (sans plaquettes ni
/// désignation normalisée) doit s'ouvrir sans perte de données.
void main() {
  test('v1 → v2 : colonnes ajoutées et désignations normalisées', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (brute) {
          brute.execute('''
            CREATE TABLE categories (
              id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0,
              synced INTEGER NOT NULL DEFAULT 0, nom TEXT NOT NULL)''');
          brute.execute('''
            CREATE TABLE produits (
              id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0,
              synced INTEGER NOT NULL DEFAULT 0, designation TEXT NOT NULL,
              categorie_id TEXT NULL REFERENCES categories (id),
              reference TEXT NULL, code_barre TEXT NULL, forme TEXT NULL,
              dosage TEXT NULL, sur_ordonnance INTEGER NOT NULL DEFAULT 0,
              unite_vente TEXT NOT NULL DEFAULT 'boite',
              unites_par_boite INTEGER NOT NULL DEFAULT 1,
              prix_vente_boite INTEGER NOT NULL DEFAULT 0,
              prix_vente_unite INTEGER NULL,
              devise TEXT NOT NULL DEFAULT 'USD',
              seuil_alerte_stock INTEGER NOT NULL DEFAULT 3)''');
          brute.execute(
            "INSERT INTO produits (id, created_at, updated_at, designation, "
            "unites_par_boite, prix_vente_boite) "
            "VALUES ('p1', 0, 0, 'Paracétamol 500', 30, 300)",
          );
          _tablesAchatsV2(brute);
          brute.userVersion = 1;
        },
      ),
    );
    addTearDown(db.close);

    final trouves = await db.produitsDao.rechercher('PARACETAMOL');
    expect(trouves, hasLength(1));
    final p = trouves.single;
    expect(p.designationNormalisee, 'paracetamol 500');
    expect(p.nomUnite, 'unité');
    expect(p.unitesParPlaquette, isNull);
    expect(p.prixVentePlaquette, isNull);
    expect(p.unitesParBoite, 30);
    expect(p.prixVenteBoite, 300);
  });

  test(
    'v2 → v3 : achats multi-devises, total par ligne, retrait de lot',
    () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (brute) {
            brute.execute('''
            CREATE TABLE produits (
              id TEXT NOT NULL PRIMARY KEY, created_at INTEGER NOT NULL,
              updated_at INTEGER NOT NULL, deleted INTEGER NOT NULL DEFAULT 0,
              synced INTEGER NOT NULL DEFAULT 0, designation TEXT NOT NULL)''');
            _tablesAchatsV2(brute);
            brute.execute(
              "INSERT INTO produits (id, created_at, updated_at, designation) "
              "VALUES ('p1', 0, 0, 'Sirop')",
            );
            brute.execute(
              "INSERT INTO lots (id, created_at, updated_at, produit_id, "
              "date_expiration, quantite_initiale_unites, "
              "quantite_restante_unites, prix_achat_unitaire, devise) "
              "VALUES ('l1', 0, 0, 'p1', 4102444800, 10, 10, 2000, 'CDF')",
            );
            brute.execute(
              "INSERT INTO achats (id, created_at, updated_at, date, total, "
              "devise, commentaire) "
              "VALUES ('a1', 0, 0, 0, 20000, 'CDF', 'ancien')",
            );
            brute.execute(
              "INSERT INTO lignes_achat (id, created_at, updated_at, achat_id, "
              "produit_id, lot_id, quantite, prix_achat) "
              "VALUES ('la1', 0, 0, 'a1', 'p1', 'l1', 10, 2000)",
            );
            brute.userVersion = 2;
          },
        ),
      );
      addTearDown(db.close);

      final achat = (await db.achatsDao.parId('a1'))!;
      expect(achat.totalCdf, 20000);
      expect(achat.totalUsd, 0);
      expect(achat.commentaire, 'ancien');
      final ligne = (await db.achatsDao.lignesDeAchat('a1')).single;
      expect(ligne.totalLigne, 20000);
      expect(ligne.devise, Devise.cdf);
      final lot = (await db.lotsDao.parId('l1'))!;
      expect(lot.retireLe, isNull);
      expect(lot.motifRetrait, isNull);
    },
  );

  test(
    'v3 → v4 : ordonnance, motif d\'annulation, réglages de l\'appareil',
    () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (brute) {
            _tableVentesV3(brute);
            _tableLotsV5(brute);
            brute.execute(
              "INSERT INTO ventes (id, created_at, updated_at, numero, date, "
              "total, devise, taux_du_jour, mode_paiement) "
              "VALUES ('v1', 0, 0, 'V20261201-0001', 0, 450, 'USD', 2800, "
              "'especes')",
            );
            brute.userVersion = 3;
          },
        ),
      );
      addTearDown(db.close);

      final vente = (await db.ventesDao.parId('v1'))!;
      expect(vente.numero, 'V20261201-0001');
      expect(vente.total, 450);
      expect(vente.nomPatient, isNull);
      expect(vente.nomPrescripteur, isNull);
      expect(vente.motifAnnulation, isNull);
      expect(await db.lireReglage('imprimante.type'), isNull);
      await db.ecrireReglage('imprimante.type', 'bluetooth');
      expect(await db.lireReglage('imprimante.type'), 'bluetooth');
      await db.ecrireReglage('imprimante.type', null);
      expect(await db.lireReglage('imprimante.type'), isNull);
    },
  );

  test('v4 → v5 : clôtures figées (période, détail, déclencheurs)', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (brute) {
          _tableCloturesV4(brute);
          _tableLotsV5(brute);
          brute.execute(
            "INSERT INTO clotures_caisse (id, created_at, updated_at, date, "
            "attendu_usd, attendu_cdf, compte_usd, compte_cdf, ecart_usd, "
            "ecart_cdf) VALUES ('c1', 0, 0, 0, 1000, 0, 900, 0, -100, 0)",
          );
          brute.userVersion = 4;
        },
      ),
    );
    addTearDown(db.close);

    final c = (await db.cloturesCaisseDao.parId('c1'))!;
    expect(c.ecartUsd, -100);
    expect(c.debut, isNull);
    expect(c.details, isNull);
    // Les anciennes clôtures deviennent elles aussi définitives.
    await expectLater(
      db.customStatement(
        "UPDATE clotures_caisse SET compte_usd = 1000 WHERE id = 'c1'",
      ),
      throwsA(anything),
    );
    await expectLater(
      db.customStatement("DELETE FROM clotures_caisse WHERE id = 'c1'"),
      throwsA(anything),
    );
    await db.customStatement(
      "UPDATE clotures_caisse SET synced = 1 WHERE id = 'c1'",
    );
    expect((await db.cloturesCaisseDao.parId('c1'))!.synced, isTrue);
  });

  test('v5 → v6 : mouvements de lots (reste actuel = mouvement initial), '
      'déclencheurs, sauf pendant la synchronisation', () async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (brute) {
          _tableLotsV5(brute);
          brute.execute(
            'CREATE TABLE reglages_appareil (cle TEXT NOT NULL, '
            'valeur TEXT NOT NULL, PRIMARY KEY (cle))',
          );
          brute.execute(
            "INSERT INTO lots (id, created_at, updated_at, produit_id, "
            "date_expiration, quantite_initiale_unites, "
            "quantite_restante_unites, devise) VALUES "
            "('l1', 10, 10, 'p1', 0, 100, 60, 'USD'), "
            "('l2', 10, 10, 'p1', 0, 50, 0, 'USD')",
          );
          brute.userVersion = 5;
        },
      ),
    );
    addTearDown(db.close);

    Future<List<int>> deltas(String lot) async => [
      for (final r
          in await db
              .customSelect(
                'SELECT delta FROM mouvements_lots WHERE lot_id = ? '
                'ORDER BY created_at, rowid',
                variables: [Variable<String>(lot)],
              )
              .get())
        r.read<int>('delta'),
    ];

    expect(await deltas('l1'), [60]); // le reste devient l'entrée initiale
    expect(await deltas('l2'), isEmpty); // lot vide : aucun mouvement
    await db.customStatement(
      "UPDATE lots SET quantite_restante_unites = 55 WHERE id = 'l1'",
    );
    expect(await deltas('l1'), [60, -5]);
    // Données reçues du serveur : pas de mouvement local (déjà compté).
    await db.ecrireReglage(cleApplicationSync, '1');
    await db.customStatement(
      "UPDATE lots SET quantite_restante_unites = 40 WHERE id = 'l1'",
    );
    await db.ecrireReglage(cleApplicationSync, null);
    expect(await deltas('l1'), [60, -5]);
  });

  test(
    'v6 → v7 : seuils d\'alerte ajoutés avec leurs valeurs par défaut',
    () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (brute) {
            _tableParametresV6(brute);
            brute.execute(
              "INSERT INTO parametres (id, created_at, updated_at, "
              "nom_pharmacie, licence_cle, licence_active) VALUES "
              "('ph1', 10, 10, 'Pharmacie du Fleuve', 'jeton', 1)",
            );
            brute.userVersion = 6;
          },
        ),
      );
      addTearDown(db.close);

      final p = (await db.parametresDao.obtenir())!;
      expect(p.nomPharmacie, 'Pharmacie du Fleuve');
      expect(p.licenceCle, 'jeton');
      expect(p.moisAlertePeremption, 3);
      expect(p.seuilStockDefaut, 3);
      await db.parametresDao.definirSeuils(
        moisAlertePeremption: 6,
        seuilStockDefaut: 10,
      );
      expect((await db.parametresDao.obtenir())!.moisAlertePeremption, 6);
    },
  );
}
