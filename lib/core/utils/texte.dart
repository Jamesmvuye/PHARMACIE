const Map<String, String> _sansAccent = {
  'à': 'a',
  'á': 'a',
  'â': 'a',
  'ä': 'a',
  'ã': 'a',
  'å': 'a',
  'ç': 'c',
  'è': 'e',
  'é': 'e',
  'ê': 'e',
  'ë': 'e',
  'ì': 'i',
  'í': 'i',
  'î': 'i',
  'ï': 'i',
  'ñ': 'n',
  'ò': 'o',
  'ó': 'o',
  'ô': 'o',
  'ö': 'o',
  'õ': 'o',
  'ù': 'u',
  'ú': 'u',
  'û': 'u',
  'ü': 'u',
  'ý': 'y',
  'ÿ': 'y',
  'œ': 'oe',
  'æ': 'ae',
};

/// Texte comparable pour la recherche : minuscules, sans accents,
/// espaces multiples réduits. « Paracétamol  500 » → « paracetamol 500 ».
String normaliserRecherche(String texte) {
  final minuscules = texte.toLowerCase();
  final tampon = StringBuffer();
  for (final rune in minuscules.runes) {
    final c = String.fromCharCode(rune);
    tampon.write(_sansAccent[c] ?? c);
  }
  return tampon.toString().trim().replaceAll(RegExp(r'\s+'), ' ');
}
