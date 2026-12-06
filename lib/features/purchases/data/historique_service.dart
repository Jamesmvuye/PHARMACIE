import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';

enum TypeMouvement { achat, vente }

/// Filtre en haut de l'historique : Achat / Vente / Tous.
enum FiltreMouvements { achats, ventes, tous }

/// Une ligne de l'historique : une ligne d'achat, ou une ligne de vente
/// (une ligne de vente = un lot consommé).
class Mouvement {
  const Mouvement({
    required this.id,
    required this.type,
    required this.date,
    required this.produit,
    required this.quantiteUnites,
    required this.montant,
    required this.devise,
    required this.lotId,
    required this.dateExpiration,
    this.categorie,
    this.utilisateur,
    this.fournisseur,
    this.commentaire,
    this.numeroVente,
    this.venteAnnulee = false,
  });

  final String id;
  final TypeMouvement type;
  final DateTime date;
  final Produit produit;
  final String? categorie;

  /// Nom de l'utilisateur qui a enregistré l'achat ou la vente.
  final String? utilisateur;

  /// Fournisseur de l'achat ; pour une vente, celui du lot vendu.
  final String? fournisseur;
  final String? commentaire;
  final int quantiteUnites;

  /// Montant de la ligne, en centimes de [devise].
  final int montant;
  final Devise devise;
  final String lotId;
  final DateTime dateExpiration;
  final String? numeroVente;
  final bool venteAnnulee;
}

/// Tout ce qu'affiche l'écran de détail d'un lot.
class DetailLot {
  const DetailLot({
    required this.lot,
    required this.produit,
    this.dateAchat,
    this.fournisseur,
    this.utilisateur,
    this.unitesVendues = 0,
  });

  final Lot lot;
  final Produit produit;

  /// Null pour un lot de stock initial (sans achat).
  final DateTime? dateAchat;
  final String? fournisseur;
  final String? utilisateur;

  /// Unités sorties par des ventes validées.
  final int unitesVendues;

  bool get retire => lot.retireLe != null;
}

const _fournisseurDuLot = '''
(SELECT f.nom FROM lignes_achat la2
   JOIN achats a2 ON a2.id = la2.achat_id
   JOIN fournisseurs f ON f.id = a2.fournisseur_id
  WHERE la2.lot_id = %s AND la2.deleted = 0 LIMIT 1)''';

class HistoriqueService {
  HistoriqueService(this._db);
  final AppDatabase _db;

  /// Mouvements les plus récents d'abord ([limite] par type).
  Future<List<Mouvement>> lister({
    FiltreMouvements filtre = FiltreMouvements.tous,
    int limite = 300,
  }) async {
    final lignes = <QueryRow>[
      if (filtre != FiltreMouvements.ventes) ...await _achats(limite),
      if (filtre != FiltreMouvements.achats) ...await _ventes(limite),
    ];
    final ids = {for (final r in lignes) r.read<String>('produit_id')};
    final produits = {
      for (final p in await (_db.select(
        _db.produits,
      )..where((p) => p.id.isIn(ids))).get())
        p.id: p,
    };
    final mouvements = [
      for (final r in lignes)
        if (produits[r.read<String>('produit_id')] case final produit?)
          Mouvement(
            id: r.read<String>('id'),
            type: r.read<String>('type') == 'achat'
                ? TypeMouvement.achat
                : TypeMouvement.vente,
            date: r.read<DateTime>('date'),
            produit: produit,
            categorie: r.readNullable<String>('categorie'),
            utilisateur: r.readNullable<String>('utilisateur'),
            fournisseur: r.readNullable<String>('fournisseur'),
            commentaire: r.readNullable<String>('commentaire'),
            quantiteUnites: r.read<int>('quantite'),
            montant: r.read<int>('montant'),
            devise: Devise.values.firstWhere(
              (d) => d.code == r.read<String>('devise'),
            ),
            lotId: r.read<String>('lot_id'),
            dateExpiration: r.read<DateTime>('date_expiration'),
            numeroVente: r.readNullable<String>('numero'),
            venteAnnulee: r.readNullable<String>('statut') == 'annulee',
          ),
    ]..sort((a, b) => b.date.compareTo(a.date));
    return mouvements;
  }

