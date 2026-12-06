import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';

part 'clotures_caisse_dao.g.dart';

/// Clôtures de caisse. Une clôture enregistrée est FIGÉE : aucune méthode
/// de modification, et des déclencheurs SQLite refusent toute mise à jour
/// ou suppression (voir `AppDatabase._creerDeclencheursClotures`).
@DriftAccessor(tables: [CloturesCaisse])
class CloturesCaisseDao extends DatabaseAccessor<AppDatabase>
    with _$CloturesCaisseDaoMixin {
  CloturesCaisseDao(super.attachedDatabase);

  /// Enregistre une clôture ; les écarts (compté − attendu) sont calculés
  /// ici. Inscrite au journal d'audit.
  Future<ClotureCaisse> enregistrer({
    required int attenduUsd,
    required int attenduCdf,
    required int compteUsd,
    required int compteCdf,
    String? utilisateurId,
    String? commentaire,
    DateTime? date,
    DateTime? debut,
    String? details,
  }) {
    return transaction(() async {
      final c = await into(cloturesCaisse).insertReturning(
        CloturesCaisseCompanion.insert(
          date: Value.absentIfNull(date),
          utilisateurId: Value(
            utilisateurId ?? attachedDatabase.utilisateurCourantId,
          ),
          attenduUsd: attenduUsd,
          attenduCdf: attenduCdf,
          compteUsd: compteUsd,
          compteCdf: compteCdf,
          ecartUsd: compteUsd - attenduUsd,
          ecartCdf: compteCdf - attenduCdf,
          commentaire: Value(commentaire),
          debut: Value(debut),
          details: Value(details),
        ),
      );
      await attachedDatabase.journalAuditDao.enregistrer(
        action: ActionsAudit.clotureCaisse,
        nomTable: 'clotures_caisse',
        enregistrementId: c.id,
        utilisateurId: c.utilisateurId,
        nouvelleValeur: jsonEncode({
          'debut': debut?.toIso8601String(),
          'attendu_usd': attenduUsd,
          'attendu_cdf': attenduCdf,
          'compte_usd': compteUsd,
          'compte_cdf': compteCdf,
          'ecart_usd': c.ecartUsd,
          'ecart_cdf': c.ecartCdf,
          'commentaire': ?commentaire,
        }),
      );
      return c;
    });
  }

  Future<List<ClotureCaisse>> dernieres({int limite = 30}) =>
      (select(cloturesCaisse)
            ..where((c) => c.deleted.equals(false))
            ..orderBy([
              (c) => OrderingTerm.desc(c.date),
              (c) => OrderingTerm.desc(c.id),
            ])
            ..limit(limite))
          .get();

  /// La plus récente (null : aucune clôture n'a encore été faite).
  Future<ClotureCaisse?> derniere() async =>
      (await dernieres(limite: 1)).firstOrNull;

  Future<ClotureCaisse?> parId(String id) =>
      (select(cloturesCaisse)..where((c) => c.id.equals(id))).getSingleOrNull();
}
