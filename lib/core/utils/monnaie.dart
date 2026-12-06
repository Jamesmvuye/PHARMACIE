import 'package:intl/intl.dart';
import 'package:pharmagest/core/database/enums.dart';

/// Affiche un montant stocké en centimes : 350 USD → « 3,50 $ »,
/// 280000 CDF → « 2 800 FC ». Les francs sans centimes s'affichent sans
/// décimales.
String formaterMontant(int centimes, Devise devise) {
  final decimales = devise == Devise.usd || centimes % 100 != 0 ? 2 : 0;
  final format = NumberFormat.decimalPatternDigits(
    locale: 'fr',
    decimalDigits: decimales,
  );
  final texte = format.format(centimes / 100);
  return devise == Devise.usd ? '$texte \$' : '$texte FC';
}

/// Écart signé : « +1,50 $ » (excédent), « -2 000 FC » (manquant), « 0,00 $ ».
String formaterEcart(int centimes, Devise devise) => centimes > 0
    ? '+${formaterMontant(centimes, devise)}'
    : formaterMontant(centimes, devise);

/// Convertit un montant (centimes) de [de] vers [vers] au [taux]
/// (CDF pour 1 USD). Arrondis : au cent près pour l'USD, au franc entier
/// pour le CDF (pas de pièces de centimes en circulation).
int convertir(int centimes, Devise de, Devise vers, double taux) {
  if (de == vers) return centimes;
  if (taux <= 0) throw ArgumentError('Taux invalide : $taux');
  if (vers == Devise.cdf) {
    return (centimes * taux / 100).round() * 100;
  }
  return (centimes / taux).round();
}

/// « 1 $ = 2 800 FC »
String formaterTaux(double taux) {
  final f = NumberFormat.decimalPatternDigits(
    locale: 'fr',
    decimalDigits: taux == taux.roundToDouble() ? 0 : 2,
  );
  return '1 \$ = ${f.format(taux)} FC';
}

/// Montant en centimes → texte éditable (« 3,50 », « 2800 »), sans symbole.
String montantPourSaisie(int centimes) {
  final entier = centimes ~/ 100;
  final reste = (centimes % 100).abs();
  return reste == 0 ? '$entier' : '$entier,${reste.toString().padLeft(2, '0')}';
}

/// Lit un montant saisi ou importé et le convertit en centimes.
/// Accepte « 3,50 », « 3.50 », « 1 200,50 », « 1.200,50 », « 1,200.50 »,
/// « $3.50 », « 2800 FC ». Renvoie null si illisible ou négatif.
int? parserMontant(String texte) {
  var t = texte.replaceAll(RegExp(r'[^0-9,.\-]'), '');
  if (t.isEmpty || t.contains('-')) return null;
  final virgule = t.lastIndexOf(',');
  final point = t.lastIndexOf('.');
  if (virgule >= 0 && point >= 0) {
    // Le dernier séparateur rencontré est le séparateur décimal.
    final decimal = virgule > point ? ',' : '.';
    final milliers = decimal == ',' ? '.' : ',';
    t = t.replaceAll(milliers, '').replaceAll(decimal, '.');
  } else if (virgule >= 0) {
    t = t.replaceAll(',', '.');
  }
  // Plusieurs points restants (« 1.200.000 ») = séparateurs de milliers.
  if ('.'.allMatches(t).length > 1) t = t.replaceAll('.', '');
  final valeur = double.tryParse(t);
  if (valeur == null) return null;
  return (valeur * 100).round();
}
