import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/stock_dao.dart';
import 'package:pharmagest/core/utils/texte.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';

/// Raison d'un refus d'enregistrement (traduite par l'interface).
enum MotifProduit {
  designationVide,
  codeBarreDejaUtilise,

  /// Les unités par boîte ne sont pas un multiple des unités par plaquette.
  conditionnementIncoherent,
  nomCategorieVide,
  categorieExisteDeja,
}

class ProduitInvalideException implements Exception {
  const ProduitInvalideException(this.motif);
  final MotifProduit motif;

  @override
  String toString() => 'ProduitInvalideException(${motif.name})';
}

/// Données saisies dans le formulaire produit. Seule la désignation est
/// obligatoire ; montants en centimes.
class FicheProduit {
  const FicheProduit({
    required this.designation,
    this.categorieId,
    this.forme,
    this.dosage,
    this.reference,
    this.codeBarre,
    this.surOrdonnance = false,
    this.nomUnite = 'unité',
    this.plaquettesParBoite,
    this.unitesParPlaquetteOuBoite = 1,
    this.uniteVente = UniteVente.boite,
    this.devise = Devise.usd,
    this.prixVenteBoite = 0,
    this.prixVentePlaquette,
    this.prixVenteUnite,
    this.seuilAlerteStock = 3,
  });

  /// Pré-remplit le formulaire à partir d'un produit existant.
  factory FicheProduit.depuis(Produit p) {
    final avecPlaquettes = p.unitesParPlaquette != null;
    return FicheProduit(
      designation: p.designation,
      categorieId: p.categorieId,
      forme: p.forme,
      dosage: p.dosage,
      reference: p.reference,
      codeBarre: p.codeBarre,
      surOrdonnance: p.surOrdonnance,
      nomUnite: p.nomUnite,
      plaquettesParBoite: avecPlaquettes
          ? p.unitesParBoite ~/ p.unitesParPlaquette!
          : null,
      unitesParPlaquetteOuBoite: p.unitesParPlaquette ?? p.unitesParBoite,
      uniteVente: p.uniteVente,
      devise: p.devise,
      prixVenteBoite: p.prixVenteBoite,
      prixVentePlaquette: p.prixVentePlaquette,
      prixVenteUnite: p.prixVenteUnite,
      seuilAlerteStock: p.seuilAlerteStock,
    );
  }

  final String designation;
  final String? categorieId;
  final String? forme;
  final String? dosage;
  final String? reference;
  final String? codeBarre;
  final bool surOrdonnance;

  /// Nom de la plus petite unité (comprimé, flacon…).
  final String nomUnite;

  /// Plaquettes par boîte, null si le produit n'a pas de plaquettes.
  final int? plaquettesParBoite;

  /// Unités par plaquette (si plaquettes) ou unités par boîte (sinon).
  final int unitesParPlaquetteOuBoite;
  final UniteVente uniteVente;
  final Devise devise;
  final int prixVenteBoite;
  final int? prixVentePlaquette;
  final int? prixVenteUnite;
  final int seuilAlerteStock;

  int get unitesParBoite =>
      (plaquettesParBoite ?? 1) * unitesParPlaquetteOuBoite;
  int? get unitesParPlaquette =>
      plaquettesParBoite == null ? null : unitesParPlaquetteOuBoite;
}

/// Une ligne de la liste des produits.
class LigneCatalogue {
  const LigneCatalogue({
    required this.produit,
    required this.categorie,
    required this.stockUnites,
    required this.prochaineExpiration,
    this.unitesPerimees = 0,
  });

  final Produit produit;

  /// Nom de la catégorie (null si aucune ou supprimée).
  final String? categorie;
  final int stockUnites;

  /// Expiration du prochain lot VENDABLE (non vide, non expiré).
  final DateTime? prochaineExpiration;

  /// Unités restées dans des lots expirés (bloquées à la vente).
  final int unitesPerimees;

  /// Un lot vendable expire dans 3 mois ou moins.
  bool get expireBientot =>
      prochaineExpiration != null &&
      etatPeremption(prochaineExpiration!) == EtatPeremption.bientot;

  bool get aDesPerimes => unitesPerimees > 0;

  bool get stockBas => estStockBas(produit, stockUnites);
}

