import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/ventes_dao.dart';
import 'package:pharmagest/features/sales/data/cloture_service.dart';
import 'package:pharmagest/features/sales/domain/ticket_cloture.dart';

import '../database/outils_test_db.dart';

/// Journée fixe : les dates sont stockées à la seconde, on évite donc
/// `DateTime.now()` pour que les bornes [début, fin) soient déterministes.
final _jour = DateTime(2026, 12, 1);
DateTime _a(int h, [int m = 0]) => _jour.add(Duration(hours: h, minutes: m));

void main() {
  late AppDatabase db;
  late ClotureService service;
  late Produit para;
  late Utilisateur caissier, vendeur;

  setUp(() async {
    db = ouvrirBaseDeTest();
    service = ClotureService(db);
    para = await creerParacetamol(db);
    await creerLot(db, para.id, unites: 1000, expiration: dansNJours(400));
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

  Future<Vente> vente(
    DateTime quand, {
    int quantite = 10,
    int prix = 15,
    Devise devise = Devise.usd,
    ModePaiement paiement = ModePaiement.especes,
    String? clientId,
  }) => db.ventesDao.enregistrerVente(
    lignes: [
      LigneVenteSaisie(
        produitId: para.id,
        quantite: quantite,
        mode: UniteVente.detail,
        prixUnitaire: prix,
      ),
    ],
    devise: devise,
    tauxDuJour: 2800,
    modePaiement: paiement,
    clientId: clientId,
    referencePaiement:
        paiement == ModePaiement.especes || paiement == ModePaiement.credit
        ? null
        : 'REF123',
    date: quand,
  );

  group('Montant attendu', () {
    test('espèces seulement ; Mobile Money et crédit à part', () async {
      final client = await db.clientsDao.ajouter(nom: 'Mutuelle');
      await vente(_a(9)); // 150 USD espèces
      await vente(_a(9, 30), prix: 4000, devise: Devise.cdf); // 40 000 CDF
      await vente(_a(10), paiement: ModePaiement.mpesa); // 150 USD M-Pesa
      await vente(
        _a(11),
        paiement: ModePaiement.credit,
        clientId: client.id,
      ); // 150 USD crédit
      final annulee = await vente(_a(12), quantite: 100); // 1 500, annulée
      await db.ventesDao.annulerVente(annulee.id, motif: 'Erreur');

      final etat = await service.etatActuel(maintenant: _a(18));
      expect(etat.debut, _jour);
      expect(etat.attendu(Devise.usd), 150);
      expect(etat.attendu(Devise.cdf), 40000);
      expect(etat.mobileMoney[ModePaiement.mpesa], {Devise.usd: 150});
      expect(etat.credit, {Devise.usd: 150});
      expect(etat.nombreVentes, 4);
      expect(etat.nombreAnnulees, 1);
    });

    test('les dettes réglées en espèces entrent dans la caisse', () async {
      final client = await db.clientsDao.ajouter(nom: 'Mutuelle');
      await vente(_a(9), paiement: ModePaiement.credit, clientId: client.id);
      final dette = (await db.dettesDao.dettesEnCours(clientId: client.id))
          .single;
      await db.dettesDao.enregistrerPaiement(
        detteId: dette.id,
        montant: 100,
        date: _a(10),
      );
      await db.dettesDao.enregistrerPaiement(
        detteId: dette.id,
        montant: 50,
        modePaiement: ModePaiement.orangeMoney,
        referencePaiement: 'OM1',
        date: _a(11),
      );

      final etat = await service.etatActuel(maintenant: _a(18));
      expect(etat.ventesEspeces, isEmpty);
      expect(etat.remboursementsEspeces, {Devise.usd: 100});
      expect(etat.attendu(Devise.usd), 100);
      expect(etat.mobileMoney[ModePaiement.orangeMoney], {Devise.usd: 50});
    });

    test('la période commence à la clôture précédente', () async {
      await vente(_a(9));
      final premiere = await service.cloturer(
        acteur: caissier,
        compteUsd: 150,
        compteCdf: 0,
        maintenant: _a(13),
      );
      expect(premiere.debut, _jour);
      expect(premiere.date, _a(13));

      await vente(_a(14), quantite: 2); // 30 USD
      final etat = await service.etatActuel(maintenant: _a(18));
      expect(etat.debut, _a(13));
      expect(etat.attendu(Devise.usd), 30);
      expect(etat.nombreVentes, 1);
    });
  });

  group('Clôture', () {
    test('écart = compté − attendu, détail figé, audit', () async {
      await vente(_a(9));
      await vente(_a(10), prix: 2000, devise: Devise.cdf); // 20 000 CDF
      final c = await service.cloturer(
        acteur: caissier,
        compteUsd: 140,
        compteCdf: 25000,
        commentaire: '  billet abîmé  ',
        maintenant: _a(18),
      );
      expect(c.attenduUsd, 150);
      expect(c.attenduCdf, 20000);
      expect(c.ecartUsd, -10);
      expect(c.ecartCdf, 5000);
      expect(c.commentaire, 'billet abîmé');
      expect(c.utilisateurId, caissier.id);

      final detail = EtatCaisse.depuisCloture(c);
      expect(detail.ventesEspeces, {Devise.usd: 150, Devise.cdf: 20000});
      expect(detail.nombreVentes, 2);

      final audit = (await db.journalAuditDao.rechercher())
          .where((e) => e.action == ActionsAudit.clotureCaisse)
          .single;
      expect(audit.utilisateurId, caissier.id);
      expect(audit.enregistrementId, c.id);
      final valeurs = jsonDecode(audit.nouvelleValeur!) as Map;
      expect(valeurs['ecart_usd'], -10);
    });

    test('un vendeur ne peut pas clôturer', () async {
      expect(
        () => service.cloturer(acteur: vendeur, compteUsd: 0, compteCdf: 0),
        throwsA(
          isA<ClotureRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifCloture.interdite,
          ),
        ),
      );
    });

    test('montant négatif refusé', () async {
      expect(
        () => service.cloturer(acteur: caissier, compteUsd: -1, compteCdf: 0),
        throwsA(
          isA<ClotureRefuseeException>().having(
            (e) => e.motif,
            'motif',
            MotifCloture.montantNegatif,
          ),
        ),
      );
    });

    test(
      'une clôture enregistrée ne peut être ni modifiée ni supprimée',
      () async {
        final c = await service.cloturer(
          acteur: caissier,
          compteUsd: 0,
          compteCdf: 0,
          maintenant: _a(18),
        );
        for (final sql in [
          "UPDATE clotures_caisse SET compte_usd = 999 WHERE id = '${c.id}'",
          "UPDATE clotures_caisse SET ecart_cdf = 1 WHERE id = '${c.id}'",
          "UPDATE clotures_caisse SET deleted = 1 WHERE id = '${c.id}'",
          "UPDATE clotures_caisse SET details = '{}' WHERE id = '${c.id}'",
          "DELETE FROM clotures_caisse WHERE id = '${c.id}'",
        ]) {
          await expectLater(
            db.customStatement(sql),
            throwsA(anything),
            reason: sql,
          );
        }
        // La synchronisation future reste possible.
        await db.customStatement(
          "UPDATE clotures_caisse SET synced = 1 WHERE id = '${c.id}'",
        );
        final relue = (await db.cloturesCaisseDao.parId(c.id))!;
        expect(relue.synced, isTrue);
        expect(relue.compteUsd, 0);
      },
    );

    test('historique : plus récente en premier, avec le nom', () async {
      await service.cloturer(
        acteur: caissier,
        compteUsd: 0,
        compteCdf: 0,
        maintenant: _a(12),
      );
      final derniere = await service.cloturer(
        acteur: caissier,
        compteUsd: 0,
        compteCdf: 0,
        maintenant: _a(18),
      );
      final h = await service.historique();
      expect(h, hasLength(2));
      expect(h.first.$1.id, derniere.id);
      expect(h.first.$2, 'Cathy');
    });
  });

  test(
    'ticket de clôture : chiffres figés, écart signé, hors caisse',
    () async {
      await vente(_a(9));
      await vente(_a(10), paiement: ModePaiement.airtelMoney);
      final c = await service.cloturer(
        acteur: caissier,
        compteUsd: 160,
        compteCdf: 0,
        maintenant: _a(18),
      );
      final lignes = ticketCloture(
        cloture: c,
        pharmacie: 'Pharmacie du Centre',
        caissier: 'Cathy',
        libelles: LibellesCloture(
          titre: 'CLOTURE',
          date: 'Date',
          caissier: 'Caissier',
          periode: (d, f) => 'Du $d au $f',
          ventes: (n, a) => '$n ventes',
          especes: 'ESPECES',
          ventesEspeces: 'Ventes',
          remboursements: 'Dettes',
          attendu: 'Attendu',
          compte: 'Compté',
          ecart: 'Ecart',
          horsCaisse: 'Hors caisse',
          credit: 'Crédit',
          modePaiement: (m) => m.code,
          commentaire: 'Commentaire',
          signature: 'Signature',
        ),
      );
      final texte = lignes.map((l) => l.texte).join('\n');
      expect(texte, contains('Pharmacie du Centre'));
      expect(texte, contains('CLOTURE'));
      expect(texte, contains('Cathy'));
      expect(texte, contains('2 ventes'));
      expect(texte, contains('Hors caisse'));
      expect(texte, contains('+'));
      for (final l in lignes) {
        expect(l.texte.length, lessThanOrEqualTo(32), reason: l.texte);
      }
    },
  );
}
