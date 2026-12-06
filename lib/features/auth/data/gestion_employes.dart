import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/pin_hasher.dart';
import 'package:pharmagest/features/auth/domain/erreurs_auth.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';

/// Gestion des employés AVEC contrôle des droits. L'interface doit passer
/// par ici, jamais directement par `UtilisateursDao`.
///
/// Règles :
/// - seuls le propriétaire et le gérant gèrent les employés ;
/// - seul un propriétaire peut créer, modifier ou désactiver un propriétaire,
///   ou attribuer ce rôle ;
/// - personne ne peut désactiver son propre compte ni changer son propre
///   rôle (évite de se bloquer soi-même ; garantit qu'il reste toujours au
///   moins un propriétaire actif) ;
/// - deux employés actifs ne peuvent pas porter le même nom (la connexion
///   se fait en choisissant son nom).
class GestionEmployes {
  const GestionEmployes(this.db);

  final AppDatabase db;

  Future<Utilisateur> ajouter({
    required Utilisateur acteur,
    required String nom,
    required String pin,
    required RoleUtilisateur role,
  }) async {
    _exiger(peutGererRole(acteur.role, role));
    PinHasher.validerFormat(pin);
    if (nom.trim().isEmpty) throw ArgumentError('Nom obligatoire.');
    return db.transaction(() async {
      await _verifierNomLibre(nom);
      return db.utilisateursDao.creer(
        nom: nom,
        pin: pin,
        role: role,
        auteurId: acteur.id,
      );
    });
  }

  Future<void> definirActif({
    required Utilisateur acteur,
    required String cibleId,
    required bool actif,
  }) async {
    final cible = await _cible(acteur, cibleId);
    _exiger(peutGererRole(acteur.role, cible.role));
    if (actif) await _verifierNomLibre(cible.nom, sauf: cible.id);
    await db.utilisateursDao.definirActif(
      cibleId,
      actif: actif,
      auteurId: acteur.id,
    );
  }

  Future<void> changerRole({
    required Utilisateur acteur,
    required String cibleId,
    required RoleUtilisateur nouveauRole,
  }) async {
    final cible = await _cible(acteur, cibleId);
    _exiger(peutGererRole(acteur.role, cible.role));
    _exiger(peutGererRole(acteur.role, nouveauRole));
    await db.utilisateursDao.changerRole(
      cibleId,
      nouveauRole,
      auteurId: acteur.id,
    );
  }

  /// Peut-on agir sur ce compte ? (sert aussi à griser les boutons)
  static bool peutModifier(Utilisateur acteur, Utilisateur cible) =>
      acteur.id != cible.id && peutGererRole(acteur.role, cible.role);

  Future<Utilisateur> _cible(Utilisateur acteur, String cibleId) async {
    if (acteur.id == cibleId) {
      throw const ActionRefuseeException(MotifRefus.soiMeme);
    }
    final cible = await db.utilisateursDao.parId(cibleId);
    if (cible == null) {
      throw const ActionRefuseeException(MotifRefus.introuvable);
    }
    return cible;
  }

  Future<void> _verifierNomLibre(String nom, {String? sauf}) async {
    final normalise = nom.trim().toLowerCase();
    final actifs = await db.utilisateursDao.listerActifs();
    if (actifs.any(
      (u) => u.id != sauf && u.nom.trim().toLowerCase() == normalise,
    )) {
      throw const ActionRefuseeException(MotifRefus.nomDejaUtilise);
    }
  }

  static void _exiger(bool autorise) {
    if (!autorise) throw const ActionRefuseeException(MotifRefus.permission);
  }
}
