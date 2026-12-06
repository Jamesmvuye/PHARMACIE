import 'package:drift/drift.dart' hide isNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/products/domain/conditionnement.dart';

import '../database/outils_test_db.dart';

const _libelles = LibellesQuantite(
  boites: _boites,
  plaquettes: _plaquettes,
  rupture: 'Rupture',
);
String _boites(int n) => n == 1 ? '1 boîte' : '$n boîtes';
String _plaquettes(int n) => n == 1 ? '1 plaquette' : '$n plaquettes';

void main() {
  group('Décomposition boîtes / plaquettes / unités', () {
    test('sans plaquette : 67 comprimés en boîtes de 30', () {
      expect(
        decomposer(67, unitesParBoite: 30),
        const Decomposition(boites: 2, plaquettes: 0, unites: 7),
      );
    });

    test('avec plaquettes de 10 : 67 = 2 boîtes + 0 plaquette + 7', () {
      expect(
        decomposer(67, unitesParBoite: 30, unitesParPlaquette: 10),
        const Decomposition(boites: 2, plaquettes: 0, unites: 7),
      );
      expect(
        decomposer(85, unitesParBoite: 30, unitesParPlaquette: 10),
        const Decomposition(boites: 2, plaquettes: 2, unites: 5),
      );
    });

    test('produit à l\'unité (flacon) : tout en unités', () {
      expect(
        decomposer(5, unitesParBoite: 1),
        const Decomposition(boites: 0, plaquettes: 0, unites: 5),
      );
    });

    test('zéro ou négatif', () {
      expect(
        decomposer(0, unitesParBoite: 30),
        const Decomposition(boites: 0, plaquettes: 0, unites: 0),
      );
    });
  });

  group('Affichage', () {
    late AppDatabase db;
    setUp(() => db = ouvrirBaseDeTest());
    tearDown(() => db.close());

    Future<Produit> produit({
      required int parBoite,
      int? parPlaquette,
      String unite = 'comprimé',
    }) => db.produitsDao.ajouter(
      ProduitsCompanion.insert(
        designation: 'X',
        unitesParBoite: Value(parBoite),
        unitesParPlaquette: Value(parPlaquette),
        nomUnite: Value(unite),
      ),
    );

    test('« 2 boîtes + 7 comprimés »', () async {
      final p = await produit(parBoite: 30);
      expect(formaterQuantite(67, p, _libelles), '2 boîtes + 7 comprimés');
      expect(formaterQuantite(31, p, _libelles), '1 boîte + 1 comprimé');
      expect(formaterQuantite(60, p, _libelles), '2 boîtes');
      expect(formaterQuantite(0, p, _libelles), 'Rupture');
    });

    test('avec plaquettes', () async {
      final p = await produit(parBoite: 30, parPlaquette: 10);
      expect(
        formaterQuantite(85, p, _libelles),
        '2 boîtes + 2 plaquettes + 5 comprimés',
      );
    });

    test('unité au pluriel invariable et produit à l\'unité', () async {
      final p = await produit(parBoite: 1, unite: 'flacon');
      expect(formaterQuantite(5, p, _libelles), '5 flacons');
      expect(pluraliserUnite('gaz', 3), 'gaz');
    });
  });
}
