import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';
import 'package:pharmagest/core/utils/pin_hasher.dart';

part 'utilisateurs_dao.g.dart';

/// Utilisateurs. Le PIN n'est jamais stocké en clair ni écrit dans l'audit.
///
/// Ce DAO ne contrôle PAS les droits : passer par `GestionEmployes`
/// (features/auth) depuis l'interface.
@DriftAccessor(tables: [Utilisateurs])
class UtilisateursDao extends DatabaseAccessor<AppDatabase>
    with _$UtilisateursDaoMixin {
  UtilisateursDao(super.attachedDatabase);

  Future<Utilisateur> creer({
    required String nom,
    required String pin,
    required RoleUtilisateur role,
    String? auteurId,
  }) {
    final hash = PinHasher.hacher(pin);
    return transaction(() async {
      final u = await into(utilisateurs).insertReturning(
        UtilisateursCompanion.insert(
          nom: nom.trim(),
          codePinHache: hash,
          role: role,
        ),
      );
      await _tracer(
        ActionsAudit.creation,
        u.id,
        nouvelle: {'nom': u.nom, 'role': role.code},
        auteurId: auteurId,
      );
      return u;
    });
  }

  Future<Utilisateur?> parId(String id) => (select(
    utilisateurs,
  )..where((u) => u.id.equals(id) & u.deleted.equals(false))).getSingleOrNull();

  /// Vrai si l'utilisateur existe, est actif et que le PIN est correct.
  Future<bool> verifierPin(String utilisateurId, String pin) async {
    final u = await parId(utilisateurId);
    return u != null && u.actif && PinHasher.verifier(pin, u.codePinHache);
  }

  Future<void> changerPin(String utilisateurId, String nouveauPin) {
    final hash = PinHasher.hacher(nouveauPin);
    return transaction(() async {
      await attachedDatabase.modifier(
        utilisateurs,
        utilisateurId,
        UtilisateursCompanion(codePinHache: Value(hash)),
      );
      await _tracer(ActionsAudit.changementPin, utilisateurId);
    });
  }

  Future<void> definirActif(
    String utilisateurId, {
    required bool actif,
    String? auteurId,
  }) {
    return transaction(() async {
      final avant = await parId(utilisateurId);
      if (avant == null || avant.actif == actif) return;
      await attachedDatabase.modifier(
        utilisateurs,
        utilisateurId,
        UtilisateursCompanion(actif: Value(actif)),
      );
      await _tracer(
        actif ? ActionsAudit.activation : ActionsAudit.desactivation,
        utilisateurId,
        ancienne: {'nom': avant.nom, 'actif': avant.actif},
        nouvelle: {'nom': avant.nom, 'actif': actif},
        auteurId: auteurId,
      );
    });
  }

  Future<void> changerRole(
    String utilisateurId,
    RoleUtilisateur role, {
    String? auteurId,
  }) {
    return transaction(() async {
      final avant = await parId(utilisateurId);
      if (avant == null || avant.role == role) return;
      await attachedDatabase.modifier(
        utilisateurs,
        utilisateurId,
        UtilisateursCompanion(role: Value(role)),
      );
      await _tracer(
        ActionsAudit.changementRole,
        utilisateurId,
        ancienne: {'nom': avant.nom, 'role': avant.role.code},
        nouvelle: {'nom': avant.nom, 'role': role.code},
        auteurId: auteurId,
      );
    });
  }

  Future<List<Utilisateur>> listerActifs() =>
      (select(utilisateurs)
            ..where((u) => u.deleted.equals(false) & u.actif.equals(true))
            ..orderBy([(u) => OrderingTerm.asc(u.nom)]))
          .get();

  /// Actifs et inactifs (pour la gestion des employés et les filtres d'audit).
  Future<List<Utilisateur>> listerTous() =>
      (select(utilisateurs)
            ..where((u) => u.deleted.equals(false))
            ..orderBy([
              (u) => OrderingTerm.desc(u.actif),
              (u) => OrderingTerm.asc(u.nom),
            ]))
          .get();

  Future<void> _tracer(
    String action,
    String id, {
    Map<String, Object?>? ancienne,
    Map<String, Object?>? nouvelle,
    String? auteurId,
  }) => attachedDatabase.journalAuditDao.enregistrer(
    action: action,
    utilisateurId: auteurId,
    nomTable: 'utilisateurs',
    enregistrementId: id,
    ancienneValeur: ancienne == null ? null : jsonEncode(ancienne),
    nouvelleValeur: nouvelle == null ? null : jsonEncode(nouvelle),
  );
}
