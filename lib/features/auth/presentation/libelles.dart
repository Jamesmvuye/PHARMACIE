import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/auth/domain/erreurs_auth.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Libellés traduits des codes métier (rôles, motifs de refus, actions).
extension LibellesAuth on AppLocalizations {
  String role(RoleUtilisateur r) => switch (r) {
    RoleUtilisateur.proprietaire => roleProprietaire,
    RoleUtilisateur.gerant => roleGerant,
    RoleUtilisateur.caissier => roleCaissier,
    RoleUtilisateur.vendeur => roleVendeur,
  };

  String motifRefus(MotifRefus m) => switch (m) {
    MotifRefus.permission => erreurPermission,
    MotifRefus.soiMeme => erreurSoiMeme,
    MotifRefus.nomDejaUtilise => erreurNomDejaUtilise,
    MotifRefus.dejaConfigure => erreurDejaConfigure,
    MotifRefus.introuvable => erreurIntrouvable,
  };

  /// Message d'erreur affichable pour n'importe quelle exception.
  String erreur(Object e) => e is ActionRefuseeException
      ? motifRefus(e.motif)
      : erreurInattendue(e.toString());

  String actionAudit(String code) => switch (code) {
    ActionsAudit.creation => actionCreation,
    ActionsAudit.modificationPrix => actionModificationPrix,
    ActionsAudit.suppression => actionSuppression,
    ActionsAudit.annulation => actionAnnulation,
    ActionsAudit.modificationStock => actionModificationStock,
    ActionsAudit.changementRole => actionChangementRole,
    ActionsAudit.activation => actionActivation,
    ActionsAudit.desactivation => actionDesactivation,
    ActionsAudit.changementPin => actionChangementPin,
    ActionsAudit.connexion => actionConnexion,
    ActionsAudit.retraitLot => actionRetraitLot,
    ActionsAudit.tauxDuJour => actionTauxDuJour,
    ActionsAudit.prixModifieEnCaisse => actionPrixModifieEnCaisse,
    ActionsAudit.ajustementInventaire => actionAjustementInventaire,
    ActionsAudit.clotureCaisse => actionClotureCaisse,
    ActionsAudit.activationLicence => actionActivationLicence,
    ActionsAudit.modificationParametres => actionModificationParametres,
    ActionsAudit.restauration => actionRestauration,
    ActionsAudit.sauvegarde => actionSauvegarde,
    _ => code,
  };
}
