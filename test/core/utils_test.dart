import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/enums.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/core/utils/texte.dart';

/// Espaces insécables (fines ou non) → espace simple, pour comparer.
String _espaces(String s) => s.replaceAll(RegExp('[  ]'), ' ');

void main() {
  group('Montants', () {
    test('affichage USD et CDF', () {
      expect(_espaces(formaterMontant(350, Devise.usd)), '3,50 \$');
      expect(_espaces(formaterMontant(280000, Devise.cdf)), '2 800 FC');
      expect(_espaces(formaterMontant(150050, Devise.cdf)), '1 500,50 FC');
      expect(_espaces(formaterMontant(0, Devise.usd)), '0,00 \$');
    });

    test('lecture de saisies variées', () {
      expect(parserMontant('3,50'), 350);
      expect(parserMontant('3.5'), 350);
      expect(parserMontant('1 200,50'), 120050);
      expect(parserMontant('1.200,50'), 120050);
      expect(parserMontant('1,200.50'), 120050);
      expect(parserMontant('1.200.000'), 120000000);
      expect(parserMontant('\$4.25'), 425);
      expect(parserMontant('2800 FC'), 280000);
      expect(parserMontant(''), isNull);
      expect(parserMontant('abc'), isNull);
      expect(parserMontant('-3'), isNull);
    });

    test('aller-retour saisie', () {
      expect(montantPourSaisie(350), '3,50');
      expect(montantPourSaisie(280000), '2800');
      expect(parserMontant(montantPourSaisie(12345)), 12345);
    });
  });

  test('normalisation pour la recherche', () {
    expect(
      normaliserRecherche('  Paracétamol   500 MG '),
      'paracetamol 500 mg',
    );
    expect(normaliserRecherche('Œstrogène'), 'oestrogene');
    expect(normaliserRecherche('Gélule à libération'), 'gelule a liberation');
  });
}
