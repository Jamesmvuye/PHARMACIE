import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/stock_dao.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/alerts/domain/requisition.dart';

/// Un lot (encore en stock) qui expire dans 3 mois ou moins, ou déjà expiré.
class AlertePeremption {
  const AlertePeremption({
    required this.lot,
    required this.produit,
    required this.etat,
    required this.jours,
  });
  final Lot lot;
  final Produit produit;

  /// [EtatPeremption.bientot] ou [EtatPeremption.perime].
  final EtatPeremption etat;

  /// Jours avant l'expiration (négatif : expiré depuis).
  final int jours;
}

/// Un produit dont le stock disponible est ≤ son seuil.
class AlerteStock {
  const AlerteStock({required this.produit, required this.stockUnites});
  final Produit produit;
  final int stockUnites;

  int get seuilUnites => seuilEnUnites(produit);
  bool get rupture => stockUnites <= 0;
}

class Alertes {
  const Alertes({required this.peremption, required this.stockBas});
  const Alertes.vides() : peremption = const [], stockBas = const [];

  /// Les plus urgentes d'abord : expirés (le plus ancien d'abord), puis
  /// ceux qui expirent le plus tôt.
  final List<AlertePeremption> peremption;

  /// Ruptures d'abord, puis le stock le plus bas par rapport au seuil.
  final List<AlerteStock> stockBas;

  int get nombrePerimes =>
      peremption.where((a) => a.etat == EtatPeremption.perime).length;
  int get total => peremption.length + stockBas.length;
}

/// Alertes calculées EN LOCAL (aucune connexion nécessaire).
class AlertesService {
  AlertesService(this._db);
  final AppDatabase _db;

  Future<Alertes> calculer({DateTime? maintenant}) async {
    final m = maintenant ?? DateTime.now();
    final produits = {
      for (final p in await (_db.select(
        _db.produits,
      )..where((p) => p.deleted.equals(false))).get())
        p.id: p,
    };

    final peremption =
        [
          for (final lot in await _db.lotsDao.lotsExpirantAvant(
            limitePeremption(m),
          ))
            if (produits[lot.produitId] case final p?)
              AlertePeremption(
                lot: lot,
                produit: p,
                etat: etatPeremption(lot.dateExpiration, maintenant: m),
                jours: joursAvantExpiration(lot.dateExpiration, maintenant: m),
              ),
        ]..sort((a, b) {
          final c = a.lot.dateExpiration.compareTo(b.lot.dateExpiration);
          return c != 0
              ? c
              : a.produit.designation.compareTo(b.produit.designation);
        });

    final stockBas = [
      for (final a in await _db.stockDao.produitsSousSeuil(aLaDate: m))
        AlerteStock(produit: a.produit, stockUnites: a.stockUnites),
    ]..sort(_parUrgence);

    return Alertes(peremption: peremption, stockBas: stockBas);
  }

  static int _parUrgence(AlerteStock a, AlerteStock b) {
    if (a.rupture != b.rupture) return a.rupture ? -1 : 1;
    // Ratio stock / seuil, sans division (seuil éventuellement nul).
    final ra = a.stockUnites * (b.seuilUnites == 0 ? 1 : b.seuilUnites);
    final rb = b.stockUnites * (a.seuilUnites == 0 ? 1 : a.seuilUnites);
    if (ra != rb) return ra.compareTo(rb);
    return a.produit.designation.compareTo(b.produit.designation);
  }

  /// Liste de réquisition : les produits en stock bas, avec une quantité
  /// suggérée et le dernier fournisseur connu.
  Future<List<LigneRequisition>> requisition({DateTime? maintenant}) async {
    final alertes = await calculer(maintenant: maintenant);
    final fournisseurs = await derniersFournisseurs();
    return [
      for (final a in alertes.stockBas)
        LigneRequisition(
          produit: a.produit,
          stockUnites: a.stockUnites,
          quantite: quantiteSuggeree(a.produit, a.stockUnites),
          fournisseur: fournisseurs[a.produit.id],
        ),
    ];
  }

  /// Fournisseur du dernier achat de chaque produit.
  Future<Map<String, String>> derniersFournisseurs() async {
    final lignes = await _db
        .customSelect(
          '''
SELECT la.produit_id, f.nom
  FROM lignes_achat la
  JOIN achats a ON a.id = la.achat_id
  JOIN fournisseurs f ON f.id = a.fournisseur_id
 WHERE la.deleted = 0 AND a.deleted = 0
 ORDER BY a.date DESC, a.id DESC''',
          readsFrom: {_db.lignesAchat, _db.achats, _db.fournisseurs},
        )
        .get();
    final resultat = <String, String>{};
    for (final l in lignes) {
      resultat.putIfAbsent(
        l.read<String>('produit_id'),
        () => l.read<String>('nom'),
      );
    }
    return resultat;
  }
}
