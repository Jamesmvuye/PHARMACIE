import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as chemin;
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/auth/domain/erreurs_auth.dart';
import 'package:pharmagest/features/settings/data/parametres_service.dart';
import 'package:pharmagest/features/settings/data/sauvegarde_service.dart';

import '../database/outils_test_db.dart';

AppDatabase _ouvrir(String fichier) {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  // Sans synchronisation disque : les tests sur fichier restent rapides.
  return AppDatabase(
    NativeDatabase(
      File(fichier),
      setup: (brute) => brute.execute('PRAGMA synchronous = OFF'),
    ),
  );
}

void main() {
  late Directory dossier;
  late String base;

  setUp(() {
    dossier = Directory.systemTemp.createTempSync('pharmagest_test');
    base = chemin.join(dossier.path, 'pharmagest.sqlite');
  });
  tearDown(() => dossier.deleteSync(recursive: true));

  Future<(AppDatabase, Utilisateur, String)> pharmacieAvecUneVente() async {
    final db = _ouvrir(base);
    await db.parametresDao.enregistrer(nomPharmacie: 'Pharmacie du Fleuve');
    final patron = await db.utilisateursDao.creer(
      nom: 'Patron',
      pin: '1234',
      role: RoleUtilisateur.proprietaire,
    );
    db.utilisateurCourantId = patron.id;
    final para = await creerParacetamol(db);
    await creerLot(db, para.id, unites: 100, expiration: dansNJours(400));
    await vendre(db, para.id, quantite: 2);
    return (db, patron, para.id);
  }

  test('nom de fichier proposé', () {
    expect(
      nomFichierSauvegarde(DateTime(2026, 12, 5)),
      'pharmagest_2026-12-05.pgsauv',
    );
  });

  test('sauvegarde puis restauration au redémarrage, réglages de '
      'l\'appareil conservés', () async {
    var (db, patron, para) = await pharmacieAvecUneVente();
    final appareil = await db.appareilId();
    await db.ecrireReglage('imprimante.type', 'bluetooth');
    await db.ecrireReglage('sync.curseur.ventes', '123');
    final service = SauvegardeService(db);
    final fichier = chemin.join(dossier.path, 'sauvegarde.pgsauv');

    await service.exporter(fichier, acteur: patron);
    expect(File(fichier).existsSync(), isTrue);

    // Vente faite APRÈS la sauvegarde : perdue par la restauration.
    await vendre(db, para, quantite: 1);
    expect(await db.ventesDao.nombreVentesDuMois(), 2);

    final apercu = await service.preparerRestauration(
      fichier,
      cheminBase: base,
      acteur: patron,
    );
    expect(apercu.nomPharmacie, 'Pharmacie du Fleuve');
    expect(apercu.nombreVentes, 1);
    expect(apercu.nombreProduits, 1);
    expect(restaurationEnAttente(base), isTrue);
    // La base ouverte n'est pas touchée avant le redémarrage.
    expect(await db.ventesDao.nombreVentesDuMois(), 2);

    await db.close();
    expect(appliquerRestaurationEnAttente(base), isTrue);
    expect(restaurationEnAttente(base), isFalse);
    expect(File('$base.avant-restauration').existsSync(), isTrue);

    db = _ouvrir(base);
    addTearDown(db.close);
    expect(await db.ventesDao.nombreVentesDuMois(), 1);
    expect(await db.appareilId(), appareil);
    expect(await db.lireReglage('imprimante.type'), 'bluetooth');
    expect(await db.lireReglage('sync.curseur.ventes'), isNull);
    final actions = (await db.journalAuditDao.dernieres()).map((e) => e.action);
    expect(
      actions,
      containsAll([ActionsAudit.sauvegarde, ActionsAudit.restauration]),
    );
    expect(appliquerRestaurationEnAttente(base), isFalse);
  });

  test('restauration annulée avant le redémarrage', () async {
    final (db, patron, _) = await pharmacieAvecUneVente();
    addTearDown(db.close);
    final service = SauvegardeService(db);
    final fichier = chemin.join(dossier.path, 's.pgsauv');
    await service.exporter(fichier, acteur: patron);
    await service.preparerRestauration(
      fichier,
      cheminBase: base,
      acteur: patron,
    );
    annulerRestaurationEnAttente(base);
    expect(restaurationEnAttente(base), isFalse);
  });

  group('fichiers refusés (rien n\'est déposé)', () {
    late AppDatabase db;
    late Utilisateur patron;
    late SauvegardeService service;

    setUp(() async {
      (db, patron, _) = await pharmacieAvecUneVente();
      service = SauvegardeService(db);
    });
    tearDown(() => db.close());

    Future<void> refus(String fichier, MotifSauvegarde motif) async {
      await expectLater(
        service.preparerRestauration(fichier, cheminBase: base, acteur: patron),
        throwsA(
          isA<SauvegardeRefuseeException>().having(
            (e) => e.motif,
            'motif',
            motif,
          ),
        ),
      );
      expect(restaurationEnAttente(base), isFalse);
    }

    test('pas une base SQLite', () async {
      final f = File(chemin.join(dossier.path, 'texte.pgsauv'))
        ..writeAsStringSync('Bonjour ' * 50);
      await refus(f.path, MotifSauvegarde.fichierInvalide);
      await refus(
        chemin.join(dossier.path, 'absent.pgsauv'),
        MotifSauvegarde.fichierInvalide,
      );
    });

    test('base SQLite sans pharmacie', () async {
      final vide = _ouvrir(chemin.join(dossier.path, 'vide.pgsauv'));
      await vide.customStatement('VACUUM');
      await vide.close();
      await refus(
        chemin.join(dossier.path, 'vide.pgsauv'),
        MotifSauvegarde.pasPharmaGest,
      );
    });

    test('version plus récente du logiciel', () async {
      final f = chemin.join(dossier.path, 'futur.pgsauv');
      await service.exporter(f, acteur: patron);
      final futur = NativeDatabase(File(f));
      await futur.ensureOpen(_Brut());
      await futur.runCustom('PRAGMA user_version = 99');
      await futur.close();
      await refus(f, MotifSauvegarde.versionPlusRecente);
    });

    test('gérant : interdit', () async {
      final gerant = await db.utilisateursDao.creer(
        nom: 'Gérant',
        pin: '5678',
        role: RoleUtilisateur.gerant,
      );
      await expectLater(
        service.exporter(chemin.join(dossier.path, 'g.pgsauv'), acteur: gerant),
        throwsA(isA<SauvegardeRefuseeException>()),
      );
    });
  });

  group('paramètres de la pharmacie', () {
    late AppDatabase db;
    late ParametresService service;
    late Utilisateur gerant;

    setUp(() async {
      db = ouvrirBaseDeTest();
      service = ParametresService(db);
      await db.parametresDao.enregistrer(nomPharmacie: 'Ancien nom');
      gerant = await db.utilisateursDao.creer(
        nom: 'Gérant',
        pin: '5678',
        role: RoleUtilisateur.gerant,
      );
    });
    tearDown(() {
      appliquerSeuilPeremption(moisAlertePeremptionDefaut);
      return db.close();
    });

    test('en-tête du reçu modifié et tracé', () async {
      await service.enregistrerPharmacie(
        nom: '  Pharmacie de la Paix ',
        adresse: 'Av. Lumumba 12, Kinshasa',
        telephone: '',
        acteur: gerant,
      );
      final p = (await db.parametresDao.obtenir())!;
      expect(p.nomPharmacie, 'Pharmacie de la Paix');
      expect(p.adresse, 'Av. Lumumba 12, Kinshasa');
      expect(p.telephone, isNull);
      expect(p.synced, isFalse);
      final e = (await db.journalAuditDao.dernieres()).first;
      expect(e.action, ActionsAudit.modificationParametres);
      expect(e.ancienneValeur, contains('Ancien nom'));
      expect(
        () => service.enregistrerPharmacie(nom: ' ', acteur: gerant),
        throwsArgumentError,
      );
    });

    test('seuils d\'alerte appliqués tout de suite', () async {
      await service.enregistrerSeuils(
        moisPeremption: 6,
        seuilStock: 10,
        acteur: gerant,
      );
      final p = (await db.parametresDao.obtenir())!;
      expect(p.moisAlertePeremption, 6);
      expect(p.seuilStockDefaut, 10);
      expect(moisAlertePeremption, 6);
      // Un lot qui expire dans 5 mois est maintenant signalé.
      expect(
        etatPeremption(DateTime.now().add(const Duration(days: 150))),
        EtatPeremption.bientot,
      );
      expect(
        () => service.enregistrerSeuils(
          moisPeremption: 0,
          seuilStock: 1,
          acteur: gerant,
        ),
        throwsArgumentError,
      );
    });

    test('caissier : refusé', () async {
      final caissier = await db.utilisateursDao.creer(
        nom: 'Caisse',
        pin: '1111',
        role: RoleUtilisateur.caissier,
      );
      await expectLater(
        service.enregistrerSeuils(
          moisPeremption: 6,
          seuilStock: 1,
          acteur: caissier,
        ),
        throwsA(isA<ActionRefuseeException>()),
      );
    });
  });
}

class _Brut extends QueryExecutorUser {
  @override
  int get schemaVersion => 1;

  @override
  Future<void> beforeOpen(
    QueryExecutor executor,
    OpeningDetails details,
  ) async {}
}
