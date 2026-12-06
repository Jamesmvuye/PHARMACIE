import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/products/presentation/providers.dart';
import 'package:pharmagest/features/purchases/data/achats_service.dart';
import 'package:pharmagest/features/purchases/data/historique_service.dart';

final achatsServiceProvider = Provider<AchatsService>(
  (ref) => AchatsService(ref.watch(appDatabaseProvider)),
);

final historiqueServiceProvider = Provider<HistoriqueService>(
  (ref) => HistoriqueService(ref.watch(appDatabaseProvider)),
);

final historiqueProvider = FutureProvider.autoDispose
    .family<List<Mouvement>, FiltreMouvements>(
      (ref, filtre) =>
          ref.watch(historiqueServiceProvider).lister(filtre: filtre),
    );

final detailLotProvider = FutureProvider.autoDispose.family<DetailLot?, String>(
  (ref, id) => ref.watch(historiqueServiceProvider).detailLot(id),
);

final fournisseursProvider = FutureProvider.autoDispose<List<Fournisseur>>(
  (ref) => ref.watch(appDatabaseProvider).fournisseursDao.lister(),
);

/// Après un achat ou un retrait de lot : le stock a changé partout.
void rafraichirAchats(WidgetRef ref) {
  ref.invalidate(historiqueProvider);
  ref.invalidate(detailLotProvider);
  ref.invalidate(fournisseursProvider);
  rafraichirCatalogue(ref);
}
