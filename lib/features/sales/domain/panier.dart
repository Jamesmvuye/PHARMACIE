import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/products/domain/conditionnement.dart';

/// Modes proposés à la caisse : boîte toujours ; plaquette si le produit a
/// des plaquettes ; détail si la boîte contient plusieurs unités.
List<UniteVente> modesCaisse(Produit p) => [
  UniteVente.boite,
  if (p.unitesParPlaquette != null) UniteVente.plaquette,
  if (p.unitesParBoite > 1) UniteVente.detail,
];

/// Prix de vente du catalogue pour [mode], en centimes de `p.devise`
/// (null = non renseigné).
int? prixCatalogue(Produit p, UniteVente mode) {
  final prix = switch (mode) {
    UniteVente.boite => p.prixVenteBoite,
    UniteVente.plaquette => p.prixVentePlaquette,
    UniteVente.detail => p.prixVenteUnite,
  };
  return prix == null || prix <= 0 ? null : prix;
}

/// Mode proposé quand on ajoute le produit au panier.
UniteVente modeParDefaut(Produit p) {
  final modes = modesCaisse(p);
  return modes.contains(p.uniteVente) ? p.uniteVente : modes.first;
}

/// Une ligne du panier (pas encore en base).
class LignePanier {
  const LignePanier({
    required this.produit,
    required this.mode,
    required this.quantite,
    required this.prixUnitaire,
    required this.devisePrix,
    this.prixModifie = false,
  });

  /// Nouvelle ligne au prix du catalogue.
  factory LignePanier.pour(Produit p, {UniteVente? mode, int quantite = 1}) {
    final m = mode ?? modeParDefaut(p);
    return LignePanier(
      produit: p,
      mode: m,
      quantite: quantite,
      prixUnitaire: prixCatalogue(p, m) ?? 0,
      devisePrix: p.devise,
    );
  }

  final Produit produit;
  final UniteVente mode;

  /// Nombre de boîtes, de plaquettes ou d'unités selon [mode].
  final int quantite;

  /// Prix d'une boîte / plaquette / unité, en centimes de [devisePrix].
  final int prixUnitaire;
  final Devise devisePrix;

  /// Prix changé à la caisse (permission `modifierPrixVente`).
  final bool prixModifie;

  int get unitesParMode => unitesPour(produit, mode) ?? 1;
  int get quantiteUnites => quantite * unitesParMode;
  bool get sansPrix => prixUnitaire <= 0;

  /// Prix unitaire dans la devise [d] (même arrondi que la vente en base).
  int prixDans(Devise d, double taux) =>
      convertir(prixUnitaire, devisePrix, d, taux);

  int totalDans(Devise d, double taux) => quantite * prixDans(d, taux);

  /// Changer de mode remet le prix du catalogue.
  LignePanier avecMode(UniteVente m) =>
      LignePanier.pour(produit, mode: m, quantite: quantite);

  LignePanier avecQuantite(int q) => LignePanier(
    produit: produit,
    mode: mode,
    quantite: q,
    prixUnitaire: prixUnitaire,
    devisePrix: devisePrix,
    prixModifie: prixModifie,
  );

  LignePanier avecPrix(int prix) => LignePanier(
    produit: produit,
    mode: mode,
    quantite: quantite,
    prixUnitaire: prix,
    devisePrix: devisePrix,
    prixModifie: prix != (prixCatalogue(produit, mode) ?? 0),
  );
}

/// Totaux du panier dans les deux monnaies, au taux du jour.
({int usd, int cdf}) totauxPanier(List<LignePanier> lignes, double taux) => (
  usd: lignes.fold(0, (s, l) => s + l.totalDans(Devise.usd, taux)),
  cdf: lignes.fold(0, (s, l) => s + l.totalDans(Devise.cdf, taux)),
);

/// Unités demandées par produit dans tout le panier (un produit peut être
/// sur deux lignes : boîte + détail).
Map<String, int> unitesParProduit(List<LignePanier> lignes) {
  final m = <String, int>{};
  for (final l in lignes) {
    m[l.produit.id] = (m[l.produit.id] ?? 0) + l.quantiteUnites;
  }
  return m;
}

bool contientOrdonnance(List<LignePanier> lignes) =>
    lignes.any((l) => l.produit.surOrdonnance);
