/// Nombre de ventes autorisées par mois en version gratuite.
const quotaVentesGratuitParMois = 30;

/// Version gratuite : la 31e vente du mois est refusée tant que la licence
/// n'est pas activée. Rien n'est enregistré.
class LicenceRequiseException implements Exception {
  const LicenceRequiseException({required this.ventesDuMois});
  final int ventesDuMois;

  @override
  String toString() =>
      'Version gratuite : $ventesDuMois ventes ce mois-ci '
      '(limite $quotaVentesGratuitParMois). Activez la licence.';
}

/// Levée quand une vente demande plus que le stock disponible
/// (lots non expirés et non supprimés). Rien n'est enregistré.
class StockInsuffisantException implements Exception {
  const StockInsuffisantException({
    required this.produitId,
    required this.designation,
    required this.demandeUnites,
    required this.disponibleUnites,
  });

  final String produitId;
  final String designation;
  final int demandeUnites;
  final int disponibleUnites;

  @override
  String toString() =>
      'Stock insuffisant pour « $designation » : '
      '$demandeUnites unité(s) demandée(s), $disponibleUnites disponible(s).';
}
