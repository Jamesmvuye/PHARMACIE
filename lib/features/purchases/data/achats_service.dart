import 'package:drift/drift.dart' show Value;
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/achats_dao.dart';
import 'package:pharmagest/core/utils/dates.dart';
import 'package:pharmagest/core/utils/texte.dart';
import 'package:pharmagest/features/purchases/domain/brouillon_achat.dart';

enum MotifAchat {
  aucuneLigne,
  quantiteInvalide,
  prixInvalide,
  dateExpirationPassee,
  nomFournisseurVide,
  designationVide,
}

class AchatInvalideException implements Exception {
  const AchatInvalideException(this.motif, {this.ligne});
  final MotifAchat motif;

  /// Numéro de ligne (à partir de 1) concernée, le cas échéant.
  final int? ligne;

  @override
  String toString() => 'AchatInvalideException($motif, ligne $ligne)';
}

/// Validation d'un achat saisi à l'écran.
class AchatsService {
  AchatsService(this._db);
  final AppDatabase _db;

  /// Contrôles faits AVANT d'écrire quoi que ce soit.
  static void verifier(List<LigneBrouillon> lignes, {DateTime? aujourdhui}) {
    if (lignes.isEmpty) {
      throw const AchatInvalideException(MotifAchat.aucuneLigne);
    }
    final debut = debutDuJour(aujourdhui ?? DateTime.now());
    for (var i = 0; i < lignes.length; i++) {
      final l = lignes[i];
      final n = i + 1;
      if (l.designation.trim().isEmpty) {
        throw AchatInvalideException(MotifAchat.designationVide, ligne: n);
      }
      if (l.quantite <= 0 || l.unitesParBoite < 1) {
        throw AchatInvalideException(MotifAchat.quantiteInvalide, ligne: n);
      }
      if (l.prixSaisi < 0) {
        throw AchatInvalideException(MotifAchat.prixInvalide, ligne: n);
      }
      if (l.dateExpiration.isBefore(debut)) {
        throw AchatInvalideException(MotifAchat.dateExpirationPassee, ligne: n);
      }
    }
  }

  /// Enregistre tout l'achat en UNE transaction : nouveau fournisseur,
  /// nouveaux produits, achat, lignes et lots. Si une étape échoue, rien
  /// n'est enregistré. Retourne l'achat créé.
  Future<Achat> valider({
    required List<LigneBrouillon> lignes,
    ChoixFournisseur? fournisseur,
    String? commentaire,
  }) {
    verifier(lignes);
    if (fournisseur case NouveauFournisseur(:final nom)
        when nom.trim().isEmpty) {
      throw const AchatInvalideException(MotifAchat.nomFournisseurVide);
    }
    return _db.transaction(() async {
      final fournisseurId = switch (fournisseur) {
        null => null,
        FournisseurExistant(:final fournisseur) => fournisseur.id,
        NouveauFournisseur(:final nom, :final telephone) =>
          (await _db.fournisseursDao.ajouter(
            nom: nom.trim(),
            telephone: _vide(telephone),
          )).id,
      };

      // Produits à créer : un seul par désignation (sans accents/majuscules),
      // et réutilise un produit existant du même nom.
      final crees = <String, String>{};
      Future<String> idProduit(LigneBrouillon l) async {
        if (l.produit != null) return l.produit!.id;
        final cle = normaliserRecherche(l.nouveauProduit!);
        if (crees[cle] case final id?) return id;
        final existants = await _db.produitsDao.rechercher(l.nouveauProduit!);
        final meme = existants
            .where((p) => p.designationNormalisee == cle)
            .firstOrNull;
        final id =
            meme?.id ??
            (await _db.produitsDao.ajouter(
              ProduitsCompanion.insert(
                designation: l.nouveauProduit!,
                unitesParBoite: Value(l.unitesParBoiteNouveau),
                devise: Value(l.devise),
              ),
            )).id;
        return crees[cle] = id;
      }

      final saisies = <LigneAchatSaisie>[];
      for (final l in lignes) {
        saisies.add(
          LigneAchatSaisie(
            produitId: await idProduit(l),
            quantiteUnites: l.quantiteUnites,
            prixAchatUnitaire: l.prixUnitaire,
            totalLigne: l.total,
            devise: l.devise,
            dateExpiration: l.dateExpiration,
            numeroLot: _vide(l.numeroLot),
          ),
        );
      }
      return _db.achatsDao.enregistrerAchat(
        devise: lignes.first.devise,
        lignes: saisies,
        fournisseurId: fournisseurId,
        commentaire: _vide(commentaire),
      );
    });
  }

  static String? _vide(String? s) =>
      s == null || s.trim().isEmpty ? null : s.trim();
}
