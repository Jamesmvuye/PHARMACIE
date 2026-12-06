import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/inventory/data/inventaire_service.dart';

final inventaireServiceProvider = Provider<InventaireService>(
  (ref) => InventaireService(ref.watch(appDatabaseProvider)),
);

/// Inventaire journalier d'un jour (début du jour).
final inventaireJournalierProvider = FutureProvider.autoDispose
    .family<InventaireJournalier, DateTime>(
      (ref, jour) => ref.watch(inventaireServiceProvider).journee(jour),
    );
