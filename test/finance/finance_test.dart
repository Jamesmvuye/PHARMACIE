import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:excel/excel.dart' as xl;
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/ventes_dao.dart';
import 'package:pharmagest/features/finance/data/finance_service.dart';
import 'package:pharmagest/features/finance/domain/rapport_financier.dart';
import 'package:pharmagest/features/finance/presentation/exports_finance.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

import '../database/outils_test_db.dart';

final _jour = DateTime(2026, 12, 1);
final _soir = DateTime(2026, 12, 1, 20);
final _valide = DateTime(2028, 1, 31);

void main() {
  late AppDatabase db;
  late FinanceService service;
  late Produit para;
  late Utilisateur gerant, caissier;
  final t = lookupAppLocalizations(const Locale('fr'));

  setUp(() async {
    db = ouvrirBaseDeTest();
    service = FinanceService(db);
    para = await creerParacetamol(db);
    gerant = await db.utilisateursDao.creer(
      nom: 'Gil',
      pin: '2222',
      role: RoleUtilisateur.gerant,
    );
    caissier = await db.utilisateursDao.creer(
      nom: 'Cathy',
      pin: '3333',
      role: RoleUtilisateur.caissier,
    );
    await db.tauxChangeDao.definirTaux(2800, date: _jour);
  });
  tearDown(() => db.close());

  Future<Vente> vente(
    int heure, {
    int quantite = 10,
    int prix = 15,
    Devise devise = Devise.usd,
    ModePaiement paiement = ModePaiement.especes,
    String? clientId,
    DateTime? jour,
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
    date: (jour ?? _jour).add(Duration(hours: heure)),
  );

  group('Rapport journalier', () {
    test('CA, coût d\'achat, bénéfice brut, charges, gain net, stock, dettes', () async {
      await creerLot(db, para.id, unites: 500, expiration: _valide); // 0,05 $
      await creerLot(
        db,
        para.id,
        unites: 20,
        expiration: DateTime(2026, 11, 20),
      ); // périmé
      final client = await db.clientsDao.ajouter(nom: 'Mutuelle');

      await vente(9); // 10 × 0,15 $ = 1,50 $ ; coût 0,50 $
      // 10 × 280 FC = 2 800 FC = 1,00 $ au taux de la vente ; coût 0,50 $
      await vente(10, prix: 28000, devise: Devise.cdf);
      // Crédit : compté dans le CA (vente faite), 1,50 $ ; coût 0,50 $
      await vente(11, paiement: ModePaiement.credit, clientId: client.id);
      final annulee = await vente(12, quantite: 100);
      await db.ventesDao.annulerVente(annulee.id, motif: 'Erreur');
      await vente(9, jour: DateTime(2026, 11, 30)); // autre jour

      final dette = (await db.dettesDao.dettesEnCours()).single;
      await db.dettesDao.enregistrerPaiement(detteId: dette.id, montant: 50);

      await service.ajouterCharge(
        acteur: gerant,
        type: TypeCharge.loyer,
        montant: 100,
        devise: Devise.usd,
        date: _jour,
      );
      await service.ajouterCharge(
        acteur: gerant,
        type: TypeCharge.transport,
        montant: 280000, // 2 800 FC = 1,00 $
        devise: Devise.cdf,
        date: _jour,
        description: 'Taxi dépôt',
      );

      final r = await service.rapport(
        PeriodeRapport.jour,
        _jour,
        maintenant: _soir,
      );
      expect(r.nombreVentes, 3);
      expect(r.chiffreAffaires, 150 + 100 + 150);
      expect(r.coutAchat, 150);
      expect(r.beneficeBrut, 250);
      expect(r.chargesParType, {
        TypeCharge.loyer: 100,
        TypeCharge.transport: 100,
      });
      expect(r.charges, 200);
      expect(r.gainNet, 50);
      // Stock vendable : 500 − 40 vendues = 460 × 0,05 $ ; périmé 20 × 0,05 $.
      expect(r.valeurStock, 460 * 5);
      expect(r.valeurPerimee, 20 * 5);
      expect(r.dettesClients, 100);
      expect(r.taux, 2800);
      expect(r.enCdf(100), 280000);
      expect(r.lignesSansPrixAchat, 0);
      expect(r.montantsNonConvertis, isFalse);
      expect(r.jours, hasLength(1));
    });

    test('ligne vendue sans prix d\'achat signalée', () async {
      await creerLot(
        db,
        para.id,
        unites: 50,
        expiration: _valide,
        prixAchat: 0,
      );
      await vente(9);
      final r = await service.rapport(
        PeriodeRapport.jour,
        _jour,
        maintenant: _soir,
      );
      expect(r.coutAchat, 0);
      expect(r.lignesSansPrixAchat, 1);
    });
  });

  test('rapport mensuel : un point par jour pour le graphique', () async {
    await creerLot(db, para.id, unites: 500, expiration: _valide);
    await vente(9); // 1er
    await vente(9, quantite: 20, jour: DateTime(2026, 12, 15)); // 15
    await vente(9, jour: DateTime(2026, 11, 30)); // hors mois
    final r = await service.rapport(
      PeriodeRapport.mois,
      DateTime(2026, 12, 10),
      maintenant: DateTime(2026, 12, 31, 12),
    );
    expect(r.jours, hasLength(31));
    expect(r.jours[0].ventes, 150);
    expect(r.jours[0].benefice, 100);
    expect(r.jours[14].ventes, 300);
    expect(r.jours[14].coutAchat, 100);
    expect(r.jours[1].nombreVentes, 0);
    expect(r.chiffreAffaires, 450);
    expect(r.debut, DateTime(2026, 12));
    expect(r.fin, DateTime(2027, 1));
  });

  group('Charges', () {
    test(
      'caissier refusé, montant nul et « autre » sans description refusés',
      () async {
        Future<Charge> ajouter(
          Utilisateur u, {
          TypeCharge type = TypeCharge.loyer,
          int montant = 100,
          String? description,
        }) => service.ajouterCharge(
          acteur: u,
          type: type,
          montant: montant,
          devise: Devise.usd,
          date: _jour,
          description: description,
        );
        Matcher refus(MotifCharge m) => throwsA(
          isA<ChargeRefuseeException>().having((e) => e.motif, 'motif', m),
        );
        expect(() => ajouter(caissier), refus(MotifCharge.interdite));
        expect(
          () => ajouter(gerant, montant: 0),
          refus(MotifCharge.montantInvalide),
        );
        expect(
          () => ajouter(gerant, type: TypeCharge.autre, description: '  '),
          refus(MotifCharge.descriptionObligatoire),
        );
        final c = await ajouter(
          gerant,
          type: TypeCharge.salaires,
          montant: 15000,
          description: 'Salaire décembre',
        );
        expect(c.type, TypeCharge.salaires);
        expect(c.description, 'Salaire décembre');
      },
    );

    test('ajout et suppression tracés ; supprimée = hors rapport', () async {
      final c = await service.ajouterCharge(
        acteur: gerant,
        type: TypeCharge.loyer,
        montant: 5000,
        devise: Devise.usd,
        date: _jour,
      );
      final audits = await db.journalAuditDao.rechercher();
      final ajout = audits.singleWhere(
        (e) => e.action == ActionsAudit.creation && e.nomTable == 'charges',
      );
      expect(ajout.utilisateurId, gerant.id);
      expect((jsonDecode(ajout.nouvelleValeur!) as Map)['montant'], 5000);

      expect(
        () => service.supprimerCharge(acteur: caissier, id: c.id),
        throwsA(isA<ChargeRefuseeException>()),
      );
      await service.supprimerCharge(acteur: gerant, id: c.id);
      final r = await service.rapport(
        PeriodeRapport.jour,
        _jour,
        maintenant: _soir,
      );
      expect(r.charges, 0);
      expect(
        (await db.journalAuditDao.rechercher()).where(
          (e) =>
              e.action == ActionsAudit.suppression && e.nomTable == 'charges',
        ),
        hasLength(1),
      );
    });
  });

  test('rapport d\'inventaire et de lots : périmés compris, fournisseur, '
      'état', () async {
    final fournisseur = await db.fournisseursDao.ajouter(nom: 'Pharmakina');
    final lot = await creerLot(db, para.id, unites: 45, expiration: _valide);
    await db
        .into(db.achats)
        .insert(
          AchatsCompanion.insert(
            fournisseurId: Value(fournisseur.id),
            date: Value(_jour),
          ),
        );
    final achat = (await db.select(db.achats).get()).single;
    await db
        .into(db.lignesAchat)
        .insert(
          LignesAchatCompanion.insert(
            achatId: achat.id,
            produitId: para.id,
            lotId: lot.id,
            quantite: 45,
            prixAchat: 5,
          ),
        );
    await creerLot(db, para.id, unites: 6, expiration: DateTime(2026, 11, 20));
    final lots = await service.lotsPourInspection(maintenant: _soir);
    expect(lots, hasLength(2));
    expect(lots.first.perime, isTrue); // expiration la plus ancienne d'abord
    expect(lots.first.valeur, 30);
    expect(lots.last.fournisseur, 'Pharmakina');
    expect(lots.last.perime, isFalse);
    expect(lots.last.bientot, isFalse);

    final octets = inventaireExcel(
      t: t,
      pharmacie: 'Pharmacie Test',
      lots: lots,
    );
    final feuille = xl.Excel.decodeBytes(octets).tables[t.inspectionFeuille]!;
    final textes = [
      for (final ligne in feuille.rows)
        for (final c in ligne) c?.value.toString() ?? '',
    ];
    expect(textes, contains('Paracétamol 500 mg'));
    expect(textes, contains('PÉRIMÉ'));
    expect(textes, contains('Pharmakina'));
    final pdf = await inventairePdf(
      t: t,
      pharmacie: 'Pharmacie Test',
      lots: lots,
    );
    expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');
  });

  test(
    'exports du rapport : PDF valide, Excel avec montants en nombres',
    () async {
      await creerLot(db, para.id, unites: 500, expiration: _valide);
      await vente(9);
      final charge = await service.ajouterCharge(
        acteur: gerant,
        type: TypeCharge.transport,
        montant: 50,
        devise: Devise.usd,
        date: _jour,
        description: 'Livraison — dépôt', // tiret long : remplacé dans le PDF
      );
      final r = await service.rapport(
        PeriodeRapport.mois,
        _jour,
        maintenant: _soir,
      );
      final pdf = await rapportPdf(
        t: t,
        pharmacie: 'Pharmacie Test',
        rapport: r,
        charges: [charge],
      );
      expect(ascii.decode(pdf.sublist(0, 5)), '%PDF-');

      final excel = xl.Excel.decodeBytes(
        rapportExcel(
          t: t,
          pharmacie: 'Pharmacie Test',
          rapport: r,
          charges: [charge],
        ),
      );
      expect(
        excel.tables.keys,
        containsAll([
          t.financeFeuilleRapport,
          t.financeFeuilleJours,
          t.financeFeuilleCharges,
        ]),
      );
      final lignes = excel.tables[t.financeFeuilleRapport]!.rows;
      final ca = lignes.firstWhere(
        (l) =>
            l.isNotEmpty && l[0]?.value.toString() == t.financeChiffreAffaires,
      );
      num nombre(xl.CellValue? v) => switch (v) {
        xl.DoubleCellValue(:final value) => value,
        xl.IntCellValue(:final value) => value,
        _ => double.nan,
      };
      expect(nombre(ca[1]!.value), 1.5);
      expect(nombre(ca[2]!.value), 4200); // 1,50 $ × 2 800
      expect(excel.tables[t.financeFeuilleJours]!.maxRows, 32);
    },
  );

  test('texte PDF : uniquement des caractères Latin-1', () {
    expect(textePdf('1 200,50 \$ — œuf ≈ 3'), '1 200,50 \$ - oeuf ~ 3');
    expect(textePdf('é à ç'), 'é à ç');
    expect(textePdf('→'), '?');
  });
}
