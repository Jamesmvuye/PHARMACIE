import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/alerts/domain/requisition.dart';
import 'package:pharmagest/features/products/domain/conditionnement.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

extension LibellesAlertes on AppLocalizations {
  /// Quantité à commander dans l'unité de vente : « 5 boîtes »,
  /// « 2 plaquettes », « 12 flacons ».
  String quantiteCommande(int n, Produit p) => switch (p.uniteVente) {
    UniteVente.boite when p.unitesParBoite > 1 => requisitionBoites(n),
    UniteVente.plaquette when p.unitesParPlaquette != null =>
      requisitionPlaquettes(n),
    _ => '$n ${pluraliserUnite(p.nomUnite, n)}',
  };

  LibellesRequisition get libellesRequisition => LibellesRequisition(
    titre: requisitionTitre,
    date: requisitionDate,
    fournisseur: requisitionFournisseur,
    sansFournisseur: requisitionSansFournisseur,
    quantite: (l) => quantiteCommande(l.quantite, l.produit),
    stock: (l) => requisitionStock(quantite(l.stockUnites, l.produit)),
    total: requisitionTotal,
  );
}
