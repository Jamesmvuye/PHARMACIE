import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/exceptions.dart';
import 'package:pharmagest/core/licence/jeton_licence.dart';
import 'package:pharmagest/core/sync/serveur_sync.dart';
import 'package:pharmagest/features/licence/data/licence_service.dart';

import '../database/outils_test_db.dart';

/// Serveur de licences en mémoire : signe avec une vraie paire Ed25519,
/// comme la fonction Supabase `activer-licence`.
class ServeurLicenceMemoire implements ServeurLicence {
  ServeurLicenceMemoire(this.paire, {this.cles = const {'PHG-ABCD-EFGH-JKMN'}});

  final SimpleKeyPair paire;
  final Set<String> cles;
  final Map<String, String> liaisons = {};
  bool injoignable = false;
  int appels = 0;
  DateTime? expire;

  @override
  Future<String> activer({
    required String cle,
    required String pharmacieId,
    required String appareilId,
  }) async {
    appels++;
    if (injoignable) throw ServeurInjoignable(Exception('hors ligne'));
    if (!cles.contains(cle)) {
      throw const LicenceRefuseeException(MotifLicence.inconnue);
    }
    final liee = liaisons.putIfAbsent(cle, () => pharmacieId);
    if (liee != pharmacieId) {
      throw const LicenceRefuseeException(MotifLicence.dejaUtilisee);
    }
    return signer(
      paire,
      JetonLicence(
        cle: cle,
        pharmacieId: pharmacieId,
        emiseLe: DateTime.now(),
        expireLe: expire,
      ),
    );
  }
}

Future<String> signer(SimpleKeyPair paire, JetonLicence j) async {
  final contenu = utf8.encode(jsonEncode(j.versJson()));
  final signature = await Ed25519().sign(contenu, keyPair: paire);
  return assemblerJeton(contenu, signature.bytes);
}

