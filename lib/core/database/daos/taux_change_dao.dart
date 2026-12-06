import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';
import 'package:pharmagest/core/utils/dates.dart';

part 'taux_change_dao.g.dart';

/// Taux USD → CDF saisi par le pharmacien (un seul par jour).
@DriftAccessor(tables: [TauxChange])
class TauxChangeDao extends DatabaseAccessor<AppDatabase>
    with _$TauxChangeDaoMixin {
  TauxChangeDao(super.attachedDatabase);

  /// Définit (ou corrige) le taux du jour [date].
  Future<void> definirTaux(double usdVersCdf, {DateTime? date}) {
    if (usdVersCdf <= 0) {
      throw ArgumentError('Le taux doit être positif.');
    }
    final jour = debutDuJour(date ?? DateTime.now());
    return transaction(() async {
      final existant =
          await (select(tauxChange)
                ..where(
                  (t) =>
                      t.deleted.equals(false) &
                      t.date.isBiggerOrEqualValue(jour) &
                      t.date.isSmallerThanValue(debutDuJourSuivant(jour)),
                )
                ..limit(1))
              .getSingleOrNull();
      final String id;
      if (existant == null) {
        id = (await into(tauxChange).insertReturning(
          TauxChangeCompanion.insert(date: jour, usdVersCdf: usdVersCdf),
        )).id;
      } else {
        id = existant.id;
        await attachedDatabase.modifier(
          tauxChange,
          existant.id,
          TauxChangeCompanion(usdVersCdf: Value(usdVersCdf)),
        );
      }
      await attachedDatabase.journalAuditDao.enregistrer(
        action: ActionsAudit.tauxDuJour,
        nomTable: 'taux_change',
        enregistrementId: id,
        ancienneValeur: existant == null
            ? null
            : jsonEncode({'usd_vers_cdf': existant.usdVersCdf}),
        nouvelleValeur: jsonEncode({
          'date': jour.toIso8601String().substring(0, 10),
          'usd_vers_cdf': usdVersCdf,
        }),
      );
    });
  }

  /// Taux saisi pour le jour même de [jour] (null si aucun : la caisse le
  /// demande alors avant la première vente).
  Future<TauxDeChange?> tauxSaisiLe(DateTime jour) {
    final debut = debutDuJour(jour);
    return (select(tauxChange)
          ..where(
            (t) =>
                t.deleted.equals(false) &
                t.date.isBiggerOrEqualValue(debut) &
                t.date.isSmallerThanValue(debutDuJourSuivant(debut)),
          )
          ..limit(1))
        .getSingleOrNull();
  }

  /// Dernier taux connu à la date [aLaDate] (null si aucun taux saisi).
  Future<TauxDeChange?> tauxDuJour({DateTime? aLaDate}) {
    final limite = debutDuJourSuivant(aLaDate ?? DateTime.now());
    return (select(tauxChange)
          ..where(
            (t) => t.deleted.equals(false) & t.date.isSmallerThanValue(limite),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.date)])
          ..limit(1))
        .getSingleOrNull();
  }
}
