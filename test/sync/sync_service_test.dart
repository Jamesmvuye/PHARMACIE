import 'package:drift/drift.dart' show Value;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/sync/compte_distant.dart';
import 'package:pharmagest/core/sync/indicateur_sync.dart';
import 'package:pharmagest/core/sync/serveur_sync.dart';
import 'package:pharmagest/core/sync/sync_controller.dart';
import 'package:pharmagest/core/sync/sync_service.dart';
import 'package:pharmagest/features/patron/data/patron_service.dart';
import 'package:pharmagest/features/patron/domain/notifications_patron.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

import '../database/outils_test_db.dart';
import 'compte_memoire.dart';

Future<AppDatabase> _pharmacieAvecVentes() async {
  final db = ouvrirBaseDeTest();
  await db.parametresDao.enregistrer(nomPharmacie: 'Pharmacie du Lac');
  final pat = await db.utilisateursDao.creer(
    nom: 'Pat',
    pin: '1234',
    role: RoleUtilisateur.proprietaire,
  );
  db.utilisateurCourantId = pat.id;
  await db.tauxChangeDao.definirTaux(2800);
  final para = await creerParacetamol(db);
  await creerLot(db, para.id, unites: 100, expiration: dansNJours(400));
  await vendre(db, para.id, quantite: 2); // 30 c, espèces
  await vendre(db, para.id, quantite: 4, paiement: ModePaiement.mpesa);
  final v = await vendre(db, para.id, quantite: 1);
  await db.ventesDao.annulerVente(v.id, motif: 'Erreur de saisie');
  return db;
}

