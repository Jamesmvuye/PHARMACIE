import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/dates.dart';
import 'package:pharmagest/features/finance/data/finance_service.dart';
import 'package:pharmagest/features/finance/domain/rapport_financier.dart';

/// Chiffres du jour pour l'accueil.
class ResumeJour {
  const ResumeJour({required this.rapport, required this.nombreAnnulees});

  /// Ventes validées, chiffre d'affaires, bénéfice brut (USD, ≈ CDF).
  final RapportFinancier rapport;
  final int nombreAnnulees;
}

class TableauBordService {
  TableauBordService(this._db);
  final AppDatabase _db;

  Future<ResumeJour> resumeDuJour({DateTime? maintenant}) async {
    final now = maintenant ?? DateTime.now();
    final annulees = await _db
        .customSelect(
          'SELECT COUNT(*) AS n FROM ventes WHERE deleted = 0 AND statut = ? '
          'AND date >= ? AND date < ?',
          variables: [
            Variable<String>(StatutVente.annulee.code),
            Variable<DateTime>(debutDuJour(now)),
            Variable<DateTime>(debutDuJourSuivant(now)),
          ],
        )
        .getSingle();
    return ResumeJour(
      rapport: await FinanceService(_db)
          .rapport(PeriodeRapport.jour, now, maintenant: now),
      nombreAnnulees: annulees.read<int>('n'),
    );
  }
}