void main() {
  late AppDatabase db;
  late SimpleKeyPair paire;
  late VerificateurLicence verificateur;
  late ServeurLicenceMemoire serveur;
  late LicenceService service;
  late Utilisateur proprietaire;
  late ParametresPharmacie pharmacie;

  setUp(() async {
    db = ouvrirBaseDeTest();
    paire = await Ed25519().newKeyPair();
    verificateur = VerificateurLicence((await paire.extractPublicKey()).bytes);
    serveur = ServeurLicenceMemoire(paire);
    service = LicenceService(db, verificateur: verificateur, serveur: serveur);
    // Comme appDatabaseProvider : le drapeau seul ne suffit pas.
    db.controleLicence = (p) async =>
        p.licenceCle != null &&
        await verificateur.verifier(p.licenceCle!, pharmacieId: p.id) != null;
    await db.parametresDao.enregistrer(nomPharmacie: 'Pharmacie Test');
    pharmacie = (await db.parametresDao.obtenir())!;
    proprietaire = await db.utilisateursDao.creer(
      nom: 'Patron',
      pin: '1234',
      role: RoleUtilisateur.proprietaire,
    );
  });

  tearDown(() => db.close());

  group('clé de licence', () {
    test('la saisie est normalisée', () {
      expect(
        normaliserCleLicence(' phg abcd-efgh jkmn '),
        'PHG-ABCD-EFGH-JKMN',
      );
      expect(normaliserCleLicence('PHG-ABCD-EFGH-JKM'), isNull);
      // 0, O, 1 et I sont exclus (confusions à la saisie).
      expect(normaliserCleLicence('PHG-ABCD-EFGH-JKM0'), isNull);
      expect(normaliserCleLicence('XYZ-ABCD-EFGH-JKMN'), isNull);
    });
  });

  group('jeton signé', () {
    test('authentique et lié à la pharmacie : accepté', () async {
      final jeton = await signer(
        paire,
        JetonLicence(
          cle: 'PHG-ABCD-EFGH-JKMN',
          pharmacieId: pharmacie.id,
          emiseLe: DateTime.now(),
        ),
      );
      final j = await verificateur.verifier(jeton, pharmacieId: pharmacie.id);
      expect(j?.cle, 'PHG-ABCD-EFGH-JKMN');
    });

    test('autre pharmacie, échu, falsifié ou autre signataire : refusé', () async {
      final j = JetonLicence(
        cle: 'PHG-ABCD-EFGH-JKMN',
        pharmacieId: pharmacie.id,
        emiseLe: DateTime(2026),
        expireLe: DateTime(2027),
      );
      final jeton = await signer(paire, j);
      expect(await verificateur.verifier(jeton, pharmacieId: 'autre'), isNull);
      expect(
        await verificateur.verifier(
          jeton,
          pharmacieId: pharmacie.id,
          maintenant: DateTime(2027, 2),
        ),
        isNull,
      );
      // Contenu modifié (échéance repoussée) : la signature ne correspond plus.
      final faux = assemblerJeton(
        utf8.encode(
          jsonEncode({...j.versJson(), 'expire': '2099-01-01T00:00:00Z'}),
        ),
        base64Url.decode(base64Url.normalize(jeton.split('.')[1])),
      );
      expect(
        await verificateur.verifier(faux, pharmacieId: pharmacie.id),
        isNull,
      );
      final pirate = await Ed25519().newKeyPair();
      expect(
        await verificateur.verifier(
          await signer(pirate, j),
          pharmacieId: pharmacie.id,
          maintenant: DateTime(2026, 6),
        ),
        isNull,
      );
      expect(
        await verificateur.verifier(
          'n.importe.quoi',
          pharmacieId: pharmacie.id,
        ),
        isNull,
      );
      expect(
        await VerificateurLicence(null)
            .verifier(jeton, pharmacieId: pharmacie.id),
        isNull,
      );
    });
  });

  group('activation', () {
    test('vérifiée en ligne une fois, puis fonctionne hors ligne', () async {
      expect((await service.etat()).active, isFalse);
      final etat = await service.activer(
        'phg-abcd-efgh-jkmn',
        acteur: proprietaire,
      );
      expect(etat.active, isTrue);
      expect(etat.cle, 'PHG-ABCD-EFGH-JKMN');
      expect(serveur.appels, 1);

      // Plus d'internet : la licence reste reconnue, sans appel au serveur.
      serveur.injoignable = true;
      expect((await service.etat()).active, isTrue);
      expect(await db.licenceEstValide(), isTrue);
      expect(serveur.appels, 1);

      final journal = await db.journalAuditDao.dernieres();
      expect(
        journal.map((e) => e.action),
        contains(ActionsAudit.activationLicence),
      );
      // Le jeton n'est pas recopié dans le journal, seulement la clé.
      expect(
        journal
            .firstWhere((e) => e.action == ActionsAudit.activationLicence)
            .nouvelleValeur,
        isNot(contains('.')),
      );
    });

    test(
      'refus : rôle, format, clé inconnue, déjà utilisée, hors ligne',
      () async {
        final gerant = await db.utilisateursDao.creer(
          nom: 'Gérant',
          pin: '5678',
          role: RoleUtilisateur.gerant,
        );
        Future<void> refus(String cle, Utilisateur u, Matcher m) =>
            expectLater(service.activer(cle, acteur: u), throwsA(m));

        await refus(
          'PHG-ABCD-EFGH-JKMN',
          gerant,
          isA<LicenceRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifLicence.interdite,
          ),
        );
        await refus(
          'ABCD',
          proprietaire,
          isA<LicenceRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifLicence.formatInvalide,
          ),
        );
        await refus(
          'PHG-ZZZZ-ZZZZ-ZZZZ',
          proprietaire,
          isA<LicenceRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifLicence.inconnue,
          ),
        );
        serveur.liaisons['PHG-ABCD-EFGH-JKMN'] = 'autre-pharmacie';
        await refus(
          'PHG-ABCD-EFGH-JKMN',
          proprietaire,
          isA<LicenceRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifLicence.dejaUtilisee,
          ),
        );
        serveur
          ..liaisons.clear()
          ..injoignable = true;
        await refus(
          'PHG-ABCD-EFGH-JKMN',
          proprietaire,
          isA<ServeurInjoignable>(),
        );
        expect((await service.etat()).active, isFalse);
      },
    );

    test('sans serveur ou sans clé publique : indisponible', () async {
      final sansServeur = LicenceService(db, verificateur: verificateur);
      await expectLater(
        sansServeur.activer('PHG-ABCD-EFGH-JKMN', acteur: proprietaire),
        throwsA(
          isA<LicenceRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifLicence.indisponible,
          ),
        ),
      );
    });

    test('jeton renvoyé pour une autre clé : refusé', () async {
      final tricheur = _ServeurAutreCle(paire);
      final s = LicenceService(
        db,
        verificateur: verificateur,
        serveur: tricheur,
      );
      await expectLater(
        s.activer('PHG-ABCD-EFGH-JKMN', acteur: proprietaire),
        throwsA(
          isA<LicenceRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifLicence.reponseInvalide,
          ),
        ),
      );
    });
  });

  group('quota de la version gratuite', () {
    Future<void> ventes(int n) async {
      final para = await creerParacetamol(db);
      await creerLot(db, para.id, unites: 1000, expiration: dansNJours(400));
      db.utilisateurCourantId = proprietaire.id;
      for (var i = 0; i < n; i++) {
        await vendre(db, para.id, quantite: 1);
      }
    }

    test(
      'le drapeau « licence active » modifié à la main ne suffit pas',
      () async {
        await ventes(quotaVentesGratuitParMois);
        await db.parametresDao.definirLicence(cle: 'faux-jeton', active: true);
        expect(await db.licenceEstValide(), isFalse);
        final etat = await service.etat();
        expect(etat.active, isFalse);
        expect(etat.ventesDuMois, quotaVentesGratuitParMois);
        expect(etat.restantes, 0);
        final para = (await db.produitsDao.rechercher('')).first;
        await expectLater(
          vendre(db, para.id, quantite: 1),
          throwsA(isA<LicenceRequiseException>()),
        );
      },
    );

    test('licence activée : ventes au-delà du quota', () async {
      await ventes(quotaVentesGratuitParMois);
      await service.activer('PHG-ABCD-EFGH-JKMN', acteur: proprietaire);
      final para = (await db.produitsDao.rechercher('')).first;
      await vendre(db, para.id, quantite: 1);
      expect(
        await db.ventesDao.nombreVentesDuMois(),
        quotaVentesGratuitParMois + 1,
      );
    });

    test('licence échue : retour à la version gratuite', () async {
      serveur.expire = DateTime.now().add(const Duration(days: 30));
      await service.activer('PHG-ABCD-EFGH-JKMN', acteur: proprietaire);
      expect((await service.etat()).active, isTrue);
      final plusTard = DateTime.now().add(const Duration(days: 31));
      expect((await service.etat(maintenant: plusTard)).active, isFalse);
    });
  });
}

class _ServeurAutreCle implements ServeurLicence {
  _ServeurAutreCle(this.paire);
  final SimpleKeyPair paire;

  @override
  Future<String> activer({
    required String cle,
    required String pharmacieId,
    required String appareilId,
  }) => signer(
    paire,
    JetonLicence(
      cle: 'PHG-ZZZZ-ZZZZ-ZZZZ',
      pharmacieId: pharmacieId,
      emiseLe: DateTime.now(),
    ),
  );
}