String? _nettoyer(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

/// Catalogue produits et catégories, avec validations métier.
/// Les modifications de prix sont tracées par `ProduitsDao.modifier`.
class CatalogueService {
  const CatalogueService(this.db);

  final AppDatabase db;

  /// Liste des produits avec stock et prochaine expiration, recherche
  /// rapide par désignation. [limite] : liste paginée (les [limite]
  /// premiers par ordre alphabétique ; null = tous).
  Future<List<LigneCatalogue>> lister({
    String recherche = '',
    String? categorieId,
    int? limite,
  }) async {
    final produits = await db.produitsDao.rechercher(
      recherche,
      categorieId: categorieId,
      limite: limite,
    );
    final categories = {
      for (final c in await db.categoriesDao.lister()) c.id: c.nom,
    };
    final stocks = await db.stockDao.stocksParProduit();
    final expirations = await db.stockDao.prochainesExpirations();
    final perimees = await db.stockDao.unitesPerimeesParProduit();
    return [
      for (final p in produits)
        LigneCatalogue(
          produit: p,
          categorie: categories[p.categorieId],
          stockUnites: stocks[p.id] ?? 0,
          prochaineExpiration: expirations[p.id],
          unitesPerimees: perimees[p.id] ?? 0,
        ),
    ];
  }

  /// Crée ([id] null) ou modifie un produit. Renvoie le produit enregistré.
  Future<Produit> enregistrer(FicheProduit fiche, {String? id}) async {
    final designation = fiche.designation.trim();
    if (designation.isEmpty) {
      throw const ProduitInvalideException(MotifProduit.designationVide);
    }
    if (fiche.unitesParPlaquetteOuBoite < 1 ||
        (fiche.plaquettesParBoite != null && fiche.plaquettesParBoite! < 1)) {
      throw const ProduitInvalideException(
        MotifProduit.conditionnementIncoherent,
      );
    }
    final codeBarre = _nettoyer(fiche.codeBarre);
    if (codeBarre != null) {
      final existant = await db.produitsDao.parCodeBarre(codeBarre);
      if (existant != null && existant.id != id) {
        throw const ProduitInvalideException(MotifProduit.codeBarreDejaUtilise);
      }
    }
    // Un mode de vente sans conditionnement correspondant est ramené à boîte.
    final uniteVente =
        fiche.uniteVente == UniteVente.plaquette &&
            fiche.unitesParPlaquette == null
        ? UniteVente.boite
        : fiche.uniteVente;

    final companion = ProduitsCompanion(
      designation: Value(designation),
      categorieId: Value(fiche.categorieId),
      forme: Value(_nettoyer(fiche.forme)),
      dosage: Value(_nettoyer(fiche.dosage)),
      reference: Value(_nettoyer(fiche.reference)),
      codeBarre: Value(codeBarre),
      surOrdonnance: Value(fiche.surOrdonnance),
      nomUnite: Value(_nettoyer(fiche.nomUnite) ?? 'unité'),
      unitesParBoite: Value(fiche.unitesParBoite),
      unitesParPlaquette: Value(fiche.unitesParPlaquette),
      uniteVente: Value(uniteVente),
      devise: Value(fiche.devise),
      prixVenteBoite: Value(fiche.prixVenteBoite),
      prixVentePlaquette: Value(
        fiche.unitesParPlaquette == null ? null : fiche.prixVentePlaquette,
      ),
      prixVenteUnite: Value(fiche.prixVenteUnite),
      seuilAlerteStock: Value(fiche.seuilAlerteStock),
    );

    if (id == null) return db.produitsDao.ajouter(companion);
    await db.produitsDao.modifier(id, companion);
    return (await db.produitsDao.parId(id))!;
  }

  Future<void> supprimerProduit(String id) => db.produitsDao.supprimer(id);

  // ─────────────────────────── Catégories ───────────────────────────

  Future<Categorie> ajouterCategorie(String nom) async {
    final propre = await _nomCategorieLibre(nom);
    return db.categoriesDao.ajouter(propre);
  }

  Future<void> renommerCategorie(String id, String nom) async {
    final propre = await _nomCategorieLibre(nom, sauf: id);
    await db.categoriesDao.renommer(id, propre);
  }

  /// Les produits de cette catégorie restent, sans catégorie affichée.
  Future<void> supprimerCategorie(String id) => db.categoriesDao.supprimer(id);

  /// Nombre de produits (non supprimés) par catégorie.
  Future<Map<String, int>> nombreProduitsParCategorie() async {
    final compte = db.produits.id.count();
    final requete = db.selectOnly(db.produits)
      ..addColumns([db.produits.categorieId, compte])
      ..where(
        db.produits.deleted.equals(false) & db.produits.categorieId.isNotNull(),
      )
      ..groupBy([db.produits.categorieId]);
    return {
      for (final l in await requete.get())
        l.read(db.produits.categorieId)!: l.read(compte) ?? 0,
    };
  }

  Future<String> _nomCategorieLibre(String nom, {String? sauf}) async {
    final propre = nom.trim();
    if (propre.isEmpty) {
      throw const ProduitInvalideException(MotifProduit.nomCategorieVide);
    }
    final cle = normaliserRecherche(propre);
    final existantes = await db.categoriesDao.lister();
    if (existantes.any(
      (c) => c.id != sauf && normaliserRecherche(c.nom) == cle,
    )) {
      throw const ProduitInvalideException(MotifProduit.categorieExisteDeja);
    }
    return propre;
  }
}
