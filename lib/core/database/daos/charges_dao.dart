import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';

part 'charges_dao.g.dart';

@DriftAccessor(tables: [Charges])
class ChargesDao extends DatabaseAccessor<AppDatabase> with _$ChargesDaoMixin {
  ChargesDao(super.attachedDatabase);

  Future<Charge> ajouter({
    required TypeCharge type,
    required int montant,
    required Devise devise,
    DateTime? date,
    String? description,
  }) => into(charges).insertReturning(
    ChargesCompanion.insert(
      type: type,
      montant: montant,
      devise: devise,
      date: Value.absentIfNull(date),
      description: Value(description),
    ),
  );

  Future<void> supprimer(String id) =>
      attachedDatabase.supprimerLogiquement(charges, id);

  /// Charges entre [debut] (inclus) et [fin] (exclu).
  Future<List<Charge>> listerEntre(DateTime debut, DateTime fin) =>
      (select(charges)
            ..where(
              (c) =>
                  c.deleted.equals(false) &
                  c.date.isBiggerOrEqualValue(debut) &
                  c.date.isSmallerThanValue(fin),
            )
            ..orderBy([(c) => OrderingTerm.desc(c.date)]))
          .get();
}
