import 'dart:convert';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/products/data/import_produits.dart';

import '../database/outils_test_db.dart';

Uint8List _utf8(String s) => Uint8List.fromList(utf8.encode(s));

void main() {
  group('Lecture CSV', () {
    test('séparateur « ; » (Excel français), guillemets, lignes vides', () {
      final t = lireCsv(
        _utf8(
          'Désignation;Prix\r\n'
          '"Sirop ""toux"" enfant";2,50\r\n'
          '\r\n'
          '"Paracétamol; 500 mg";1,20\r\n',
        ),
      );
      expect(t.lignes[0], ['Désignation', 'Prix']);
      expect(t.lignes[1], ['Sirop "toux" enfant', '2,50']);
      expect(t.lignes[3], ['Paracétamol; 500 mg', '1,20']);
    });

    test('séparateur « , » et encodage Windows (latin-1)', () {
      final octets = Uint8List.fromList(
        latin1.encode('Désignation,Catégorie\nGélule,Antibiotiques\n'),
      );
      final t = lireCsv(octets);
      expect(t.lignes[0], ['Désignation', 'Catégorie']);
      expect(t.lignes[1], ['Gélule', 'Antibiotiques']);
    });
  });

  group('Lecture Excel', () {
    test('lit les feuilles non vides, nombres et codes-barres', () {
      final classeur = Excel.createExcel();
      final feuille = classeur['Produits'];
      feuille.appendRow([
        TextCellValue('Désignation'),
        TextCellValue('Code barre'),
        TextCellValue('PV boîte'),
        TextCellValue('Cond.'),
      ]);
      feuille.appendRow([
        TextCellValue('Paracétamol 500'),
        DoubleCellValue(6001234567890),
        DoubleCellValue(3.5),
        IntCellValue(30),
      ]);
      final tableaux = lireExcel(Uint8List.fromList(classeur.encode()!));
      final t = tableaux.singleWhere((t) => t.nom == 'Produits');
      expect(t.lignes[1], ['Paracétamol 500', '6001234567890', '3.5', '30']);
    });

    test('un ancien .xls est refusé clairement', () {
      expect(
        () => lireFichier('stock.xls', Uint8List(0)),
        throwsA(isA<FormatNonSupporteException>()),
      );
    });
  });

  test('devine la correspondance d\'après les en-têtes', () {
    final c = devinerCorrespondance([
      'Code produit',
      'Libellé',
      'Famille',
      'Forme',
      'Dosage',
      'Code barre',
      'Prix d\'achat',
      'PV boîte',
      'Prix détail',
      'Qté par boîte',
      'Stock',
    ]);
    expect(c[ChampImport.reference], 0);
    expect(c[ChampImport.designation], 1);
    expect(c[ChampImport.categorie], 2);
    expect(c[ChampImport.forme], 3);
    expect(c[ChampImport.dosage], 4);
    expect(c[ChampImport.codeBarre], 5);
    expect(c[ChampImport.prixBoite], 7); // pas le prix d'achat
    expect(c[ChampImport.prixUnite], 8);
    expect(c[ChampImport.unitesParBoite], 9);
    expect(c.values, isNot(contains(10))); // le stock ne s'importe pas
  });

  test('lecture des quantités de conditionnement', () {
    expect(lireEntier('30'), 30);
    expect(lireEntier('B/30'), 30);
    expect(lireEntier('3x10'), 30);
    expect(lireEntier('3 × 10 cp'), 30);
    expect(lireEntier('boîte de 20'), 20);
    expect(lireEntier(''), isNull);
    expect(lireEntier('aucun'), isNull);
  });

  group('Analyse', () {
    const tableau = TableauImporte(
      nom: 'test',
      lignes: [
        ['Ref', 'Désignation', 'Prix', 'Cond', 'Ordonnance', 'Devise'],
        ['P001', 'Paracétamol', '3,50', '3x10', 'non', ''],
        ['P002', '', '1,00', '', '', ''], // désignation vide
        ['P003', 'Amoxicilline', 'abc', '', 'oui', 'FC'], // prix invalide
        ['', '', '', '', '', ''], // ligne vide ignorée
        ['P004', 'Sirop toux', '2800 FC', '1', 'oui', ''],
      ],
    );
    const correspondance = {
      ChampImport.reference: 0,
      ChampImport.designation: 1,
      ChampImport.prixBoite: 2,
      ChampImport.unitesParBoite: 3,
      ChampImport.surOrdonnance: 4,
      ChampImport.devise: 5,
    };

    test('produits valides et erreurs par ligne', () {
      final a = analyserImport(
        tableau,
        correspondance,
        premiereLigneEntetes: true,
        deviseParDefaut: Devise.usd,
      );
      expect(a.produits.map((p) => p.designation), [
        'Paracétamol',
        'Sirop toux',
      ]);
      final para = a.produits.first;
      expect(para.prixBoite, 350);
      expect(para.unitesParBoite, 30);
      expect(para.surOrdonnance, isFalse);
      expect(para.devise, Devise.usd);
      final sirop = a.produits.last;
      expect(sirop.devise, Devise.cdf); // détectée dans le prix
      expect(sirop.prixBoite, 280000);

      expect(a.erreurs.map((e) => (e.ligne, e.type)), [
        (3, TypeErreurImport.designationVide),
        (4, TypeErreurImport.nombreInvalide),
      ]);
    });

    test('la référence n\'est JAMAIS utilisée comme désignation', () {
      final a = analyserImport(
        tableau,
        correspondance,
        premiereLigneEntetes: true,
        deviseParDefaut: Devise.usd,
      );
      expect(a.produits.map((p) => p.designation), isNot(contains('P002')));
    });
  });

  group('Import en base', () {
    late AppDatabase db;
    setUp(() => db = ouvrirBaseDeTest());
    tearDown(() => db.close());

    List<ProduitImporte> lot(List<(String, String?, int?)> lignes) => [
      for (var i = 0; i < lignes.length; i++)
        ProduitImporte(
          ligne: i + 2,
          designation: lignes[i].$1,
          categorie: lignes[i].$2,
          prixBoite: lignes[i].$3,
          devise: Devise.usd,
        ),
    ];

    test('crée produits et catégories, ignore les doublons', () async {
      final r = await importerProduits(
        db,
        lot([
          ('Paracétamol', 'Antalgiques', 300),
          ('Ibuprofène', 'antalgiques', 400), // même catégorie
          ('PARACETAMOL', null, 999), // doublon dans le fichier
        ]),
        doublons: ModeDoublons.ignorer,
      );
      expect(r.crees, 2);
      expect(r.ignores, 1);
      expect(r.categoriesCreees, 1);
      expect(await db.categoriesDao.lister(), hasLength(1));
      final para = (await db.produitsDao.rechercher('paracetamol')).single;
      expect(para.prixVenteBoite, 300);
    });

    test('mise à jour : prix modifié tracé dans l\'audit', () async {
      await importerProduits(
        db,
        lot([('Paracétamol', null, 300)]),
        doublons: ModeDoublons.ignorer,
      );
      final r = await importerProduits(
        db,
        lot([('Paracétamol', null, 350)]),
        doublons: ModeDoublons.mettreAJour,
      );
      expect(r.misAJour, 1);
      final p = (await db.produitsDao.rechercher('paracetamol')).single;
      expect(p.prixVenteBoite, 350);
      final audit = (await db.journalAuditDao.rechercher())
          .where((e) => e.action == ActionsAudit.modificationPrix)
          .single;
      expect(jsonDecode(audit.ancienneValeur!)['prix_vente_boite'], 300);
      expect(jsonDecode(audit.nouvelleValeur!)['prix_vente_boite'], 350);
    });

    test(
      'mise à jour sans prix : la devise et les prix ne changent pas',
      () async {
        await importerProduits(db, [
          const ProduitImporte(
            ligne: 2,
            designation: 'Sirop',
            prixBoite: 280000,
            devise: Devise.cdf,
          ),
        ], doublons: ModeDoublons.ignorer);
        await importerProduits(db, [
          const ProduitImporte(
            ligne: 2,
            designation: 'Sirop',
            forme: 'Sirop',
            devise: Devise.usd,
          ),
        ], doublons: ModeDoublons.mettreAJour);
        final p = (await db.produitsDao.rechercher('sirop')).single;
        expect(p.devise, Devise.cdf);
        expect(p.prixVenteBoite, 280000);
        expect(p.forme, 'Sirop');
      },
    );
  });
}
