@TestOn('windows')
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/features/sales/data/impression.dart';

/// Vérifie l'appel réel au spouleur Windows (sans rien imprimer).
void main() {
  test('liste les imprimantes installées dans Windows', () async {
    final transport = transportParDefaut(TypeImprimante.windows)!;
    final liste = await transport.lister();
    // ignore: avoid_print
    print('Imprimantes : ${liste.map((i) => i.nom).join(' | ')}');
    expect(liste.every((i) => i.nom.isNotEmpty), isTrue);
    expect(typesDisponibles(), contains(TypeImprimante.windows));
  });
}
