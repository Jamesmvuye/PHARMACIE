// Outils de licence PharmaGest (à lancer sur le PC du vendeur, jamais
// livré dans l'application).
//
//   dart run tool/licence_cles.dart paire
//       Crée la paire de clés Ed25519 :
//       - LICENCE_CLE_PUBLIQUE (base64) → --dart-define à la compilation ;
//       - JWK privée → secret Supabase LICENCE_CLE_PRIVEE_JWK.
//       À faire UNE fois. Garder la clé privée secrète (gestionnaire de
//       mots de passe) : la perdre oblige à republier l'application.
//
//   dart run tool/licence_cles.dart cles 10
//       Génère 10 clés PHG-XXXX-XXXX-XXXX et les lignes SQL à exécuter
//       dans Supabase pour les enregistrer.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:cryptography/cryptography.dart';
import 'package:pharmagest/core/licence/jeton_licence.dart';

String _b64Url(List<int> o) => base64Url.encode(o).replaceAll('=', '');

Future<void> main(List<String> args) async {
  switch (args) {
    case ['paire']:
      final paire = await Ed25519().newKeyPair();
      final prive = await paire.extractPrivateKeyBytes();
      final public = (await paire.extractPublicKey()).bytes;
      stdout
        ..writeln('LICENCE_CLE_PUBLIQUE=${base64.encode(public)}')
        ..writeln()
        ..writeln('LICENCE_CLE_PRIVEE_JWK (secret Supabase, NE PAS PARTAGER) :')
        ..writeln(
          jsonEncode({
            'kty': 'OKP',
            'crv': 'Ed25519',
            'd': _b64Url(prive),
            'x': _b64Url(public),
          }),
        );
    case ['cles', final n] when int.tryParse(n) != null:
      final hasard = Random.secure();
      String bloc() => [
        for (var i = 0; i < 4; i++)
          alphabetCleLicence[hasard.nextInt(alphabetCleLicence.length)],
      ].join();
      final cles = [
        for (var i = 0; i < int.parse(n); i++)
          'PHG-${bloc()}-${bloc()}-${bloc()}',
      ];
      cles.forEach(stdout.writeln);
      stdout
        ..writeln()
        ..writeln('-- SQL (éditeur Supabase) :')
        ..writeln(
          'insert into public.licences (cle) values\n'
          '${cles.map((c) => "  ('$c')").join(',\n')};',
        );
    default:
      stderr.writeln(
        'Usage : dart run tool/licence_cles.dart paire | cles <n>',
      );
      exitCode = 64;
  }
}
