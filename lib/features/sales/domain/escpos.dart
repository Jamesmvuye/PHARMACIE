import 'package:pharmagest/core/utils/texte.dart';
import 'package:pharmagest/features/sales/domain/recu.dart';

/// Commandes ESC/POS (compatibles Epson, et la plupart des imprimantes
/// thermiques 58/80 mm vendues en RDC).
abstract final class EscPos {
  static const init = [0x1B, 0x40]; // ESC @
  static List<int> alignement(Alignement a) => [
    0x1B,
    0x61,
    switch (a) {
      Alignement.gauche => 0,
      Alignement.centre => 1,
      Alignement.droite => 2,
    },
  ];
  static List<int> gras(bool actif) => [0x1B, 0x45, actif ? 1 : 0]; // ESC E
  static List<int> taille({required bool double}) => [
    0x1D,
    0x21,
    double ? 0x11 : 0x00,
  ]; // GS !
  static List<int> avancer(int lignes) => [0x1B, 0x64, lignes]; // ESC d n
  static const couper = [0x1D, 0x56, 0x42, 0x00]; // GS V B 0 (coupe partielle)
  static const pageCode850 = [0x1B, 0x74, 0x02]; // ESC t 2 = PC850
}

/// Lettres accentuées françaises en page de code PC850.
const _cp850 = <String, int>{
  'Ç': 0x80,
  'ü': 0x81,
  'é': 0x82,
  'â': 0x83,
  'ä': 0x84,
  'à': 0x85,
  'ç': 0x87,
  'ê': 0x88,
  'ë': 0x89,
  'è': 0x8A,
  'ï': 0x8B,
  'î': 0x8C,
  'Ä': 0x8E,
  'É': 0x90,
  'ô': 0x93,
  'ö': 0x94,
  'û': 0x96,
  'ù': 0x97,
  'Ö': 0x99,
  'Ü': 0x9A,
  '«': 0xAE,
  '»': 0xAF,
  'À': 0xB7,
  'Â': 0xB6,
  'Ê': 0xD2,
  'Ë': 0xD3,
  'È': 0xD4,
  'Î': 0xD7,
  'Ï': 0xD8,
  'Ô': 0xE2,
  'Ù': 0xEB,
  'Û': 0xEA,
  '°': 0xF8,
};

/// Texte → octets. [accents] : page PC850 (si l'imprimante la gère) ;
/// sinon les accents sont retirés (« é » → « e »), ce qui marche partout.
List<int> encoderTexte(String texte, {required bool accents}) {
  final octets = <int>[];
  for (final rune in texte.runes) {
    final c = String.fromCharCode(rune);
    if (rune == 0x00A0 || rune == 0x202F) {
      octets.add(0x20); // espaces insécables des nombres français
    } else if (rune < 0x80) {
      octets.add(rune);
    } else if (accents && _cp850.containsKey(c)) {
      octets.add(_cp850[c]!);
    } else {
      final simple = _sansAccent(c);
      octets.addAll(simple.codeUnits.where((u) => u < 0x80));
      if (simple.codeUnits.every((u) => u >= 0x80)) octets.add(0x3F); // ?
    }
  }
  return octets;
}

String _sansAccent(String c) {
  final majuscule = c.toUpperCase() == c && c.toLowerCase() != c;
  final s = normaliserRecherche(c);
  if (s.isEmpty) {
    return switch (c) {
      '«' => '"',
      '»' => '"',
      '’' => "'",
      '…' => '...',
      '–' || '—' => '-',
      _ => '?',
    };
  }
  return majuscule ? s.toUpperCase() : s;
}

/// Le ticket complet en ESC/POS, prêt à envoyer (Bluetooth ou USB).
List<int> genererEscPos(
  List<LigneTicket> lignes, {
  required LargeurTicket largeur,
  bool accents = false,
}) {
  final n = largeur.colonnes;
  final octets = <int>[...EscPos.init];
  if (accents) octets.addAll(EscPos.pageCode850);
  for (final l in lignes) {
    if (l.estSeparateur) {
      octets
        ..addAll(EscPos.alignement(Alignement.gauche))
        ..addAll(encoderTexte('-' * n, accents: false))
        ..add(0x0A);
      continue;
    }
    octets
      ..addAll(EscPos.alignement(l.alignement))
      ..addAll(EscPos.gras(l.gras))
      ..addAll(EscPos.taille(double: l.grand))
      ..addAll(encoderTexte(l.texte, accents: accents))
      ..add(0x0A);
    if (l.grand) octets.addAll(EscPos.taille(double: false));
    if (l.gras) octets.addAll(EscPos.gras(false));
  }
  octets
    ..addAll(EscPos.alignement(Alignement.gauche))
    ..addAll(EscPos.avancer(4))
    ..addAll(EscPos.couper);
  return octets;
}
