import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Hachage des codes PIN (PBKDF2-HMAC-SHA256 avec sel aléatoire).
///
/// Le PIN n'est jamais stocké en clair. Format stocké :
/// `pbkdf2_sha256$<itérations>$<sel base64>$<hash base64>`.
///
/// Limite : un PIN de 4 à 6 chiffres reste devinable si quelqu'un vole le
/// fichier de la base ; le hachage protège contre la lecture directe et
/// ralentit les essais. Ne pas réutiliser ce PIN ailleurs.
class PinHasher {
  const PinHasher._();

  /// Assez lent pour freiner les essais, assez rapide pour un téléphone
  /// d'entrée de gamme (quelques centaines de ms au maximum).
  static const int iterationsParDefaut = 10000;
  static final Random _rng = Random.secure();
  static final RegExp _format = RegExp(r'^\d{4,6}$');

  static void validerFormat(String pin) {
    if (!_format.hasMatch(pin)) {
      throw ArgumentError('Le code PIN doit contenir 4 à 6 chiffres.');
    }
  }

  static String hacher(String pin, {int iterations = iterationsParDefaut}) {
    validerFormat(pin);
    final sel = List<int>.generate(16, (_) => _rng.nextInt(256));
    final hash = _pbkdf2(pin, sel, iterations);
    return 'pbkdf2_sha256\$$iterations\$${base64Encode(sel)}\$${base64Encode(hash)}';
  }

  static bool verifier(String pin, String stocke) {
    final parties = stocke.split(r'$');
    if (parties.length != 4 || parties[0] != 'pbkdf2_sha256') return false;
    final iterations = int.tryParse(parties[1]);
    if (iterations == null || iterations < 1) return false;
    final sel = base64Decode(parties[2]);
    final attendu = base64Decode(parties[3]);
    final calcule = _pbkdf2(pin, sel, iterations);
    return _egalEnTempsConstant(calcule, attendu);
  }

  static List<int> _pbkdf2(String pin, List<int> sel, int iterations) {
    final hmac = Hmac(sha256, utf8.encode(pin));
    var u = hmac.convert([...sel, 0, 0, 0, 1]).bytes;
    final resultat = List<int>.of(u);
    for (var i = 1; i < iterations; i++) {
      u = hmac.convert(u).bytes;
      for (var j = 0; j < resultat.length; j++) {
        resultat[j] ^= u[j];
      }
    }
    return resultat;
  }

  static bool _egalEnTempsConstant(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }
}
