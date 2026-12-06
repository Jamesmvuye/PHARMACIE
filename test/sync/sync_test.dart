import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/sync/moteur_sync.dart';
import 'package:pharmagest/core/sync/serveur_sync.dart';

import '../database/outils_test_db.dart';
import 'serveur_memoire.dart';

const _pharmacie = 'pharmacie-1';

Future<MoteurSync> _moteur(
  AppDatabase db,
  ServeurMemoire serveur, {
  bool lectureSeule = false,
  int taillePaquet = 25,
}) async => MoteurSync(
  db,
  serveur,
  pharmacieId: _pharmacie,
  appareilId: await db.appareilId(),
  lectureSeule: lectureSeule,
  taillePaquet: taillePaquet,
);

Future<int> _compter(AppDatabase db, String table, [String? where]) async =>
    (await db
            .customSelect(
              'SELECT COUNT(*) AS n FROM $table'
              '${where == null ? '' : ' WHERE $where'}',
            )
            .getSingle())
        .read<int>('n');

Future<int> _reste(AppDatabase db, String lotId) async =>
    (await db.lotsDao.parId(lotId))!.quantiteRestanteUnites;

void main() {
  late ServeurMemoire serveur;
  late AppDatabase a;
  late Produit para;
  late Lot lot;

  setUp(() async {
    serveur = ServeurMemoire();
    a = ouvrirBaseDeTest();
    await a.parametresDao.enregistrer(nomPharmacie: 'Pharmacie du Lac');
    await a.utilisateursDao.creer(
      nom: 'Pat',
      pin: '1234',
      role: RoleUtilisateur.proprietaire,
    );
    await a.tauxChangeDao.definirTaux(2800);
    para = await creerParacetamol(a);
    lot = await creerLot(a, para.id, unites: 100, expiration: dansNJours(400));
  });
  tearDown(() => a.close());

  test('SCÉNARIO : 20 ventes hors ligne, retour d\'internet, tout est '
      'synchronisé sans doublon', () async {
    final moteur = await _moteur(a, serveur);

    // Pas d'internet : la synchronisation échoue proprement, rien n'est
    // perdu, les ventes continuent.
    serveur.horsLigne = true;
    await expectLater(
      moteur.synchroniser(),
      throwsA(isA<ServeurInjoignable>()),
    );
    final ventes = [
      for (var i = 0; i < 20; i++) await vendre(a, para.id, quantite: 1),
    ];
    expect(await _compter(a, 'ventes', 'synced = 0'), 20);
    expect(await _reste(a, lot.id), 80);
    await expectLater(
      moteur.synchroniser(),
      throwsA(isA<ServeurInjoignable>()),
    );
    expect(serveur.nombre('ventes'), 0);

    // Internet revient.
    serveur.horsLigne = false;
    final r = await moteur.synchroniser();
    expect(r.envoyes, greaterThan(0));
    expect(await moteur.enAttente(), 0);

    expect(serveur.nombre('ventes'), 20);
    expect(serveur.table('ventes').keys.toSet(), {
      for (final v in ventes) v.id,
    });
    final numeros = serveur.table('ventes').values.map((v) => v['numero']);
    expect(numeros.toSet(), hasLength(20)); // aucun numéro en double
    expect(serveur.nombre('lignes_vente'), 20);
    expect(serveur.nombre('mouvements_lots'), 21); // entrée + 20 ventes
    expect(serveur.table('lots')[lot.id]!['quantite_restante_unites'], 80);
    expect(serveur.nombre('produits'), 1);
    expect(serveur.nombre('utilisateurs'), 1);
    expect(serveur.table('ventes').values.first['pharmacie_id'], _pharmacie);

    // Une nouvelle synchronisation n'envoie plus rien.
    final avant = serveur.lignesRecues;
    final r2 = await moteur.synchroniser();
    expect(r2.envoyes, 0);
    expect(serveur.lignesRecues, avant);
    expect(serveur.nombre('ventes'), 20);
    expect(await _reste(a, lot.id), 80);
  });

  test('coupure au milieu d\'un envoi : reprise sans doublon ni stock '
      'compté deux fois', () async {
    final moteur = await _moteur(a, serveur, taillePaquet: 10);
    for (var i = 0; i < 20; i++) {
      await vendre(a, para.id, quantite: 2);
    }
    serveur.couperApres = 37;
    await expectLater(
      moteur.synchroniser(),
      throwsA(isA<ServeurInjoignable>()),
    );
    expect(await moteur.enAttente(), greaterThan(0));

    await moteur.synchroniser();
    expect(await moteur.enAttente(), 0);
    expect(serveur.nombre('ventes'), 20);
    expect(serveur.nombre('lignes_vente'), 20);
    expect(serveur.nombre('mouvements_lots'), 21);
    expect(serveur.table('lots')[lot.id]!['quantite_restante_unites'], 60);
    expect(await _reste(a, lot.id), 60);
  });

  test('restauration complète sur un nouvel appareil (sauvegarde)', () async {
    final moteurA = await _moteur(a, serveur);
    for (var i = 0; i < 20; i++) {
      await vendre(a, para.id, quantite: 1);
    }
    await moteurA.synchroniser();

    final b = ouvrirBaseDeTest();
    addTearDown(b.close);
    final moteurB = await _moteur(b, serveur);
    final r = await moteurB.recevoir();
    expect(r.conflits, 0);

    expect(await _compter(b, 'ventes'), 20);
    expect(await _compter(b, 'lignes_vente'), 20);
    expect((await b.parametresDao.obtenir())!.nomPharmacie, 'Pharmacie du Lac');
    expect(await _reste(b, lot.id), 80);
    expect(await b.stockDao.stockProduit(para.id), 80);
    // Les comptes (PIN haché) sont restaurés : on peut se connecter.
    final pat = (await b.utilisateursDao.listerActifs()).single;
    expect(await b.utilisateursDao.verifierPin(pat.id, '1234'), isTrue);
    // Rien de ce qui a été reçu n'est à renvoyer, aucun mouvement fantôme.
    expect(await moteurB.enAttente(), 0);
    expect(await _compter(b, 'mouvements_lots'), 21);

    // B vend à son tour : son numéro ne peut pas entrer en collision.
    final vB = await vendre(b, para.id, quantite: 1);
    final numerosA = {
      for (final v in serveur.table('ventes').values) v['numero'],
    };
    expect(numerosA, isNot(contains(vB.numero)));
    await moteurB.synchroniser();
    expect(serveur.nombre('ventes'), 21);
  });

  test('stock : deux appareils vendent le même lot hors ligne, les '
      'mouvements s\'additionnent', () async {
    final moteurA = await _moteur(a, serveur);
    await moteurA.synchroniser();
    final b = ouvrirBaseDeTest();
    addTearDown(b.close);
    final moteurB = await _moteur(b, serveur);
    await moteurB.synchroniser();
    expect(await _reste(b, lot.id), 100);

    serveur.horsLigne = true;
    await vendre(a, para.id, quantite: 10);
    await vendre(b, para.id, quantite: 5);
    expect(await _reste(a, lot.id), 90);
    expect(await _reste(b, lot.id), 95);

    serveur.horsLigne = false;
    await moteurA.synchroniser();
    await moteurB.synchroniser();
    await moteurA.synchroniser();
    expect(serveur.table('lots')[lot.id]!['quantite_restante_unites'], 85);
    expect(await _reste(a, lot.id), 85);
    expect(await _reste(b, lot.id), 85);
    expect(await a.stockDao.stockProduit(para.id), 85);
  });

  test(
    'conflit : la modification la plus récente (updated_at) gagne',
    () async {
      final moteurA = await _moteur(a, serveur);
      await moteurA.synchroniser();
      final b = ouvrirBaseDeTest();
      addTearDown(b.close);
      final moteurB = await _moteur(b, serveur);
      await moteurB.synchroniser();

      Future<void> prix(AppDatabase db, int p, DateTime quand) async {
        await db.produitsDao.modifier(
          para.id,
          ProduitsCompanion(prixVenteBoite: Value(p)),
        );
        await db.customStatement(
          'UPDATE produits SET updated_at = ? WHERE id = ?',
          [quand.millisecondsSinceEpoch ~/ 1000, para.id],
        );
      }

      final t = DateTime.now();
      await prix(b, 450, t.add(const Duration(minutes: 2))); // plus récent
      await prix(a, 400, t.add(const Duration(minutes: 1)));
      // B envoie d'abord, puis A (plus ancien) : A ne doit pas écraser B.
      await moteurB.synchroniser();
      await moteurA.synchroniser();
      await moteurB.synchroniser();
      expect((await a.produitsDao.parId(para.id))!.prixVenteBoite, 450);
      expect((await b.produitsDao.parId(para.id))!.prixVenteBoite, 450);
      expect(serveur.table('produits')[para.id]!['prix_vente_boite'], 450);
    },
  );

  test('mode patron : réception seule, aucun envoi', () async {
    await (await _moteur(a, serveur)).synchroniser();
    final patron = ouvrirBaseDeTest();
    addTearDown(patron.close);
    final moteur = await _moteur(patron, serveur, lectureSeule: true);
    await moteur.synchroniser();
    expect(await _compter(patron, 'produits'), 1);
    final avant = serveur.lignesRecues;
    await patron.tauxChangeDao.definirTaux(3000); // écriture locale
    await moteur.synchroniser();
    expect(serveur.lignesRecues, avant);
  });
}
