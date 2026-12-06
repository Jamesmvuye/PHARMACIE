import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/dates.dart';
import 'package:pharmagest/core/utils/monnaie.dart';

/// Rapport journalier ou mensuel.
enum PeriodeRapport { jour, mois }

/// Bornes [debut, fin) de la période qui contient [date].
(DateTime, DateTime) bornesPeriode(PeriodeRapport p, DateTime date) =>
    switch (p) {
      PeriodeRapport.jour => (debutDuJour(date), debutDuJourSuivant(date)),
      PeriodeRapport.mois => (debutDuMois(date), debutDuMoisSuivant(date)),
    };

/// Ventes et coût d'achat d'un jour (graphique du mois), en centimes USD.
class JourFinancier {
  const JourFinancier({
    required this.jour,
    required this.ventes,
    required this.coutAchat,
    required this.nombreVentes,
  });
  final DateTime jour;
  final int ventes;
  final int coutAchat;
  final int nombreVentes;
  int get benefice => ventes - coutAchat;
}

/// Résultat d'une période. TOUS les montants sont en centimes USD ; les
/// montants en CDF sont convertis (ventes : au taux de chaque vente ;
/// charges : au taux de leur jour ; stock et dettes : au taux de référence).
/// L'équivalent CDF s'obtient avec [enCdf] au [taux] de référence.
class RapportFinancier {
  const RapportFinancier({
    required this.periode,
    required this.debut,
    required this.fin,
    required this.taux,
    required this.chiffreAffaires,
    required this.coutAchat,
    required this.chargesParType,
    required this.valeurStock,
    required this.valeurPerimee,
    required this.dettesClients,
    required this.nombreVentes,
    required this.lignesSansPrixAchat,
    required this.montantsNonConvertis,
    required this.jours,
  });

  final PeriodeRapport periode;
  final DateTime debut;
  final DateTime fin;

  /// Taux de référence (CDF pour 1 USD) : dernier taux connu à la fin de la
  /// période (ou aujourd'hui pour la période en cours). Null : jamais saisi.
  final double? taux;

  /// Total des ventes validées (annulées exclues), crédit compris.
  final int chiffreAffaires;

  /// Coût d'achat des produits vendus (prix d'achat des lignes de vente).
  final int coutAchat;
  final Map<TypeCharge, int> chargesParType;

  /// Stock vendable actuel au prix d'achat (capital immobilisé).
  final int valeurStock;

  /// Stock périmé restant au prix d'achat (perte, non vendable).
  final int valeurPerimee;

  /// Dettes clients non payées (reste dû actuel).
  final int dettesClients;
  final int nombreVentes;

  /// Lignes vendues dont le prix d'achat est inconnu (0) : le bénéfice est
  /// alors surestimé.
  final int lignesSansPrixAchat;

  /// Montants en CDF ignorés faute de taux (aucun taux saisi).
  final bool montantsNonConvertis;

  /// Un élément par jour de la période (graphique et tableau du mois).
  final List<JourFinancier> jours;

  int get beneficeBrut => chiffreAffaires - coutAchat;
  int get charges => chargesParType.values.fold(0, (a, b) => a + b);
  int get gainNet => beneficeBrut - charges;

  /// Équivalent en centimes CDF d'un montant USD, au taux de référence.
  int? enCdf(int centimesUsd) => taux == null
      ? null
      : convertir(centimesUsd, Devise.usd, Devise.cdf, taux!);
}

/// Une ligne du rapport d'inventaire et de lots (inspection).
class LigneLotInventaire {
  const LigneLotInventaire({
    required this.produit,
    required this.categorie,
    required this.numeroLot,
    required this.dateExpiration,
    required this.quantiteUnites,
    required this.prixAchatUnitaire,
    required this.devise,
    required this.fournisseur,
    required this.perime,
    required this.bientot,
  });
  final Produit produit;
  final String? categorie;
  final String? numeroLot;
  final DateTime dateExpiration;
  final int quantiteUnites;

  final int prixAchatUnitaire;
  final Devise devise;
  final String? fournisseur;
  final bool perime;
  final bool bientot;

  /// Valeur au prix d'achat, dans la devise du lot.
  int get valeur => quantiteUnites * prixAchatUnitaire;
}
