import 'package:pharmagest/core/utils/dates.dart';

/// Valeur par défaut du seuil de péremption (mois).
const moisAlertePeremptionDefaut = 3;

/// Un lot qui expire dans ce nombre de mois (ou moins) est signalé.
/// Réglable dans Paramètres › Seuils d'alerte (`parametres`
/// .mois_alerte_peremption) : appliqué au chargement de l'application et à
/// chaque modification par [appliquerSeuilPeremption].
int moisAlertePeremption = moisAlertePeremptionDefaut;

void appliquerSeuilPeremption(int mois) =>
    moisAlertePeremption = mois < 1 ? moisAlertePeremptionDefaut : mois;

/// Dernier jour signalé : aujourd'hui + N mois (même quantième, ramené au
/// dernier jour du mois s'il n'existe pas : 30 novembre → 28/29 février).
DateTime limitePeremption(DateTime maintenant) {
  final cibleMois = DateTime(
    maintenant.year,
    maintenant.month + moisAlertePeremption,
  );
  final dernierJour = DateTime(cibleMois.year, cibleMois.month + 1, 0).day;
  return DateTime(
    cibleMois.year,
    cibleMois.month,
    maintenant.day > dernierJour ? dernierJour : maintenant.day,
  );
}

enum EtatPeremption {
  /// Expire dans plus de 3 mois.
  normal,

  /// Expire dans 3 mois ou moins : BORDURE ROUGE.
  bientot,

  /// Déjà expiré : FOND ROUGE, bloqué à la vente (il ne compte plus dans
  /// le stock, voir `StockDao.lotCompteDansStock`).
  perime,
}

/// État d'un lot (ou d'une date d'expiration). Un lot reste utilisable
/// jusqu'à la fin du jour de sa date d'expiration (même règle que le stock).
EtatPeremption etatPeremption(DateTime dateExpiration, {DateTime? maintenant}) {
  final m = maintenant ?? DateTime.now();
  if (dateExpiration.isBefore(debutDuJour(m))) return EtatPeremption.perime;
  if (dateExpiration.isBefore(debutDuJourSuivant(limitePeremption(m)))) {
    return EtatPeremption.bientot;
  }
  return EtatPeremption.normal;
}

/// Jours entre aujourd'hui et la date d'expiration (négatif si expiré).
int joursAvantExpiration(DateTime dateExpiration, {DateTime? maintenant}) {
  final aujourdhui = debutDuJour(maintenant ?? DateTime.now());
  final jour = debutDuJour(dateExpiration);
  // Calcul en UTC : pas de décalage dû aux changements d'heure.
  return DateTime.utc(jour.year, jour.month, jour.day)
      .difference(
        DateTime.utc(aujourdhui.year, aujourdhui.month, aujourdhui.day),
      )
      .inDays;
}
