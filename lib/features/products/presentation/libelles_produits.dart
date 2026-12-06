import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/products/data/catalogue_service.dart';
import 'package:pharmagest/features/products/data/import_produits.dart';
import 'package:pharmagest/features/products/domain/conditionnement.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

String _deux(int n) => n.toString().padLeft(2, '0');

/// Date courte jj/mm/aaaa.
String formaterDate(DateTime d) =>
    '${_deux(d.day)}/${_deux(d.month)}/${d.year}';

/// Libellés traduits du module Produits.
extension LibellesProduits on AppLocalizations {
  LibellesQuantite get libellesQuantite => LibellesQuantite(
    boites: quantiteBoites,
    plaquettes: quantitePlaquettes,
    rupture: stockRupture,
  );

  /// « 2 boîtes + 7 comprimés »
  String quantite(int unites, Produit p) =>
      formaterQuantite(unites, p, libellesQuantite);

  /// Prix de vente affichés, un par mode de vente : « 3,50 $ / boîte ».
  List<String> prixDeVente(Produit p) => [
    if (p.prixVenteBoite > 0)
      p.unitesParBoite > 1
          ? prixParBoite(formaterMontant(p.prixVenteBoite, p.devise))
          : prixParUnite(
              formaterMontant(p.prixVenteBoite, p.devise),
              p.nomUnite,
            ),
    if (p.unitesParPlaquette != null && p.prixVentePlaquette != null)
      prixParPlaquette(formaterMontant(p.prixVentePlaquette!, p.devise)),
    if (p.prixVenteUnite != null && p.unitesParBoite > 1)
      prixParUnite(formaterMontant(p.prixVenteUnite!, p.devise), p.nomUnite),
  ];

  String uniteDeVente(UniteVente u) => switch (u) {
    UniteVente.boite => uniteBoite,
    UniteVente.plaquette => unitePlaquette,
    UniteVente.detail => uniteDetail,
  };

  String motifProduit(MotifProduit m) => switch (m) {
    MotifProduit.designationVide => erreurDesignationVide,
    MotifProduit.codeBarreDejaUtilise => erreurCodeBarreDejaUtilise,
    MotifProduit.conditionnementIncoherent => erreurConditionnement,
    MotifProduit.nomCategorieVide => erreurNomCategorieVide,
    MotifProduit.categorieExisteDeja => erreurCategorieExiste,
  };

  String champImport(ChampImport c) => switch (c) {
    ChampImport.designation => ciDesignation,
    ChampImport.categorie => ciCategorie,
    ChampImport.forme => ciForme,
    ChampImport.dosage => ciDosage,
    ChampImport.reference => ciReference,
    ChampImport.codeBarre => ciCodeBarre,
    ChampImport.surOrdonnance => ciSurOrdonnance,
    ChampImport.nomUnite => ciNomUnite,
    ChampImport.unitesParBoite => ciUnitesParBoite,
    ChampImport.unitesParPlaquette => ciUnitesParPlaquette,
    ChampImport.prixBoite => ciPrixBoite,
    ChampImport.prixPlaquette => ciPrixPlaquette,
    ChampImport.prixUnite => ciPrixUnite,
    ChampImport.devise => ciDevise,
    ChampImport.seuil => ciSeuil,
  };

  String erreurImport(ErreurImport e) =>
      importLigneErreur(e.ligne, switch (e.type) {
        TypeErreurImport.designationVide => erreurImportDesignationVide,
        TypeErreurImport.nombreInvalide => erreurImportNombre(
          e.valeur,
          e.champ == null ? '' : champImport(e.champ!),
        ),
        TypeErreurImport.conditionnementIncoherent =>
          erreurImportConditionnement(e.valeur),
      });
}
