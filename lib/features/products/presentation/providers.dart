import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/alerts/presentation/providers.dart';
import 'package:pharmagest/features/products/data/catalogue_service.dart';

final catalogueServiceProvider = Provider<CatalogueService>(
  (ref) => CatalogueService(ref.watch(appDatabaseProvider)),
);

/// Taille d'une page des listes longues (appareils modestes : on ne
/// charge et ne construit que ce qui est affiché).
const taillePageListe = 50;

/// [limite] : nombre de produits chargés (pages de [taillePageListe]).
typedef FiltreCatalogue = ({String recherche, String? categorieId, int limite});

/// Liste des produits filtrée, paginée. Après une modification :
/// `ref.invalidate(catalogueProvider)`.
final catalogueProvider = FutureProvider.autoDispose
    .family<List<LigneCatalogue>, FiltreCatalogue>(
      (ref, filtre) => ref
          .watch(catalogueServiceProvider)
          .lister(
            recherche: filtre.recherche,
            categorieId: filtre.categorieId,
            // Une ligne de plus : sait s'il reste une page à charger.
            limite: filtre.limite + 1,
          ),
    );

final categoriesProvider = FutureProvider.autoDispose<List<Categorie>>(
  (ref) => ref.watch(appDatabaseProvider).categoriesDao.lister(),
);

/// Recharge tout ce qui affiche des produits ou des catégories, et les
/// ALERTES (péremption, stock bas). Appelé après chaque modification de
/// produit et, via `rafraichirAchats` / `rafraichirVentes`, après chaque
/// achat, vente, annulation, remboursement ou retrait de lot.
void rafraichirCatalogue(WidgetRef ref) {
  ref.invalidate(catalogueProvider);
  ref.invalidate(categoriesProvider);
  ref.invalidate(alertesProvider);
  ref.invalidate(requisitionProvider);
}
