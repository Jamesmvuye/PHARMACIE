import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/licence/presentation/providers.dart';
import 'package:pharmagest/features/purchases/presentation/providers.dart';
import 'package:pharmagest/features/sales/data/caisse_service.dart';
import 'package:pharmagest/features/sales/data/cloture_service.dart';
import 'package:pharmagest/features/sales/data/dettes_service.dart';
import 'package:pharmagest/features/sales/data/impression.dart';
import 'package:pharmagest/features/sales/data/ventes_service.dart';

final caisseServiceProvider = Provider<CaisseService>(
  (ref) => CaisseService(ref.watch(appDatabaseProvider)),
);
final ventesServiceProvider = Provider<VentesService>(
  (ref) => VentesService(ref.watch(appDatabaseProvider)),
);
final dettesServiceProvider = Provider<DettesService>(
  (ref) => DettesService(ref.watch(appDatabaseProvider)),
);

/// Remplaçable dans les tests (fausse imprimante).
final impressionServiceProvider = Provider<ImpressionService>(
  (ref) => ImpressionService(ref.watch(appDatabaseProvider)),
);

/// Taux saisi AUJOURD'HUI (null : à demander avant la première vente).
final tauxDuJourProvider = FutureProvider.autoDispose<double?>(
  (ref) => ref.watch(caisseServiceProvider).tauxDuJour(),
);

final ventesDuJourProvider = FutureProvider.autoDispose
    .family<List<ResumeVente>, DateTime>(
      (ref, jour) => ref.watch(ventesServiceProvider).ventesDuJour(jour),
    );

final detailVenteProvider = FutureProvider.autoDispose
    .family<VenteDetaillee?, String>(
      (ref, id) => ref.watch(ventesServiceProvider).detail(id),
    );

final clientsProvider = FutureProvider.autoDispose<List<Client>>(
  (ref) => ref.watch(appDatabaseProvider).clientsDao.lister(),
);

final clientsDebiteursProvider =
    FutureProvider.autoDispose<List<ClientDebiteur>>(
      (ref) => ref.watch(dettesServiceProvider).clientsDebiteurs(),
    );

final historiqueClientProvider = FutureProvider.autoDispose
    .family<HistoriqueClient?, String>(
      (ref, id) => ref.watch(dettesServiceProvider).historique(id),
    );

final clotureServiceProvider = Provider<ClotureService>(
  (ref) => ClotureService(ref.watch(appDatabaseProvider)),
);

/// Ce que la caisse doit contenir depuis la dernière clôture.
final etatCaisseProvider = FutureProvider.autoDispose<EtatCaisse>(
  (ref) => ref.watch(clotureServiceProvider).etatActuel(),
);

final historiqueCloturesProvider =
    FutureProvider.autoDispose<List<(ClotureCaisse, String?)>>(
      (ref) => ref.watch(clotureServiceProvider).historique(),
    );

final configImprimanteProvider = FutureProvider.autoDispose<ConfigImprimante>(
  (ref) => ref.watch(impressionServiceProvider).config(),
);

/// Après une vente, une annulation ou un remboursement : stock, ventes,
/// dettes et historique ont changé.
void rafraichirVentes(WidgetRef ref) {
  ref.invalidate(ventesDuJourProvider);
  ref.invalidate(detailVenteProvider);
  ref.invalidate(clientsProvider);
  ref.invalidate(clientsDebiteursProvider);
  ref.invalidate(historiqueClientProvider);
  ref.invalidate(etatCaisseProvider);
  ref.invalidate(historiqueCloturesProvider);
  ref.invalidate(etatLicenceProvider); // compteur de la version gratuite
  rafraichirAchats(ref); // historique des mouvements + catalogue (stock)
}
