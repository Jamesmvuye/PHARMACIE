import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';
import 'package:pharmagest/core/utils/dates.dart';

part 'stock_dao.g.dart';

/// Produit dont le stock est passé sous le seuil d'alerte.
class ProduitEnAlerte {
  const ProduitEnAlerte({required this.produit, required this.stockUnites});
  final Produit produit;
  final int stockUnites;
}

/// Seuil d'alerte en unités de base. Le seuil est saisi dans l'unité de
/// vente du produit (3 boîtes, 3 plaquettes ou 3 unités).
int seuilEnUnites(Produit p) =>
    p.seuilAlerteStock *
    switch (p.uniteVente) {
      UniteVente.boite => p.unitesParBoite,
      UniteVente.plaquette => p.unitesParPlaquette ?? 1,
      UniteVente.detail => 1,
    };

/// Stock bas : stock disponible inférieur ou égal au seuil.
bool estStockBas(Produit p, int stockUnites) => stockUnites <= seuilEnUnites(p);

/// LA règle du stock, en un seul endroit.
///
/// Le stock n'est JAMAIS saisi : c'est la somme de `quantite_restante_unites`
/// des lots non supprimés et non expirés. Un lot est utilisable jusqu'à la
/// fin du jour de sa date d'expiration.
@DriftAccessor(tables: [Lots, Produits])
class StockDao extends DatabaseAccessor<AppDatabase> with _$StockDaoMixin {
  StockDao(super.attachedDatabase);

  /// Condition « ce lot compte dans le stock » à la date [aLaDate].
  Expression<bool> lotCompteDansStock($LotsTable l, DateTime aLaDate) =>
      l.deleted.equals(false) &
      l.dateExpiration.isBiggerOrEqualValue(debutDuJour(aLaDate));

  JoinedSelectStatement<$LotsTable, Lot> _requeteStock(
    String produitId,
    DateTime aLaDate,
    Expression<int> somme,
  ) {
    return selectOnly(lots)
      ..addColumns([somme])
      ..where(
        lots.produitId.equals(produitId) & lotCompteDansStock(lots, aLaDate),
      );
  }

  /// Stock d'un produit, en unités de base.
  Future<int> stockProduit(String produitId, {DateTime? aLaDate}) async {
    final somme = lots.quantiteRestanteUnites.sum();
    final ligne = await _requeteStock(
      produitId,
      aLaDate ?? DateTime.now(),
      somme,
    ).getSingle();
    return ligne.read(somme) ?? 0;
  }

  /// Stock d'un produit, mis à jour automatiquement à chaque changement.
  Stream<int> surveillerStockProduit(String produitId) {
    final somme = lots.quantiteRestanteUnites.sum();
    return _requeteStock(
      produitId,
      DateTime.now(),
      somme,
    ).watchSingle().map((l) => l.read(somme) ?? 0);
  }

  /// Stock de tous les produits ayant au moins un lot utilisable.
  /// Un produit absent de la table a un stock de 0.
  Future<Map<String, int>> stocksParProduit({DateTime? aLaDate}) async {
    final somme = lots.quantiteRestanteUnites.sum();
    final requete = selectOnly(lots)
      ..addColumns([lots.produitId, somme])
      ..where(lotCompteDansStock(lots, aLaDate ?? DateTime.now()))
      ..groupBy([lots.produitId]);
    final lignes = await requete.get();
    return {
      for (final l in lignes) l.read(lots.produitId)!: l.read(somme) ?? 0,
    };
  }

  /// Date d'expiration du prochain lot utilisable (non vide) de chaque
  /// produit. Un produit sans lot utilisable est absent de la table.
  Future<Map<String, DateTime>> prochainesExpirations({
    DateTime? aLaDate,
  }) async {
    final premiere = lots.dateExpiration.min();
    final requete = selectOnly(lots)
      ..addColumns([lots.produitId, premiere])
      ..where(
        lotCompteDansStock(lots, aLaDate ?? DateTime.now()) &
            lots.quantiteRestanteUnites.isBiggerThanValue(0),
      )
      ..groupBy([lots.produitId]);
    final lignes = await requete.get();
    return {
      for (final l in lignes)
        if (l.read(premiere) != null)
          l.read(lots.produitId)!: l.read(premiere)!,
    };
  }

  /// Lots utilisables d'un produit, le plus proche de l'expiration d'abord
  /// (FEFO : premier expiré, premier sorti).
  Future<List<Lot>> lotsDisponibles(String produitId, {DateTime? aLaDate}) {
    return (select(lots)
          ..where(
            (l) =>
                l.produitId.equals(produitId) &
                lotCompteDansStock(l, aLaDate ?? DateTime.now()) &
                l.quantiteRestanteUnites.isBiggerThanValue(0),
          )
          ..orderBy([
            (l) => OrderingTerm.asc(l.dateExpiration),
            (l) => OrderingTerm.asc(l.createdAt),
          ]))
        .get();
  }

  /// Produits (non supprimés) dont le stock est inférieur ou égal au seuil.
  /// Le seuil est exprimé dans l'unité de vente du produit.
  Future<List<ProduitEnAlerte>> produitsSousSeuil({DateTime? aLaDate}) async {
    final stocks = await stocksParProduit(aLaDate: aLaDate);
    final tous = await (select(
      produits,
    )..where((p) => p.deleted.equals(false))).get();
    final resultat = <ProduitEnAlerte>[];
    for (final p in tous) {
      final stock = stocks[p.id] ?? 0;
      if (estStockBas(p, stock)) {
        resultat.add(ProduitEnAlerte(produit: p, stockUnites: stock));
      }
    }
    return resultat;
  }

  /// Unités restantes dans des lots EXPIRÉS (non supprimés), par produit :
  /// elles ne comptent plus dans le stock et ne peuvent pas être vendues.
  Future<Map<String, int>> unitesPerimeesParProduit({DateTime? aLaDate}) async {
    final somme = lots.quantiteRestanteUnites.sum();
    final requete = selectOnly(lots)
      ..addColumns([lots.produitId, somme])
      ..where(
        lots.deleted.equals(false) &
            lots.quantiteRestanteUnites.isBiggerThanValue(0) &
            lots.dateExpiration.isSmallerThanValue(
              debutDuJour(aLaDate ?? DateTime.now()),
            ),
      )
      ..groupBy([lots.produitId]);
    return {
      for (final l in await requete.get())
        l.read(lots.produitId)!: l.read(somme) ?? 0,
    };
  }

  /// Lots d'un produit qui ont encore des unités, expirés compris (affichés
  /// sur la fiche : les expirés y apparaissent bloqués). FEFO.
  Future<List<Lot>> lotsAvecReste(String produitId) {
    return (select(lots)
          ..where(
            (l) =>
                l.produitId.equals(produitId) &
                l.deleted.equals(false) &
                l.quantiteRestanteUnites.isBiggerThanValue(0),
          )
          ..orderBy([
            (l) => OrderingTerm.asc(l.dateExpiration),
            (l) => OrderingTerm.asc(l.createdAt),
          ]))
        .get();
  }
}
