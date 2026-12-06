import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/products/domain/conditionnement.dart';

/// Une ligne de l'inventaire journalier : un produit vendu dans une vente
/// (les lignes par lot sont regroupées par produit et mode de vente).
class LigneVendue {
  const LigneVendue({
    required this.vente,
    required this.produit,
    required this.mode,
    required this.quantiteUnites,
    required this.prixUnitaire,
    required this.total,
    this.vendeur,
  });

  final Vente vente;
  final Produit produit;
  final UniteVente mode;
  final int quantiteUnites;

  /// Prix d'une boîte / plaquette / unité, devise de la vente.
  final int prixUnitaire;
  final int total;
  final String? vendeur;

  bool get annulee => vente.statut == StatutVente.annulee;

  /// Quantité dans l'unité de vente (3 boîtes, 12 comprimés).
  int get quantite => quantiteUnites ~/ (unitesPour(produit, mode) ?? 1);
}

/// Ventes d'une journée : lignes + totaux (ventes annulées exclues des
/// totaux, mais listées).
class InventaireJournalier {
  const InventaireJournalier({required this.jour, required this.lignes});

  final DateTime jour;

  /// Ordre chronologique.
  final List<LigneVendue> lignes;

  Iterable<Vente> get _ventesValidees => {
    for (final l in lignes)
      if (!l.annulee) l.vente.id: l.vente,
  }.values;

  /// Total par mode de paiement ET par monnaie (jamais additionnées).
  Map<ModePaiement, Map<Devise, int>> get totauxParMode {
    final r = <ModePaiement, Map<Devise, int>>{};
    for (final v in _ventesValidees) {
      final m = r.putIfAbsent(v.modePaiement, () => {});
      m[v.devise] = (m[v.devise] ?? 0) + v.total;
    }
    return r;
  }

  /// Total général par monnaie.
  Map<Devise, int> get totauxParDevise {
    final r = <Devise, int>{};
    for (final v in _ventesValidees) {
      r[v.devise] = (r[v.devise] ?? 0) + v.total;
    }
    return r;
  }

  int get nombreVentes => _ventesValidees.length;
  int get nombreAnnulees => {
    for (final l in lignes)
      if (l.annulee) l.vente.id,
  }.length;
}

class CorrectionRefuseeException implements Exception {
  const CorrectionRefuseeException();
}

class InventaireService {
  InventaireService(this._db);
  final AppDatabase _db;

  /// Tout ce qui a été vendu le [jour] (y compris les ventes annulées,
  /// signalées comme telles).
  Future<InventaireJournalier> journee(DateTime jour) async {
    final ventes = (await _db.ventesDao.ventesDuJour(jour)).toList()
      ..sort((a, b) {
        final c = a.date.compareTo(b.date);
        return c != 0 ? c : a.id.compareTo(b.id);
      });
    final noms = {
      for (final u in await _db.utilisateursDao.listerTous()) u.id: u.nom,
    };
    final produits = <String, Produit?>{};
    final lignes = <LigneVendue>[];
    for (final v in ventes) {
      final groupes = <String, List<LigneVente>>{};
      for (final l in await _db.ventesDao.lignesDeVente(v.id)) {
        groupes.putIfAbsent('${l.produitId}|${l.mode.code}', () => []).add(l);
      }
      for (final g in groupes.values) {
        final id = g.first.produitId;
        final p = produits.containsKey(id)
            ? produits[id]
            : produits[id] = await _db.produitsDao.parId(id);
        if (p == null) continue;
        lignes.add(
          LigneVendue(
            vente: v,
            produit: p,
            mode: g.first.mode,
            quantiteUnites: g.fold(0, (s, l) => s + l.quantiteUnites),
            prixUnitaire: g.first.prixUnitaire,
            total: g.fold(0, (s, l) => s + l.totalLigne),
            vendeur: noms[v.utilisateurId],
          ),
        );
      }
    }
    return InventaireJournalier(jour: jour, lignes: lignes);
  }

  /// Corrige le stock d'un produit après comptage : propriétaire ou
  /// gérant uniquement, motif obligatoire, audit (voir
  /// `LotsDao.ajusterInventaire`). Retourne l'écart appliqué.
  Future<int> corriger({
    required Utilisateur acteur,
    required String produitId,
    required int compteUnites,
    required String motif,
    DateTime? expirationExcedent,
  }) {
    if (!aLaPermission(acteur.role, Permission.inventaire)) {
      throw const CorrectionRefuseeException();
    }
    return _db.lotsDao.ajusterInventaire(
      produitId: produitId,
      compteUnites: compteUnites,
      motif: motif,
      expirationExcedent: expirationExcedent,
    );
  }
}
