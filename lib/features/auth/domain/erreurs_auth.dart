/// Raison d'un refus, traduite par l'interface (pas de texte ici : i18n).
enum MotifRefus {
  /// Le rôle de l'utilisateur ne permet pas cette action.
  permission,

  /// On ne peut ni désactiver ni changer le rôle de son propre compte.
  soiMeme,

  /// Un autre employé actif porte déjà ce nom (la connexion se fait par nom).
  nomDejaUtilise,

  /// La pharmacie est déjà configurée (premier lancement déjà fait).
  dejaConfigure,

  /// Compte introuvable ou supprimé.
  introuvable,
}

class ActionRefuseeException implements Exception {
  const ActionRefuseeException(this.motif);
  final MotifRefus motif;

  @override
  String toString() => 'ActionRefuseeException(${motif.name})';
}
