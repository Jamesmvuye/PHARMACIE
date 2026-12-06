import 'package:pharmagest/core/router/app_destinations.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';

abstract final class Chemins {
  static const chargement = '/chargement';
  static const premierLancement = '/premier-lancement';
  static const connexion = '/connexion';
  static const employes = '/settings/employes';
  static const journal = '/settings/journal';
  static const imprimante = '/settings/imprimante';
  static const dettes = '/sales/dettes';
  static const cloture = '/sales/cloture';
  static const synchronisation = '/settings/synchronisation';
  static const licence = '/settings/licence';
  static const pharmacie = '/settings/pharmacie';
  static const seuils = '/settings/seuils';
  static const sauvegarde = '/settings/sauvegarde';

  /// Appareil neuf : connexion au compte en ligne (restauration, patron).
  static const compteEnLigne = '/compte';
  static const patron = '/patron';
}

/// Sous-pages protégées par une permission plus fine que leur menu.
const Map<String, Permission> _sousPages = {
  Chemins.employes: Permission.gererEmployes,
  Chemins.journal: Permission.consulterAudit,
  Chemins.dettes: Permission.encaissement,
  Chemins.cloture: Permission.clotureCaisse,
  Chemins.synchronisation: Permission.gererLicence,
  Chemins.licence: Permission.gererLicence,
  Chemins.sauvegarde: Permission.gererLicence,
};

/// Permission exigée pour [chemin] (null = page publique).
Permission? permissionPourChemin(String chemin) {
  for (final e in _sousPages.entries) {
    if (chemin == e.key || chemin.startsWith('${e.key}/')) return e.value;
  }
  for (final d in appDestinations) {
    if (chemin == d.path || chemin.startsWith('${d.path}/')) {
      return d.permission;
    }
  }
  return null;
}

/// Décide où envoyer l'utilisateur (null = rester sur [chemin]).
/// Fonction pure : testée sans interface.
String? calculerRedirection(EtatAuth etat, String chemin) {
  if (etat.chargement) {
    return chemin == Chemins.chargement ? null : Chemins.chargement;
  }
  if (etat.modePatron) {
    // Lecture seule : aucune autre page (ni PIN, ni caisse).
    return chemin == Chemins.patron ? null : Chemins.patron;
  }
  if (!etat.configure) {
    return chemin == Chemins.premierLancement || chemin == Chemins.compteEnLigne
        ? null
        : Chemins.premierLancement;
  }
  final utilisateur = etat.utilisateur;
  if (utilisateur == null) {
    return chemin == Chemins.connexion ? null : Chemins.connexion;
  }

  final accueil = destinationsPour(utilisateur.role).first.path;
  if (chemin == Chemins.chargement ||
      chemin == Chemins.premierLancement ||
      chemin == Chemins.connexion ||
      chemin == '/') {
    return accueil;
  }
  final requise = permissionPourChemin(chemin);
  if (requise != null && !aLaPermission(utilisateur.role, requise)) {
    return accueil;
  }
  return null;
}
