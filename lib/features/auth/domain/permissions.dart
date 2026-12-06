import 'package:pharmagest/core/database/enums.dart';

/// Actions et zones protégées de l'application.
enum Permission {
  tableauDeBord,
  ventes,

  /// Changer le prix d'un article au moment de la vente.
  modifierPrixVente,

  /// Annuler (supprimer) une vente.
  annulerVente,
  encaissement,

  /// Clôturer SA propre caisse.
  clotureCaisse,
  achats,
  produits,
  inventaire,
  finances,
  alertes,
  parametres,
  gererEmployes,

  /// Créer, modifier ou désactiver un compte « propriétaire ».
  gererProprietaire,
  gererLicence,
  consulterAudit,

  /// Supprimer des données (produits, lots, clients…).
  supprimer,
}

/// Annuler une vente : propriétaire ou gérant UNIQUEMENT (étape 6).
const Set<Permission> _caissier = {
  Permission.ventes,
  Permission.modifierPrixVente,
  Permission.encaissement,
  Permission.clotureCaisse,
};

const Set<Permission> _vendeur = {Permission.ventes};

/// LA matrice des droits (source unique de vérité).
/// - propriétaire : tout ;
/// - gérant : tout sauf gérer le propriétaire et la licence ;
/// - caissier : ventes, encaissement, clôture de sa caisse ;
/// - vendeur : ventes uniquement (ni prix, ni suppression).
bool aLaPermission(RoleUtilisateur role, Permission permission) =>
    switch (role) {
      RoleUtilisateur.proprietaire => true,
      RoleUtilisateur.gerant =>
        permission != Permission.gererProprietaire &&
            permission != Permission.gererLicence,
      RoleUtilisateur.caissier => _caissier.contains(permission),
      RoleUtilisateur.vendeur => _vendeur.contains(permission),
    };

/// Un utilisateur de rôle [acteur] peut-il gérer un compte de rôle [cible]
/// (le créer, le désactiver, ou lui donner / retirer ce rôle) ?
bool peutGererRole(RoleUtilisateur acteur, RoleUtilisateur cible) {
  if (!aLaPermission(acteur, Permission.gererEmployes)) return false;
  if (cible == RoleUtilisateur.proprietaire) {
    return aLaPermission(acteur, Permission.gererProprietaire);
  }
  return true;
}

/// Rôles qu'un [acteur] peut attribuer.
List<RoleUtilisateur> rolesAttribuables(RoleUtilisateur acteur) =>
    RoleUtilisateur.values.where((r) => peutGererRole(acteur, r)).toList();
