import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';
import 'package:pharmagest/core/utils/texte.dart';

part 'produits_dao.g.dart';

/// Fiches produits. Le stock n'en fait PAS partie : voir StockDao.
/// Pour l'interface, passer par `CatalogueService` (validations).
@DriftAccessor(tables: [Produits])
class ProduitsDao extends DatabaseAccessor<AppDatabase>
    with _$ProduitsDaoMixin {
  ProduitsDao(super.attachedDatabase);

  Future<Produit> ajouter(ProduitsCompanion produit) =>
      into(produits).insertReturning(_avecNormalisation(produit));

  /// Modifie une fiche produit. Tout changement de prix de vente (boîte,
  /// plaquette, unité ou devise) est tracé dans le journal d'audit.
  Future<void> modifier(String id, ProduitsCompanion changements) {
    return transaction(() async {
      final avant = await _lire(id);
      await attachedDatabase.modifier(
        produits,
        id,
        _avecNormalisation(changements),
      );
      final apres = await _lire(id);
      final prixAvant = _prix(avant);
      final prixApres = _prix(apres);
      if (jsonEncode(prixAvant) != jsonEncode(prixApres)) {
        await attachedDatabase.journalAuditDao.enregistrer(
          action: ActionsAudit.modificationPrix,
          nomTable: 'produits',
          enregistrementId: id,
          ancienneValeur: jsonEncode({
            'designation': avant.designation,
            ...prixAvant,
          }),
          nouvelleValeur: jsonEncode({
            'designation': apres.designation,
            ...prixApres,
          }),
        );
      }
    });
  }

  Future<Produit> _lire(String id) =>
      (select(produits)..where((p) => p.id.equals(id))).getSingle();

  static Map<String, Object?> _prix(Produit p) => {
    'prix_vente_boite': p.prixVenteBoite,
    'prix_vente_plaquette': p.prixVentePlaquette,
    'prix_vente_unite': p.prixVenteUnite,
    'devise': p.devise.code,
  };

  /// Tient `designation_normalisee` à jour dès que la désignation change.
  static ProduitsCompanion _avecNormalisation(ProduitsCompanion c) {
    if (!c.designation.present) return c;
    return c.copyWith(
      designation: Value(c.designation.value.trim()),
      designationNormalisee: Value(normaliserRecherche(c.designation.value)),
    );
  }

  Future<void> supprimer(String id) =>
      attachedDatabase.supprimerLogiquement(produits, id);

  Future<Produit?> parId(String id) => (select(
    produits,
  )..where((p) => p.id.equals(id) & p.deleted.equals(false))).getSingleOrNull();

  Future<Produit?> parCodeBarre(String codeBarre) =>
      (select(produits)
            ..where(
              (p) => p.codeBarre.equals(codeBarre) & p.deleted.equals(false),
            )
            ..limit(1))
          .getSingleOrNull();

  /// Recherche rapide par DÉSIGNATION (sans accents ni majuscules),
  /// éventuellement limitée à une catégorie. Triée par désignation.
  Future<List<Produit>> rechercher(
    String texte, {
    String? categorieId,
    int? limite,
  }) {
    final motif = '%${normaliserRecherche(texte)}%';
    final requete = select(produits)
      ..where((p) {
        var condition =
            p.deleted.equals(false) & p.designationNormalisee.like(motif);
        if (categorieId != null) {
          condition &= p.categorieId.equals(categorieId);
        }
        return condition;
      })
      ..orderBy([(p) => OrderingTerm.asc(p.designationNormalisee)]);
    if (limite != null) requete.limit(limite);
    return requete.get();
  }
}