void main() {
  late CompteMemoire compte;
  setUp(() => compte = CompteMemoire());
  tearDown(() => compte.fermer());

  group('liaison', () {
    test('lier la pharmacie au compte : tout l\'historique part', () async {
      final db = await _pharmacieAvecVentes();
      addTearDown(db.close);
      final service = SyncService(db, compte);
      expect(await service.config(), isNull);

      await expectLater(
        service.lierCettePharmacie(),
        throwsA(
          isA<CompteException>().having(
            (e) => e.motif,
            'motif',
            MotifCompte.nonConnecte,
          ),
        ),
      );
      await compte.creerCompte('pat@exemple.cd', 'secret123');
      final config = await service.lierCettePharmacie();
      final p = (await db.parametresDao.obtenir())!;
      expect(config.pharmacieId, p.id);
      expect(config.mode, ModeSync.pharmacie);
      expect(compte.pharmacies[p.id]?.proprietaire, 'pat@exemple.cd');
      expect((await service.config())!.pharmacieId, p.id);

      final moteur = await service.moteur(config);
      expect(await moteur.enAttente(), greaterThan(0));
      await moteur.synchroniser();
      expect(await moteur.enAttente(), 0);
      expect(compte.serveur.nombre('ventes'), 3);
    });

    test('un compte déjà lié à une autre pharmacie est refusé', () async {
      final db = await _pharmacieAvecVentes();
      addTearDown(db.close);
      compte.comptes['pat@exemple.cd'] = 'secret123';
      compte.pharmacies['autre'] = (
        nom: 'Autre',
        proprietaire: 'pat@exemple.cd',
      );
      await compte.connecter('pat@exemple.cd', 'secret123');
      await expectLater(
        SyncService(db, compte).lierCettePharmacie(),
        throwsA(
          isA<LiaisonRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifLiaison.compteAutrePharmacie,
          ),
        ),
      );
      expect(await SyncService(db, compte).config(), isNull);
    });

    test(
      'sans Supabase (CompteIndisponible) : rien n\'est configuré',
      () async {
        final db = ouvrirBaseDeTest();
        addTearDown(db.close);
        await db.ecrireReglage(cleSyncPharmacie, 'x');
        expect(
          await SyncService(db, const CompteIndisponible()).config(),
          isNull,
        );
      },
    );
  });

  group('restauration et patron', () {
    test('restaurer sur un appareil neuf, puis refuser un appareil non vide', () async {
      final a = await _pharmacieAvecVentes();
      addTearDown(a.close);
      final id = await compte.publier(a);

      final b = ouvrirBaseDeTest();
      addTearDown(b.close);
      await compte.connecter('patron@exemple.cd', 'secret123');
      final service = SyncService(b, compte);
      final sauvegardes = await service.sauvegardes();
      expect(sauvegardes.single.id, id);
      await service.restaurer(sauvegardes.single, mode: ModeSync.pharmacie);
      expect((await b.parametresDao.obtenir())!.id, id);
      expect(await service.derniereSynchro(), isNotNull);
      expect(await service.estPatron(), isFalse);

      // Un appareil qui a déjà SA pharmacie ne peut pas en recevoir une autre.
      final c = ouvrirBaseDeTest();
      addTearDown(c.close);
      await c.parametresDao.enregistrer(nomPharmacie: 'Autre');
      await expectLater(
        SyncService(
          c,
          compte,
        ).restaurer(sauvegardes.single, mode: ModeSync.pharmacie),
        throwsA(isA<LiaisonRefuseeException>()),
      );
    });

    test('restauration coupée : on reprend où elle s\'était arrêtée', () async {
      final a = await _pharmacieAvecVentes();
      addTearDown(a.close);
      await compte.publier(a);
      final b = ouvrirBaseDeTest();
      addTearDown(b.close);
      await compte.connecter('patron@exemple.cd', 'secret123');
      final service = SyncService(b, compte);
      final p = (await service.sauvegardes()).single;

      // Coupure après utilisateurs, paramètres et catégories.
      compte.serveur.couperReceptionApres = 3;
      await expectLater(
        service.restaurer(p, mode: ModeSync.pharmacie),
        throwsA(isA<ServeurInjoignable>()),
      );
      expect(await b.parametresDao.obtenir(), isNotNull); // déjà reçus
      Future<int> ventes() => b
          .customSelect('SELECT COUNT(*) AS n FROM ventes')
          .getSingle()
          .then((r) => r.read<int>('n'));
      expect(await ventes(), 0);

      // Nouvel essai : pas de refus « appareil non vide », on reprend.
      await service.restaurer(p, mode: ModeSync.pharmacie);
      expect(await ventes(), 3);
      final para = (await a.produitsDao.rechercher('')).single;
      expect(
        await b.stockDao.stockProduit(para.id),
        await a.stockDao.stockProduit(para.id),
      );
    });

    test('mode patron : configuration en lecture seule', () async {
      final a = await _pharmacieAvecVentes();
      addTearDown(a.close);
      await compte.publier(a);
      final tel = ouvrirBaseDeTest();
      addTearDown(tel.close);
      await compte.connecter('patron@exemple.cd', 'secret123');
      final service = SyncService(tel, compte);
      await service.restaurer(
        (await service.sauvegardes()).single,
        mode: ModeSync.patron,
      );
      expect(await service.estPatron(), isTrue);
      final moteur = await service.moteur((await service.config())!);
      expect(moteur.lectureSeule, isTrue);
    });
  });

  group('tableau du patron', () {
    test(
      'ventes du jour, encaissements par mode, bénéfice, notifications',
      () async {
        final a = await _pharmacieAvecVentes();
        addTearDown(a.close);
        // Prix modifié + clôture avec écart, puis clôture juste (sans alerte).
        final para = (await a.produitsDao.rechercher('')).single;
        await a.produitsDao.modifier(
          para.id,
          const ProduitsCompanion(prixVenteBoite: Value(350)),
        );
        await a.cloturesCaisseDao.enregistrer(
          attenduUsd: 30,
          attenduCdf: 0,
          compteUsd: 20,
          compteCdf: 0,
        );
        await a.cloturesCaisseDao.enregistrer(
          attenduUsd: 0,
          attenduCdf: 0,
          compteUsd: 0,
          compteCdf: 0,
        );
        await compte.publier(a);

        // Le téléphone du patron reçoit tout et calcule le tableau.
        final tel = ouvrirBaseDeTest();
        addTearDown(tel.close);
        await compte.connecter('patron@exemple.cd', 'secret123');
        final service = SyncService(tel, compte);
        await service.restaurer(
          (await service.sauvegardes()).single,
          mode: ModeSync.patron,
        );
        final tableau = await PatronService(tel).tableau();

        expect(tableau.nomPharmacie, 'Pharmacie du Lac');
        expect(tableau.nombreVentesJour, 2);
        expect(tableau.nombreAnnuleesJour, 1);
        expect(tableau.encaissements[ModePaiement.especes], {Devise.usd: 30});
        expect(tableau.encaissements[ModePaiement.mpesa], {Devise.usd: 60});
        expect(tableau.jour.chiffreAffaires, 90);
        expect(tableau.jour.beneficeBrut, 90 - 6 * 5);
        expect(tableau.mois.beneficeBrut, 60);
        expect(tableau.dernieresActions, isNotEmpty);

        final types = tableau.notifications.map((n) => n.type).toList();
        expect(
          types,
          unorderedEquals([
            TypeNotification.venteAnnulee,
            TypeNotification.ecartCaisse,
            TypeNotification.modificationPrix,
          ]),
        );
        final annulation = tableau.notifications.firstWhere(
          (n) => n.type == TypeNotification.venteAnnulee,
        );
        expect(annulation.motif, 'Erreur de saisie');
        expect(annulation.sujet, startsWith('V'));
        final ecart = tableau.notifications.firstWhere(
          (n) => n.type == TypeNotification.ecartCaisse,
        );
        expect(ecart.ecartUsd, -10);
        expect(tableau.nouvelles, hasLength(3));

        await PatronService(tel).marquerVu(tableau.notifications.first.date);
        expect((await PatronService(tel).tableau()).nouvelles, isEmpty);
      },
    );
  });

  test(
    'indicateur : Hors ligne, Synchronisation…, À jour (il y a X min)',
    () async {
      final t = await AppLocalizations.delegate.load(const Locale('fr'));
      final maintenant = DateTime(2026, 12, 5, 10);
      String? l(EtatSync e) => libelleSync(e, t, maintenant);

      expect(l(const EtatSync()), isNull);
      expect(l(const EtatSync(statut: StatutSync.horsLigne)), 'Hors ligne');
      expect(
        l(const EtatSync(statut: StatutSync.horsLigne, enAttente: 20)),
        'Hors ligne · 20 en attente',
      );
      expect(l(const EtatSync(statut: StatutSync.enCours)), 'Synchronisation…');
      EtatSync aJour(Duration il) =>
          EtatSync(statut: StatutSync.aJour, derniere: maintenant.subtract(il));
      expect(l(aJour(const Duration(seconds: 20))), 'À jour (à l\'instant)');
      expect(l(aJour(const Duration(minutes: 7))), 'À jour (il y a 7 min)');
      expect(l(aJour(const Duration(hours: 3))), 'À jour (il y a 3 h)');
      expect(l(aJour(const Duration(days: 2))), 'À jour (il y a 2 j)');
    },
  );
}
