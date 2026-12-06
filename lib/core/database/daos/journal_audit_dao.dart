import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';

part 'journal_audit_dao.g.dart';

/// Codes d'action stockés dans `journal_audit.action` (ne pas renommer).
abstract final class ActionsAudit {
  static const creation = 'creation';
  static const modificationPrix = 'modification_prix';
  static const suppression = 'suppression';
  static const annulation = 'annulation';
  static const modificationStock = 'modification_stock';
  static const changementRole = 'changement_role';
  static const activation = 'activation';
  static const desactivation = 'desactivation';
  static const changementPin = 'changement_pin';
  static const connexion = 'connexion';

  /// Lot retiré de la vente (rappel, contrefaçon) : stock du lot → 0.
  static const retraitLot = 'retrait_lot';

  /// Saisie ou correction du taux USD → CDF du jour.
  static const tauxDuJour = 'taux_du_jour';

  /// Prix d'un article changé au moment de la vente.
  static const prixModifieEnCaisse = 'prix_modifie_caisse';

  /// Correction du stock après un inventaire physique (étape 8).
  static const ajustementInventaire = 'ajustement_inventaire';

  /// Clôture de caisse enregistrée (étape 8).
  static const clotureCaisse = 'cloture_caisse';

  /// Licence activée (étape 11).
  static const activationLicence = 'activation_licence';

  /// Informations de la pharmacie ou seuils d'alerte modifiés (étape 11).
  static const modificationParametres = 'modification_parametres';

  /// Restauration manuelle d'une sauvegarde (étape 11).
  static const restauration = 'restauration';

  /// Sauvegarde manuelle exportée dans un fichier (étape 11).
  static const sauvegarde = 'sauvegarde';
}

/// Journal d'audit : on ajoute, on ne modifie ni ne supprime jamais.
///
/// L'auteur est par défaut l'utilisateur connecté
/// ([AppDatabase.utilisateurCourantId]) : les DAO tracent ainsi
/// automatiquement qui a fait quoi.
@DriftAccessor(tables: [JournalAudit])
class JournalAuditDao extends DatabaseAccessor<AppDatabase>
    with _$JournalAuditDaoMixin {
  JournalAuditDao(super.attachedDatabase);

  Future<void> enregistrer({
    required String action,
    required String nomTable,
    String? enregistrementId,
    String? utilisateurId,
    String? ancienneValeur,
    String? nouvelleValeur,
  }) => into(journalAudit).insert(
    JournalAuditCompanion.insert(
      action: action,
      nomTable: nomTable,
      enregistrementId: Value(enregistrementId),
      utilisateurId: Value(
        utilisateurId ?? attachedDatabase.utilisateurCourantId,
      ),
      ancienneValeur: Value(ancienneValeur),
      nouvelleValeur: Value(nouvelleValeur),
    ),
  );

  Future<List<EntreeAudit>> dernieres({int limite = 100}) =>
      rechercher(limite: limite);

  /// Entrées les plus récentes d'abord.
  /// [du] inclus, [avant] exclu ; [utilisateurId] filtre l'auteur.
  Future<List<EntreeAudit>> rechercher({
    DateTime? du,
    DateTime? avant,
    String? utilisateurId,
    int limite = 200,
  }) {
    final requete = select(journalAudit)
      ..where((j) {
        Expression<bool> condition = const Constant(true);
        if (du != null) condition &= j.date.isBiggerOrEqualValue(du);
        if (avant != null) condition &= j.date.isSmallerThanValue(avant);
        if (utilisateurId != null) {
          condition &= j.utilisateurId.equals(utilisateurId);
        }
        return condition;
      })
      ..orderBy([
        (j) => OrderingTerm.desc(j.date),
        (j) => OrderingTerm.desc(j.id),
      ])
      ..limit(limite);
    return requete.get();
  }
}
