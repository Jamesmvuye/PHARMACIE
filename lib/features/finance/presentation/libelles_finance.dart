import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/finance/data/finance_service.dart';
import 'package:pharmagest/features/finance/domain/rapport_financier.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

extension LibellesFinance on AppLocalizations {
  String typeCharge(TypeCharge t) => switch (t) {
    TypeCharge.loyer => chargeLoyer,
    TypeCharge.transport => chargeTransport,
    TypeCharge.salaires => chargeSalaires,
    TypeCharge.autre => chargeAutre,
  };

  /// « décembre 2026 » (noms des mois traduits dans l'ARB).
  String nomMois(DateTime d) => '${moisNoms.split(',')[d.month - 1]} ${d.year}';

  /// « 05/12/2026 » ou « décembre 2026 ».
  String libellePeriode(PeriodeRapport p, DateTime d) => switch (p) {
    PeriodeRapport.jour => formaterDate(d),
    PeriodeRapport.mois => nomMois(d),
  };

  String motifCharge(ChargeRefuseeException e) => switch (e.motif) {
    MotifCharge.interdite => chargeInterdite,
    MotifCharge.montantInvalide => chargeMontantInvalide,
    MotifCharge.descriptionObligatoire => chargeDescriptionObligatoire,
  };
}
