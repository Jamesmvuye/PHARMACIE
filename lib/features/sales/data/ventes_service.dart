import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/products/domain/conditionnement.dart';
import 'package:pharmagest/features/sales/domain/recu.dart';

/// Une ligne de la liste des ventes.
class ResumeVente {
  const ResumeVente({
    required this.vente,
    required this.nombreArticles,
    this.vendeur,
    this.client,
  });
  final Vente vente;
  final int nombreArticles;
  final String? vendeur;
  final String? client;
}

/// Un article de la vente (lignes par lot regroupées par produit + mode).
class ArticleVendu {
  const ArticleVendu({
    required this.produit,
    required this.mode,
    required this.quantiteUnites,
    required this.prixUnitaire,
    required this.total,
    required this.coutAchat,
  });

  final Produit produit;
  final UniteVente mode;
  final int quantiteUnites;

  /// Prix d'une boîte / plaquette / unité, devise de la vente.
  final int prixUnitaire;
  final int total;

  /// Coût d'achat des unités vendues (prix d'achat des lots × quantités),
  /// dans la devise des lots : sert au calcul du bénéfice.
  final int coutAchat;

  /// Quantité dans l'unité de vente.
  int get quantite => quantiteUnites ~/ (unitesPour(produit, mode) ?? 1);
}

class VenteDetaillee {
  const VenteDetaillee({
    required this.vente,
    required this.articles,
    this.vendeur,
    this.client,
  });
  final Vente vente;
  final List<ArticleVendu> articles;
  final String? vendeur;
  final Client? client;
}

class VentesService {
  VentesService(this._db);
  final AppDatabase _db;

  Future<Map<String, String>> _noms() async => {
    for (final u in await _db.utilisateursDao.listerTous()) u.id: u.nom,
  };

  Future<List<ResumeVente>> ventesDuJour(DateTime jour) async {
    final ventes = await _db.ventesDao.ventesDuJour(jour);
    final noms = await _noms();
    final clients = {
      for (final c in await _db.clientsDao.lister()) c.id: c.nom,
    };
    final nombres = <String, int>{};
    for (final v in ventes) {
      final lignes = await _db.ventesDao.lignesDeVente(v.id);
      nombres[v.id] = {for (final l in lignes) '${l.produitId}|${l.mode.code}'}
          .length;
    }
    return [
      for (final v in ventes)
        ResumeVente(
          vente: v,
          nombreArticles: nombres[v.id] ?? 0,
          vendeur: noms[v.utilisateurId],
          client: clients[v.clientId],
        ),
    ];
  }

  Future<VenteDetaillee?> detail(String venteId) async {
    final vente = await _db.ventesDao.parId(venteId);
    if (vente == null) return null;
    final lignes = await _db.ventesDao.lignesDeVente(venteId);
    final produits = <String, Produit>{};
    for (final id in lignes.map((l) => l.produitId).toSet()) {
      final p = await _db.produitsDao.parId(id);
      if (p != null) produits[id] = p;
    }
    // Regroupe les lignes (une par lot) par produit + mode, dans l'ordre.
    final groupes = <String, List<LigneVente>>{};
    for (final l in lignes) {
      groupes.putIfAbsent('${l.produitId}|${l.mode.code}', () => []).add(l);
    }
    final articles = [
      for (final g in groupes.values)
        if (produits[g.first.produitId] case final p?)
          ArticleVendu(
            produit: p,
            mode: g.first.mode,
            quantiteUnites: g.fold(0, (s, l) => s + l.quantiteUnites),
            prixUnitaire: g.first.prixUnitaire,
            total: g.fold(0, (s, l) => s + l.totalLigne),
            coutAchat: g.fold(
              0,
              (s, l) => s + l.quantiteUnites * l.prixAchatUnitaire,
            ),
          ),
    ];
    final client = vente.clientId == null
        ? null
        : (await _db.clientsDao.lister())
              .where((c) => c.id == vente.clientId)
              .firstOrNull;
    return VenteDetaillee(
      vente: vente,
      articles: articles,
      vendeur: (await _noms())[vente.utilisateurId],
      client: client,
    );
  }

  /// Le reçu d'une vente, prêt à mettre en page.
  /// [libelleMode] et [libelleUnite] : traductions fournies par l'écran.
  Future<Recu?> recu(
    String venteId, {
    required String Function(ModePaiement) libelleMode,
    required String Function(UniteVente, Produit, int quantite) libelleUnite,
  }) async {
    final d = await detail(venteId);
    if (d == null) return null;
    final p = await _db.parametresDao.obtenir();
    final v = d.vente;
    return Recu(
      pharmacie: p?.nomPharmacie ?? 'PharmaGest',
      adresse: p?.adresse,
      telephone: p?.telephone,
      numero: v.numero,
      date: v.date,
      vendeur: d.vendeur,
      client: d.client?.nom,
      articles: [
        for (final a in d.articles)
          ArticleRecu(
            designation: a.produit.designation,
            quantite: a.quantite,
            unite: libelleUnite(a.mode, a.produit, a.quantite),
            prixUnitaire: a.prixUnitaire,
            total: a.total,
          ),
      ],
      total: v.total,
      devise: v.devise,
      taux: v.tauxDuJour,
      modePaiement: libelleMode(v.modePaiement),
      reference: v.referencePaiement,
      nomPatient: v.nomPatient,
      nomPrescripteur: v.nomPrescripteur,
      annulee: v.statut == StatutVente.annulee,
    );
  }
}