  Future<List<QueryRow>> _achats(int limite) => _db
      .customSelect(
        '''
SELECT la.id, 'achat' AS type, a.date, la.produit_id, c.nom AS categorie,
       u.nom AS utilisateur, f.nom AS fournisseur, a.commentaire,
       la.quantite, la.total_ligne AS montant, la.devise, la.lot_id,
       l.date_expiration, NULL AS numero, NULL AS statut
  FROM lignes_achat la
  JOIN achats a ON a.id = la.achat_id
  JOIN lots l ON l.id = la.lot_id
  JOIN produits p ON p.id = la.produit_id
  LEFT JOIN categories c ON c.id = p.categorie_id AND c.deleted = 0
  LEFT JOIN utilisateurs u ON u.id = a.utilisateur_id
  LEFT JOIN fournisseurs f ON f.id = a.fournisseur_id
 WHERE la.deleted = 0 AND a.deleted = 0
 ORDER BY a.date DESC
 LIMIT ?''',
        variables: [Variable<int>(limite)],
        readsFrom: {
          _db.lignesAchat,
          _db.achats,
          _db.lots,
          _db.produits,
          _db.categories,
          _db.utilisateurs,
          _db.fournisseurs,
        },
      )
      .get();

  Future<List<QueryRow>> _ventes(int limite) => _db
      .customSelect(
        '''
SELECT lv.id, 'vente' AS type, v.date, lv.produit_id, c.nom AS categorie,
       u.nom AS utilisateur, ${_fournisseurDuLot.replaceFirst('%s', 'lv.lot_id')} AS fournisseur,
       NULL AS commentaire, lv.quantite_unites AS quantite,
       lv.total_ligne AS montant, v.devise, lv.lot_id, l.date_expiration,
       v.numero, v.statut
  FROM lignes_vente lv
  JOIN ventes v ON v.id = lv.vente_id
  JOIN lots l ON l.id = lv.lot_id
  JOIN produits p ON p.id = lv.produit_id
  LEFT JOIN categories c ON c.id = p.categorie_id AND c.deleted = 0
  LEFT JOIN utilisateurs u ON u.id = v.utilisateur_id
 WHERE lv.deleted = 0 AND v.deleted = 0
 ORDER BY v.date DESC
 LIMIT ?''',
        variables: [Variable<int>(limite)],
        readsFrom: {
          _db.lignesVente,
          _db.ventes,
          _db.lots,
          _db.produits,
          _db.categories,
          _db.utilisateurs,
          _db.lignesAchat,
          _db.achats,
          _db.fournisseurs,
        },
      )
      .get();

  /// Détail d'un lot (null s'il n'existe pas ou a été supprimé).
  Future<DetailLot?> detailLot(String lotId) async {
    final lot = await _db.lotsDao.parId(lotId);
    if (lot == null || lot.deleted) return null;
    final produit = await _db.produitsDao.parId(lot.produitId);
    if (produit == null) return null;
    final achat = await _db
        .customSelect(
          '''
SELECT a.date, f.nom AS fournisseur, u.nom AS utilisateur
  FROM lignes_achat la
  JOIN achats a ON a.id = la.achat_id
  LEFT JOIN fournisseurs f ON f.id = a.fournisseur_id
  LEFT JOIN utilisateurs u ON u.id = a.utilisateur_id
 WHERE la.lot_id = ? AND la.deleted = 0
 LIMIT 1''',
          variables: [Variable<String>(lotId)],
        )
        .getSingleOrNull();
    final vendues = await _db
        .customSelect(
          '''
SELECT COALESCE(SUM(lv.quantite_unites), 0) AS n
  FROM lignes_vente lv JOIN ventes v ON v.id = lv.vente_id
 WHERE lv.lot_id = ? AND lv.deleted = 0 AND v.deleted = 0
   AND v.statut = 'validee' ''',
          variables: [Variable<String>(lotId)],
        )
        .getSingle();
    return DetailLot(
      lot: lot,
      produit: produit,
      dateAchat: achat?.read<DateTime>('date'),
      fournisseur: achat?.readNullable<String>('fournisseur'),
      utilisateur: achat?.readNullable<String>('utilisateur'),
      unitesVendues: vendues.read<int>('n'),
    );
  }
}
