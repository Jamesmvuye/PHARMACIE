import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';

part 'dettes_dao.g.dart';

/// Dettes clients (créées automatiquement par les ventes à crédit).
@DriftAccessor(tables: [Dettes, PaiementsDette])
class DettesDao extends DatabaseAccessor<AppDatabase> with _$DettesDaoMixin {
  DettesDao(super.attachedDatabase);

  Future<List<Dette>> dettesEnCours({String? clientId}) {
    return (select(dettes)..where((d) {
          var condition =
              d.deleted.equals(false) &
              d.statut.equals(StatutDette.enCours.code);
          if (clientId != null) condition &= d.clientId.equals(clientId);
          return condition;
        }))
        .get();
  }

  /// Enregistre un remboursement (dans la devise de la dette).
  Future<void> enregistrerPaiement({
    required String detteId,
    required int montant,
    ModePaiement modePaiement = ModePaiement.especes,
    String? referencePaiement,
    String? utilisateurId,
    DateTime? date,
  }) {
    return transaction(() async {
      final dette =
          await (select(dettes)
                ..where((d) => d.id.equals(detteId) & d.deleted.equals(false)))
              .getSingle();
      if (dette.statut != StatutDette.enCours) {
        throw StateError('Cette dette n\'est plus en cours.');
      }
      final reste = dette.montant - dette.montantPaye;
      if (montant <= 0 || montant > reste) {
        throw ArgumentError('Montant invalide : reste à payer = $reste.');
      }
      final paiement = await into(paiementsDette).insertReturning(
        PaiementsDetteCompanion.insert(
          detteId: detteId,
          montant: montant,
          date: Value.absentIfNull(date),
          modePaiement: Value(modePaiement),
          referencePaiement: Value(referencePaiement),
          utilisateurId: Value(
            utilisateurId ?? attachedDatabase.utilisateurCourantId,
          ),
        ),
      );
      await attachedDatabase.journalAuditDao.enregistrer(
        action: ActionsAudit.creation,
        nomTable: 'paiements_dette',
        enregistrementId: paiement.id,
        utilisateurId: utilisateurId,
        nouvelleValeur: jsonEncode({
          'dette_id': detteId,
          'montant': montant,
          'devise': dette.devise.code,
          'mode_paiement': modePaiement.code,
          'reste_avant': reste,
        }),
      );
      final paye = dette.montantPaye + montant;
      await attachedDatabase.modifier(
        dettes,
        detteId,
        DettesCompanion(
          montantPaye: Value(paye),
          statut: Value(
            paye >= dette.montant ? StatutDette.payee : StatutDette.enCours,
          ),
        ),
      );
    });
  }

  Future<List<PaiementDette>> paiementsDe(String detteId) => (select(
    paiementsDette,
  )..where((p) => p.detteId.equals(detteId) & p.deleted.equals(false))).get();
}
