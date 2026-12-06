import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/finance/data/finance_service.dart';
import 'package:pharmagest/features/finance/domain/rapport_financier.dart';

final financeServiceProvider = Provider<FinanceService>(
  (ref) => FinanceService(ref.watch(appDatabaseProvider)),
);

typedef DemandeRapport = ({PeriodeRapport periode, DateTime date});

/// Recalculé à chaque ouverture de l'écran (autoDispose) et après chaque
/// ajout/suppression de charge (invalidate).
final rapportFinancierProvider = FutureProvider.autoDispose
    .family<RapportFinancier, DemandeRapport>(
      (ref, d) => ref.watch(financeServiceProvider).rapport(d.periode, d.date),
    );

final chargesPeriodeProvider = FutureProvider.autoDispose
    .family<List<Charge>, DemandeRapport>((ref, d) {
      final (debut, fin) = bornesPeriode(d.periode, d.date);
      return ref.watch(financeServiceProvider).charges(debut, fin);
    });

/// Enregistre un fichier exporté (PDF, Excel) là où l'utilisateur le
/// choisit. Renvoie false s'il annule. Remplacé dans les tests.
typedef EnregistrerFichier = Future<bool> Function(
  String nom,
  Uint8List octets,
  String typeMime,
);

final enregistrerFichierProvider = Provider<EnregistrerFichier>(
  (ref) =>
      (nom, octets, typeMime) async =>
          await FilePicker.saveFile(
            fileName: nom,
            bytes: octets,
            mimeType: typeMime,
          ) !=
          null,
);
