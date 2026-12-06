import 'dart:convert';

import 'package:cryptography/cryptography.dart';

/// Clé PUBLIQUE de vérification des licences (Ed25519, 32 octets en
/// base64), injectée à la compilation :
///   --dart-define=LICENCE_CLE_PUBLIQUE=…
/// La clé PRIVÉE ne quitte jamais le serveur (fonction `activer-licence`).
/// Sans clé publique, aucune licence n'est reconnue (version gratuite).
const clePubliqueLicenceConfig = String.fromEnvironment('LICENCE_CLE_PUBLIQUE');

/// Format d'une clé vendue : `PHG-XXXX-XXXX-XXXX` (sans 0/O ni 1/I).
const alphabetCleLicence = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
final _formatCle = RegExp(
  r'^PHG-[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}-[A-HJ-NP-Z2-9]{4}$',
);

/// « phg abcd efgh jkmn » → « PHG-ABCD-EFGH-JKMN » ; null si invalide.
String? normaliserCleLicence(String saisie) {
  final brut = saisie.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
  if (brut.length != 15 || !brut.startsWith('PHG')) return null;
  final cle =
      'PHG-${brut.substring(3, 7)}-${brut.substring(7, 11)}-'
      '${brut.substring(11)}';
  return _formatCle.hasMatch(cle) ? cle : null;
}

/// Contenu d'un jeton de licence SIGNÉ par le serveur : la clé, la
/// pharmacie à laquelle elle est liée, l'émission et l'échéance éventuelle.
class JetonLicence {
  const JetonLicence({
    required this.cle,
    required this.pharmacieId,
    required this.emiseLe,
    this.expireLe,
  });

  final String cle;
  final String pharmacieId;
  final DateTime emiseLe;

  /// null : licence sans échéance.
  final DateTime? expireLe;

  Map<String, Object?> versJson() => {
    'v': 1,
    'cle': cle,
    'pharmacie': pharmacieId,
    'emise': emiseLe.toUtc().toIso8601String(),
    'expire': expireLe?.toUtc().toIso8601String(),
  };

  static JetonLicence? depuisJson(Map<String, Object?> j) {
    if (j['v'] != 1) return null;
    final cle = j['cle'];
    final pharmacie = j['pharmacie'];
    final emise = DateTime.tryParse('${j['emise']}');
    if (cle is! String || pharmacie is! String || emise == null) return null;
    final expire = j['expire'];
    return JetonLicence(
      cle: cle,
      pharmacieId: pharmacie,
      emiseLe: emise,
      expireLe: expire is String ? DateTime.tryParse(expire) : null,
    );
  }
}

String _b64(List<int> octets) => base64Url.encode(octets).replaceAll('=', '');
List<int> _deB64(String s) => base64Url.decode(base64Url.normalize(s));

/// Jeton = base64url(JSON) « . » base64url(signature Ed25519 du JSON).
String assemblerJeton(List<int> contenu, List<int> signature) =>
    '${_b64(contenu)}.${_b64(signature)}';

/// Vérifie HORS LIGNE qu'un jeton a été signé par le serveur et qu'il
/// appartient à cette pharmacie. Modifier la base à la main ne suffit donc
/// pas à activer une licence.
class VerificateurLicence {
  VerificateurLicence(this.clePublique);

  factory VerificateurLicence.depuisConfig() => VerificateurLicence(
    clePubliqueLicenceConfig.isEmpty
        ? null
        : base64.decode(clePubliqueLicenceConfig),
  );

  /// 32 octets ; null : vérification impossible (aucune licence valable).
  final List<int>? clePublique;

  bool get disponible => clePublique != null;

  /// Le contenu du jeton s'il est authentique, lié à [pharmacieId] et non
  /// échu à [maintenant] ; sinon null.
  Future<JetonLicence?> verifier(
    String jeton, {
    required String pharmacieId,
    DateTime? maintenant,
  }) async {
    final cle = clePublique;
    if (cle == null) return null;
    final parties = jeton.split('.');
    if (parties.length != 2) return null;
    try {
      final contenu = _deB64(parties[0]);
      final signature = _deB64(parties[1]);
      final authentique = await Ed25519().verify(
        contenu,
        signature: Signature(
          signature,
          publicKey: SimplePublicKey(cle, type: KeyPairType.ed25519),
        ),
      );
      if (!authentique) return null;
      final j = JetonLicence.depuisJson(
        jsonDecode(utf8.decode(contenu)) as Map<String, Object?>,
      );
      if (j == null || j.pharmacieId != pharmacieId) return null;
      final expire = j.expireLe;
      if (expire != null && expire.isBefore(maintenant ?? DateTime.now())) {
        return null;
      }
      return j;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
