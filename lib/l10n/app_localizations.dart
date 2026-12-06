import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';
import 'app_localizations_ln.dart';
import 'app_localizations_sw.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('fr'),
    Locale('ln'),
    Locale('sw'),
  ];

  /// Nom de l'application
  ///
  /// In fr, this message translates to:
  /// **'PharmaGest'**
  String get appTitle;

  /// No description provided for @menuTitle.
  ///
  /// In fr, this message translates to:
  /// **'Menu'**
  String get menuTitle;

  /// No description provided for @menuDashboard.
  ///
  /// In fr, this message translates to:
  /// **'Tableau de bord'**
  String get menuDashboard;

  /// No description provided for @menuSales.
  ///
  /// In fr, this message translates to:
  /// **'Ventes'**
  String get menuSales;

  /// No description provided for @menuPurchases.
  ///
  /// In fr, this message translates to:
  /// **'Achats'**
  String get menuPurchases;

  /// No description provided for @menuProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get menuProducts;

  /// No description provided for @menuInventory.
  ///
  /// In fr, this message translates to:
  /// **'Inventaire'**
  String get menuInventory;

  /// No description provided for @menuFinance.
  ///
  /// In fr, this message translates to:
  /// **'Finances'**
  String get menuFinance;

  /// No description provided for @menuAlerts.
  ///
  /// In fr, this message translates to:
  /// **'Alertes'**
  String get menuAlerts;

  /// No description provided for @menuSettings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get menuSettings;

  /// No description provided for @menuDeconnexion.
  ///
  /// In fr, this message translates to:
  /// **'Changer d\'utilisateur'**
  String get menuDeconnexion;

  /// No description provided for @comingSoonBody.
  ///
  /// In fr, this message translates to:
  /// **'Cet écran sera développé dans une prochaine étape.'**
  String get comingSoonBody;

  /// No description provided for @chargement.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get chargement;

  /// No description provided for @roleProprietaire.
  ///
  /// In fr, this message translates to:
  /// **'Propriétaire'**
  String get roleProprietaire;

  /// No description provided for @roleGerant.
  ///
  /// In fr, this message translates to:
  /// **'Gérant'**
  String get roleGerant;

  /// No description provided for @roleCaissier.
  ///
  /// In fr, this message translates to:
  /// **'Caissier'**
  String get roleCaissier;

  /// No description provided for @roleVendeur.
  ///
  /// In fr, this message translates to:
  /// **'Vendeur'**
  String get roleVendeur;

  /// No description provided for @champNomPharmacie.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la pharmacie'**
  String get champNomPharmacie;

  /// No description provided for @champVotreNom.
  ///
  /// In fr, this message translates to:
  /// **'Votre nom'**
  String get champVotreNom;

  /// No description provided for @champNom.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get champNom;

  /// No description provided for @champPin.
  ///
  /// In fr, this message translates to:
  /// **'Code PIN (4 à 6 chiffres)'**
  String get champPin;

  /// No description provided for @champPinConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Confirmez le code PIN'**
  String get champPinConfirmation;

  /// No description provided for @champRole.
  ///
  /// In fr, this message translates to:
  /// **'Rôle'**
  String get champRole;

  /// No description provided for @erreurChampObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire.'**
  String get erreurChampObligatoire;

  /// No description provided for @erreurPinFormat.
  ///
  /// In fr, this message translates to:
  /// **'Le code PIN doit contenir 4 à 6 chiffres.'**
  String get erreurPinFormat;

  /// No description provided for @erreurPinDifferent.
  ///
  /// In fr, this message translates to:
  /// **'Les deux codes PIN ne sont pas identiques.'**
  String get erreurPinDifferent;

  /// No description provided for @erreurPermission.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas le droit d\'effectuer cette action.'**
  String get erreurPermission;

  /// No description provided for @erreurSoiMeme.
  ///
  /// In fr, this message translates to:
  /// **'Vous ne pouvez pas modifier votre propre compte.'**
  String get erreurSoiMeme;

  /// No description provided for @erreurNomDejaUtilise.
  ///
  /// In fr, this message translates to:
  /// **'Un employé actif porte déjà ce nom.'**
  String get erreurNomDejaUtilise;

  /// No description provided for @erreurDejaConfigure.
  ///
  /// In fr, this message translates to:
  /// **'La pharmacie est déjà configurée.'**
  String get erreurDejaConfigure;

  /// No description provided for @erreurIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte n\'existe plus.'**
  String get erreurIntrouvable;

  /// No description provided for @erreurInattendue.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue : {message}'**
  String erreurInattendue(String message);

  /// No description provided for @boutonValider.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get boutonValider;

  /// No description provided for @boutonAnnuler.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get boutonAnnuler;

  /// No description provided for @boutonEnregistrer.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get boutonEnregistrer;

  /// No description provided for @setupTitre.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue dans PharmaGest'**
  String get setupTitre;

  /// No description provided for @setupIntro.
  ///
  /// In fr, this message translates to:
  /// **'Créez le compte du propriétaire. Ces informations restent sur cet appareil et fonctionnent sans internet.'**
  String get setupIntro;

  /// No description provided for @setupBouton.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get setupBouton;

  /// No description provided for @connexionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Qui êtes-vous ?'**
  String get connexionTitre;

  /// No description provided for @connexionAucunUtilisateur.
  ///
  /// In fr, this message translates to:
  /// **'Aucun utilisateur actif.'**
  String get connexionAucunUtilisateur;

  /// No description provided for @connexionSaisirPin.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez votre code PIN'**
  String get connexionSaisirPin;

  /// No description provided for @connexionAutreUtilisateur.
  ///
  /// In fr, this message translates to:
  /// **'Ce n\'est pas moi'**
  String get connexionAutreUtilisateur;

  /// No description provided for @connexionPinIncorrect.
  ///
  /// In fr, this message translates to:
  /// **'{restants, plural, =1{Code PIN incorrect. Il reste 1 essai.} other{Code PIN incorrect. Il reste {restants} essais.}}'**
  String connexionPinIncorrect(int restants);

  /// No description provided for @connexionBloquee.
  ///
  /// In fr, this message translates to:
  /// **'Trop d\'essais. Réessayez dans {secondes} s.'**
  String connexionBloquee(int secondes);

  /// No description provided for @connexionIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte est désactivé.'**
  String get connexionIndisponible;

  /// No description provided for @parametresEmployes.
  ///
  /// In fr, this message translates to:
  /// **'Employés'**
  String get parametresEmployes;

  /// No description provided for @parametresEmployesDescription.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter, désactiver, changer le rôle'**
  String get parametresEmployesDescription;

  /// No description provided for @parametresJournal.
  ///
  /// In fr, this message translates to:
  /// **'Journal d\'audit'**
  String get parametresJournal;

  /// No description provided for @parametresJournalDescription.
  ///
  /// In fr, this message translates to:
  /// **'Prix, suppressions, annulations, stock'**
  String get parametresJournalDescription;

  /// No description provided for @parametresLicence.
  ///
  /// In fr, this message translates to:
  /// **'Licence'**
  String get parametresLicence;

  /// No description provided for @parametresLicenceDescription.
  ///
  /// In fr, this message translates to:
  /// **'Activer la version complète'**
  String get parametresLicenceDescription;

  /// No description provided for @retourParametres.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get retourParametres;

  /// No description provided for @employesAjouter.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un employé'**
  String get employesAjouter;

  /// No description provided for @employesChangerRole.
  ///
  /// In fr, this message translates to:
  /// **'Changer le rôle'**
  String get employesChangerRole;

  /// No description provided for @employesDesactiver.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver'**
  String get employesDesactiver;

  /// No description provided for @employesReactiver.
  ///
  /// In fr, this message translates to:
  /// **'Réactiver'**
  String get employesReactiver;

  /// No description provided for @employesInactif.
  ///
  /// In fr, this message translates to:
  /// **'Inactif'**
  String get employesInactif;

  /// No description provided for @employesVous.
  ///
  /// In fr, this message translates to:
  /// **'C\'est vous'**
  String get employesVous;

  /// No description provided for @employesConfirmerDesactivation.
  ///
  /// In fr, this message translates to:
  /// **'Désactiver {nom} ? Cette personne ne pourra plus se connecter.'**
  String employesConfirmerDesactivation(String nom);

  /// No description provided for @journalDu.
  ///
  /// In fr, this message translates to:
  /// **'Du'**
  String get journalDu;

  /// No description provided for @journalAu.
  ///
  /// In fr, this message translates to:
  /// **'Au'**
  String get journalAu;

  /// No description provided for @journalUtilisateur.
  ///
  /// In fr, this message translates to:
  /// **'Utilisateur'**
  String get journalUtilisateur;

  /// No description provided for @journalTous.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get journalTous;

  /// No description provided for @journalReinitialiser.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get journalReinitialiser;

  /// No description provided for @journalAucuneEntree.
  ///
  /// In fr, this message translates to:
  /// **'Aucune opération pour ces filtres.'**
  String get journalAucuneEntree;

  /// No description provided for @journalAvant.
  ///
  /// In fr, this message translates to:
  /// **'Avant'**
  String get journalAvant;

  /// No description provided for @journalApres.
  ///
  /// In fr, this message translates to:
  /// **'Après'**
  String get journalApres;

  /// No description provided for @journalSysteme.
  ///
  /// In fr, this message translates to:
  /// **'Système'**
  String get journalSysteme;

  /// No description provided for @journalLimite.
  ///
  /// In fr, this message translates to:
  /// **'Les {nombre} opérations les plus récentes sont affichées. Affinez les filtres pour voir plus loin.'**
  String journalLimite(int nombre);

  /// No description provided for @actionCreation.
  ///
  /// In fr, this message translates to:
  /// **'Création'**
  String get actionCreation;

  /// No description provided for @actionModificationPrix.
  ///
  /// In fr, this message translates to:
  /// **'Modification de prix'**
  String get actionModificationPrix;

  /// No description provided for @actionSuppression.
  ///
  /// In fr, this message translates to:
  /// **'Suppression'**
  String get actionSuppression;

  /// No description provided for @actionAnnulation.
  ///
  /// In fr, this message translates to:
  /// **'Annulation'**
  String get actionAnnulation;

  /// No description provided for @actionModificationStock.
  ///
  /// In fr, this message translates to:
  /// **'Mouvement de stock'**
  String get actionModificationStock;

  /// No description provided for @actionChangementRole.
  ///
  /// In fr, this message translates to:
  /// **'Changement de rôle'**
  String get actionChangementRole;

  /// No description provided for @actionActivation.
  ///
  /// In fr, this message translates to:
  /// **'Réactivation'**
  String get actionActivation;

  /// No description provided for @actionDesactivation.
  ///
  /// In fr, this message translates to:
  /// **'Désactivation'**
  String get actionDesactivation;

  /// No description provided for @actionChangementPin.
  ///
  /// In fr, this message translates to:
  /// **'Changement de code PIN'**
  String get actionChangementPin;

  /// No description provided for @actionConnexion.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get actionConnexion;

  /// No description provided for @produitsRecherche.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un produit (désignation)'**
  String get produitsRecherche;

  /// No description provided for @produitsNouveau.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau produit'**
  String get produitsNouveau;

  /// No description provided for @produitsCategories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get produitsCategories;

  /// No description provided for @produitsImporter.
  ///
  /// In fr, this message translates to:
  /// **'Importer Excel / CSV'**
  String get produitsImporter;

  /// No description provided for @produitsToutesCategories.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les catégories'**
  String get produitsToutesCategories;

  /// No description provided for @produitsAucun.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit. Ajoutez-en un ou importez votre fichier Excel.'**
  String get produitsAucun;

  /// No description provided for @produitsAucunResultat.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit ne correspond à « {texte} ».'**
  String produitsAucunResultat(String texte);

  /// No description provided for @produitsNombre.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{Aucun produit} =1{1 produit} other{{n} produits}}'**
  String produitsNombre(int n);

  /// No description provided for @retourProduits.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get retourProduits;

  /// No description provided for @colCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get colCategorie;

  /// No description provided for @colDesignation.
  ///
  /// In fr, this message translates to:
  /// **'Désignation'**
  String get colDesignation;

  /// No description provided for @colFormeDosage.
  ///
  /// In fr, this message translates to:
  /// **'Forme / Dosage'**
  String get colFormeDosage;

  /// No description provided for @colStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock disponible'**
  String get colStock;

  /// No description provided for @colPrix.
  ///
  /// In fr, this message translates to:
  /// **'Prix de vente'**
  String get colPrix;

  /// No description provided for @colExpiration.
  ///
  /// In fr, this message translates to:
  /// **'Prochaine expiration'**
  String get colExpiration;

  /// No description provided for @stockRupture.
  ///
  /// In fr, this message translates to:
  /// **'Rupture'**
  String get stockRupture;

  /// No description provided for @quantiteBoites.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 boîte} other{{n} boîtes}}'**
  String quantiteBoites(int n);

  /// No description provided for @quantitePlaquettes.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 plaquette} other{{n} plaquettes}}'**
  String quantitePlaquettes(int n);

  /// No description provided for @prixParBoite.
  ///
  /// In fr, this message translates to:
  /// **'{prix} / boîte'**
  String prixParBoite(String prix);

  /// No description provided for @prixParPlaquette.
  ///
  /// In fr, this message translates to:
  /// **'{prix} / plaquette'**
  String prixParPlaquette(String prix);

  /// No description provided for @prixParUnite.
  ///
  /// In fr, this message translates to:
  /// **'{prix} / {unite}'**
  String prixParUnite(String prix, String unite);

  /// No description provided for @ficheTitreNouveau.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau produit'**
  String get ficheTitreNouveau;

  /// No description provided for @ficheTitreModifier.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le produit'**
  String get ficheTitreModifier;

  /// No description provided for @ficheSectionIdentification.
  ///
  /// In fr, this message translates to:
  /// **'Identification'**
  String get ficheSectionIdentification;

  /// No description provided for @ficheSectionConditionnement.
  ///
  /// In fr, this message translates to:
  /// **'Conditionnement et unités de vente'**
  String get ficheSectionConditionnement;

  /// No description provided for @ficheSectionPrix.
  ///
  /// In fr, this message translates to:
  /// **'Prix de vente'**
  String get ficheSectionPrix;

  /// No description provided for @ficheSectionStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock (calculé à partir des lots)'**
  String get ficheSectionStock;

  /// No description provided for @champDesignation.
  ///
  /// In fr, this message translates to:
  /// **'Désignation (nom du produit) *'**
  String get champDesignation;

  /// No description provided for @champCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get champCategorie;

  /// No description provided for @aucuneCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Aucune catégorie'**
  String get aucuneCategorie;

  /// No description provided for @champForme.
  ///
  /// In fr, this message translates to:
  /// **'Forme (comprimé, sirop, injectable…)'**
  String get champForme;

  /// No description provided for @champDosage.
  ///
  /// In fr, this message translates to:
  /// **'Dosage (ex. 500 mg)'**
  String get champDosage;

  /// No description provided for @champReference.
  ///
  /// In fr, this message translates to:
  /// **'Référence (facultatif)'**
  String get champReference;

  /// No description provided for @champCodeBarre.
  ///
  /// In fr, this message translates to:
  /// **'Code-barres (facultatif)'**
  String get champCodeBarre;

  /// No description provided for @champSurOrdonnance.
  ///
  /// In fr, this message translates to:
  /// **'Vendu sur ordonnance'**
  String get champSurOrdonnance;

  /// No description provided for @champNomUnite.
  ///
  /// In fr, this message translates to:
  /// **'Plus petite unité (comprimé, flacon…)'**
  String get champNomUnite;

  /// No description provided for @champAvecPlaquettes.
  ///
  /// In fr, this message translates to:
  /// **'La boîte contient des plaquettes'**
  String get champAvecPlaquettes;

  /// No description provided for @champPlaquettesParBoite.
  ///
  /// In fr, this message translates to:
  /// **'Plaquettes par boîte'**
  String get champPlaquettesParBoite;

  /// No description provided for @champUnitesParPlaquette.
  ///
  /// In fr, this message translates to:
  /// **'Unités par plaquette'**
  String get champUnitesParPlaquette;

  /// No description provided for @champUnitesParBoite.
  ///
  /// In fr, this message translates to:
  /// **'Unités par boîte'**
  String get champUnitesParBoite;

  /// No description provided for @resumeBoite.
  ///
  /// In fr, this message translates to:
  /// **'1 boîte = {detail}'**
  String resumeBoite(String detail);

  /// No description provided for @champDevise.
  ///
  /// In fr, this message translates to:
  /// **'Devise des prix'**
  String get champDevise;

  /// No description provided for @champPrixBoite.
  ///
  /// In fr, this message translates to:
  /// **'Prix d\'une boîte'**
  String get champPrixBoite;

  /// No description provided for @champVentePlaquette.
  ///
  /// In fr, this message translates to:
  /// **'Vendu aussi à la plaquette'**
  String get champVentePlaquette;

  /// No description provided for @champPrixPlaquette.
  ///
  /// In fr, this message translates to:
  /// **'Prix d\'une plaquette'**
  String get champPrixPlaquette;

  /// No description provided for @champVenteDetail.
  ///
  /// In fr, this message translates to:
  /// **'Vendu aussi au détail (à l\'unité)'**
  String get champVenteDetail;

  /// No description provided for @champPrixUnite.
  ///
  /// In fr, this message translates to:
  /// **'Prix d\'une unité'**
  String get champPrixUnite;

  /// No description provided for @champUniteVente.
  ///
  /// In fr, this message translates to:
  /// **'Unité de vente habituelle'**
  String get champUniteVente;

  /// No description provided for @uniteBoite.
  ///
  /// In fr, this message translates to:
  /// **'Boîte'**
  String get uniteBoite;

  /// No description provided for @unitePlaquette.
  ///
  /// In fr, this message translates to:
  /// **'Plaquette'**
  String get unitePlaquette;

  /// No description provided for @uniteDetail.
  ///
  /// In fr, this message translates to:
  /// **'Unité (détail)'**
  String get uniteDetail;

  /// No description provided for @champSeuil.
  ///
  /// In fr, this message translates to:
  /// **'Seuil d\'alerte (dans l\'unité de vente habituelle)'**
  String get champSeuil;

  /// No description provided for @erreurNombreInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Nombre entier positif attendu.'**
  String get erreurNombreInvalide;

  /// No description provided for @erreurMontantInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Montant invalide (ex. 3,50).'**
  String get erreurMontantInvalide;

  /// No description provided for @erreurDesignationVide.
  ///
  /// In fr, this message translates to:
  /// **'La désignation est obligatoire.'**
  String get erreurDesignationVide;

  /// No description provided for @erreurCodeBarreDejaUtilise.
  ///
  /// In fr, this message translates to:
  /// **'Ce code-barres est déjà utilisé par un autre produit.'**
  String get erreurCodeBarreDejaUtilise;

  /// No description provided for @erreurConditionnement.
  ///
  /// In fr, this message translates to:
  /// **'Conditionnement incohérent.'**
  String get erreurConditionnement;

  /// No description provided for @erreurNomCategorieVide.
  ///
  /// In fr, this message translates to:
  /// **'Le nom de la catégorie est obligatoire.'**
  String get erreurNomCategorieVide;

  /// No description provided for @erreurCategorieExiste.
  ///
  /// In fr, this message translates to:
  /// **'Cette catégorie existe déjà.'**
  String get erreurCategorieExiste;

  /// No description provided for @ficheEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Produit enregistré.'**
  String get ficheEnregistre;

  /// No description provided for @ficheSupprimer.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le produit'**
  String get ficheSupprimer;

  /// No description provided for @ficheConfirmerSuppression.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer « {nom} » ? Il disparaîtra des listes ; l\'historique est conservé.'**
  String ficheConfirmerSuppression(String nom);

  /// No description provided for @ficheAucunLot.
  ///
  /// In fr, this message translates to:
  /// **'Aucun lot en stock. Le stock s\'ajoute par les achats.'**
  String get ficheAucunLot;

  /// No description provided for @ficheLot.
  ///
  /// In fr, this message translates to:
  /// **'Lot {numero} · expire le {date} · {quantite}'**
  String ficheLot(String numero, String date, String quantite);

  /// No description provided for @ficheProduitIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Produit introuvable.'**
  String get ficheProduitIntrouvable;

  /// No description provided for @ficheStockTotal.
  ///
  /// In fr, this message translates to:
  /// **'Stock disponible : {quantite}'**
  String ficheStockTotal(String quantite);

  /// No description provided for @categoriesAjouter.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une catégorie'**
  String get categoriesAjouter;

  /// No description provided for @categoriesNom.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la catégorie'**
  String get categoriesNom;

  /// No description provided for @categoriesRenommer.
  ///
  /// In fr, this message translates to:
  /// **'Renommer'**
  String get categoriesRenommer;

  /// No description provided for @categoriesSupprimer.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get categoriesSupprimer;

  /// No description provided for @categoriesConfirmerSuppression.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la catégorie « {nom} » ? Ses produits resteront, sans catégorie.'**
  String categoriesConfirmerSuppression(String nom);

  /// No description provided for @categoriesAucune.
  ///
  /// In fr, this message translates to:
  /// **'Aucune catégorie pour l\'instant.'**
  String get categoriesAucune;

  /// No description provided for @importTitre.
  ///
  /// In fr, this message translates to:
  /// **'Importer une liste de produits'**
  String get importTitre;

  /// No description provided for @importIntro.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez votre fichier Excel (.xlsx) ou CSV. Vous indiquerez ensuite quelle colonne correspond à quel champ. Le stock ne s\'importe pas : il s\'ajoute par les achats (lots).'**
  String get importIntro;

  /// No description provided for @importChoisir.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un fichier'**
  String get importChoisir;

  /// No description provided for @importFormatNonSupporte.
  ///
  /// In fr, this message translates to:
  /// **'Format non lisible. Ouvrez le fichier dans Excel et enregistrez-le en .xlsx ou .csv.'**
  String get importFormatNonSupporte;

  /// No description provided for @importFichierVide.
  ///
  /// In fr, this message translates to:
  /// **'Le fichier ne contient aucune donnée.'**
  String get importFichierVide;

  /// No description provided for @importFeuille.
  ///
  /// In fr, this message translates to:
  /// **'Feuille'**
  String get importFeuille;

  /// No description provided for @importEntetes.
  ///
  /// In fr, this message translates to:
  /// **'La première ligne contient les titres des colonnes'**
  String get importEntetes;

  /// No description provided for @importCorrespondance.
  ///
  /// In fr, this message translates to:
  /// **'Correspondance des colonnes'**
  String get importCorrespondance;

  /// No description provided for @importIgnorer.
  ///
  /// In fr, this message translates to:
  /// **'— Ne pas importer —'**
  String get importIgnorer;

  /// No description provided for @importColonne.
  ///
  /// In fr, this message translates to:
  /// **'Colonne {lettre}'**
  String importColonne(String lettre);

  /// No description provided for @importDeviseDefaut.
  ///
  /// In fr, this message translates to:
  /// **'Devise des prix (si le fichier ne la précise pas)'**
  String get importDeviseDefaut;

  /// No description provided for @importDoublons.
  ///
  /// In fr, this message translates to:
  /// **'Si un produit existe déjà (même désignation)'**
  String get importDoublons;

  /// No description provided for @importDoublonsIgnorer.
  ///
  /// In fr, this message translates to:
  /// **'Ne pas le modifier'**
  String get importDoublonsIgnorer;

  /// No description provided for @importDoublonsMettreAJour.
  ///
  /// In fr, this message translates to:
  /// **'Mettre à jour ses informations et ses prix'**
  String get importDoublonsMettreAJour;

  /// No description provided for @importApercu.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu'**
  String get importApercu;

  /// No description provided for @importResume.
  ///
  /// In fr, this message translates to:
  /// **'{valides} produit(s) prêt(s) à importer · {erreurs} ligne(s) avec erreur'**
  String importResume(int valides, int erreurs);

  /// No description provided for @importErreursTitre.
  ///
  /// In fr, this message translates to:
  /// **'Lignes qui ne seront pas importées'**
  String get importErreursTitre;

  /// No description provided for @importLigneErreur.
  ///
  /// In fr, this message translates to:
  /// **'Ligne {ligne} : {message}'**
  String importLigneErreur(int ligne, String message);

  /// No description provided for @erreurImportDesignationVide.
  ///
  /// In fr, this message translates to:
  /// **'désignation vide (obligatoire)'**
  String get erreurImportDesignationVide;

  /// No description provided for @erreurImportNombre.
  ///
  /// In fr, this message translates to:
  /// **'« {valeur} » n\'est pas valide ({champ})'**
  String erreurImportNombre(String valeur, String champ);

  /// No description provided for @erreurImportConditionnement.
  ///
  /// In fr, this message translates to:
  /// **'unités par boîte et par plaquette incohérentes ({valeur})'**
  String erreurImportConditionnement(String valeur);

  /// No description provided for @importDesignationObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez la colonne qui contient la désignation (obligatoire).'**
  String get importDesignationObligatoire;

  /// No description provided for @importLancer.
  ///
  /// In fr, this message translates to:
  /// **'Importer {n} produit(s)'**
  String importLancer(int n);

  /// No description provided for @importTermine.
  ///
  /// In fr, this message translates to:
  /// **'Import terminé'**
  String get importTermine;

  /// No description provided for @importRapport.
  ///
  /// In fr, this message translates to:
  /// **'{crees} créé(s) · {misAJour} mis à jour · {ignores} ignoré(s) · {categories} catégorie(s) créée(s)'**
  String importRapport(int crees, int misAJour, int ignores, int categories);

  /// No description provided for @importVoirProduits.
  ///
  /// In fr, this message translates to:
  /// **'Voir les produits'**
  String get importVoirProduits;

  /// No description provided for @importAutreFichier.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un autre fichier'**
  String get importAutreFichier;

  /// No description provided for @ciDesignation.
  ///
  /// In fr, this message translates to:
  /// **'Désignation'**
  String get ciDesignation;

  /// No description provided for @ciCategorie.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get ciCategorie;

  /// No description provided for @ciForme.
  ///
  /// In fr, this message translates to:
  /// **'Forme'**
  String get ciForme;

  /// No description provided for @ciDosage.
  ///
  /// In fr, this message translates to:
  /// **'Dosage'**
  String get ciDosage;

  /// No description provided for @ciReference.
  ///
  /// In fr, this message translates to:
  /// **'Référence'**
  String get ciReference;

  /// No description provided for @ciCodeBarre.
  ///
  /// In fr, this message translates to:
  /// **'Code-barres'**
  String get ciCodeBarre;

  /// No description provided for @ciSurOrdonnance.
  ///
  /// In fr, this message translates to:
  /// **'Sur ordonnance (oui/non)'**
  String get ciSurOrdonnance;

  /// No description provided for @ciNomUnite.
  ///
  /// In fr, this message translates to:
  /// **'Unité (comprimé, flacon…)'**
  String get ciNomUnite;

  /// No description provided for @ciUnitesParBoite.
  ///
  /// In fr, this message translates to:
  /// **'Unités par boîte'**
  String get ciUnitesParBoite;

  /// No description provided for @ciUnitesParPlaquette.
  ///
  /// In fr, this message translates to:
  /// **'Unités par plaquette'**
  String get ciUnitesParPlaquette;

  /// No description provided for @ciPrixBoite.
  ///
  /// In fr, this message translates to:
  /// **'Prix de vente boîte'**
  String get ciPrixBoite;

  /// No description provided for @ciPrixPlaquette.
  ///
  /// In fr, this message translates to:
  /// **'Prix de vente plaquette'**
  String get ciPrixPlaquette;

  /// No description provided for @ciPrixUnite.
  ///
  /// In fr, this message translates to:
  /// **'Prix de vente unité'**
  String get ciPrixUnite;

  /// No description provided for @ciDevise.
  ///
  /// In fr, this message translates to:
  /// **'Devise'**
  String get ciDevise;

  /// No description provided for @ciSeuil.
  ///
  /// In fr, this message translates to:
  /// **'Seuil d\'alerte'**
  String get ciSeuil;

  /// No description provided for @actionRetraitLot.
  ///
  /// In fr, this message translates to:
  /// **'Retrait de lot'**
  String get actionRetraitLot;

  /// No description provided for @retourAchats.
  ///
  /// In fr, this message translates to:
  /// **'Achats'**
  String get retourAchats;

  /// No description provided for @achatNouveau.
  ///
  /// In fr, this message translates to:
  /// **'Nouvel achat'**
  String get achatNouveau;

  /// No description provided for @achatSectionFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur'**
  String get achatSectionFournisseur;

  /// No description provided for @achatFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un fournisseur'**
  String get achatFournisseur;

  /// No description provided for @achatSansFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Aucun fournisseur'**
  String get achatSansFournisseur;

  /// No description provided for @fournisseurNouveau.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau fournisseur'**
  String get fournisseurNouveau;

  /// No description provided for @fournisseurNom.
  ///
  /// In fr, this message translates to:
  /// **'Nom du fournisseur *'**
  String get fournisseurNom;

  /// No description provided for @fournisseurTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone (facultatif)'**
  String get fournisseurTelephone;

  /// No description provided for @fournisseurNouveauChoisi.
  ///
  /// In fr, this message translates to:
  /// **'{nom} (nouveau fournisseur)'**
  String fournisseurNouveauChoisi(String nom);

  /// No description provided for @achatSectionLignes.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{Produits achetés} =1{Produits achetés (1 ligne)} other{Produits achetés ({n} lignes)}}'**
  String achatSectionLignes(int n);

  /// No description provided for @achatAucuneLigne.
  ///
  /// In fr, this message translates to:
  /// **'Aucune ligne. Ajoutez les produits reçus.'**
  String get achatAucuneLigne;

  /// No description provided for @achatAjouterLigne.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une ligne'**
  String get achatAjouterLigne;

  /// No description provided for @achatTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total : {total}'**
  String achatTotal(String total);

  /// No description provided for @achatTotalLigne.
  ///
  /// In fr, this message translates to:
  /// **'total'**
  String get achatTotalLigne;

  /// No description provided for @achatLot.
  ///
  /// In fr, this message translates to:
  /// **'lot {numero}'**
  String achatLot(String numero);

  /// No description provided for @achatExpire.
  ///
  /// In fr, this message translates to:
  /// **'expire le {date}'**
  String achatExpire(String date);

  /// No description provided for @achatProduitNouveau.
  ///
  /// In fr, this message translates to:
  /// **'nouveau produit'**
  String get achatProduitNouveau;

  /// No description provided for @achatRetirerLigne.
  ///
  /// In fr, this message translates to:
  /// **'Retirer cette ligne'**
  String get achatRetirerLigne;

  /// No description provided for @achatCommentaire.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire (n° de facture…, facultatif)'**
  String get achatCommentaire;

  /// No description provided for @achatValider.
  ///
  /// In fr, this message translates to:
  /// **'Valider l\'achat'**
  String get achatValider;

  /// No description provided for @achatValiderAide.
  ///
  /// In fr, this message translates to:
  /// **'À la validation, chaque ligne crée un lot et le stock augmente. Tout est enregistré d\'un seul bloc : en cas d\'erreur, rien n\'est enregistré.'**
  String get achatValiderAide;

  /// No description provided for @achatEnregistre.
  ///
  /// In fr, this message translates to:
  /// **'Achat enregistré : le stock est mis à jour.'**
  String get achatEnregistre;

  /// No description provided for @achatEchec.
  ///
  /// In fr, this message translates to:
  /// **'L\'achat n\'a pas été enregistré (rien n\'a été modifié) : {erreur}'**
  String achatEchec(String erreur);

  /// No description provided for @achatErreurLigne.
  ///
  /// In fr, this message translates to:
  /// **'Ligne {ligne} : {texte}'**
  String achatErreurLigne(int ligne, String texte);

  /// No description provided for @erreurAchatAucuneLigne.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez au moins une ligne.'**
  String get erreurAchatAucuneLigne;

  /// No description provided for @erreurAchatQuantite.
  ///
  /// In fr, this message translates to:
  /// **'Quantité invalide (nombre entier supérieur à 0).'**
  String get erreurAchatQuantite;

  /// No description provided for @erreurAchatPrix.
  ///
  /// In fr, this message translates to:
  /// **'Prix d\'achat invalide.'**
  String get erreurAchatPrix;

  /// No description provided for @erreurAchatPerime.
  ///
  /// In fr, this message translates to:
  /// **'Ce lot est déjà périmé.'**
  String get erreurAchatPerime;

  /// No description provided for @erreurAchatNomFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Le nom du fournisseur est obligatoire.'**
  String get erreurAchatNomFournisseur;

  /// No description provided for @erreurDateExpiration.
  ///
  /// In fr, this message translates to:
  /// **'Date invalide : jj/mm/aaaa ou mm/aaaa.'**
  String get erreurDateExpiration;

  /// No description provided for @ligneTitreAjout.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une ligne'**
  String get ligneTitreAjout;

  /// No description provided for @ligneTitreModif.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la ligne'**
  String get ligneTitreModif;

  /// No description provided for @ligneAjouter.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get ligneAjouter;

  /// No description provided for @ligneRechercheProduit.
  ///
  /// In fr, this message translates to:
  /// **'Produit (tapez la désignation)'**
  String get ligneRechercheProduit;

  /// No description provided for @ligneCreerProduit.
  ///
  /// In fr, this message translates to:
  /// **'Créer le produit « {nom} »'**
  String ligneCreerProduit(String nom);

  /// No description provided for @ligneCreerProduitAide.
  ///
  /// In fr, this message translates to:
  /// **'Seule la désignation est nécessaire ; complétez la fiche plus tard.'**
  String get ligneCreerProduitAide;

  /// No description provided for @ligneChangerProduit.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get ligneChangerProduit;

  /// No description provided for @ligneNouveauProduit.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau produit : il sera créé à la validation de l\'achat.'**
  String get ligneNouveauProduit;

  /// No description provided for @ligneUnitesParBoite.
  ///
  /// In fr, this message translates to:
  /// **'Unités par boîte (facultatif, ex. 30)'**
  String get ligneUnitesParBoite;

  /// No description provided for @ligneEnBoites.
  ///
  /// In fr, this message translates to:
  /// **'Boîtes (de {n})'**
  String ligneEnBoites(int n);

  /// No description provided for @ligneEnUnites.
  ///
  /// In fr, this message translates to:
  /// **'Unités ({unite})'**
  String ligneEnUnites(String unite);

  /// No description provided for @ligneQuantiteBoites.
  ///
  /// In fr, this message translates to:
  /// **'Nombre de boîtes *'**
  String get ligneQuantiteBoites;

  /// No description provided for @ligneQuantiteUnites.
  ///
  /// In fr, this message translates to:
  /// **'Nombre d\'unités ({unite}) *'**
  String ligneQuantiteUnites(String unite);

  /// No description provided for @lignePrixBoite.
  ///
  /// In fr, this message translates to:
  /// **'Prix d\'achat d\'une boîte *'**
  String get lignePrixBoite;

  /// No description provided for @lignePrixUnite.
  ///
  /// In fr, this message translates to:
  /// **'Prix d\'achat d\'une unité ({unite}) *'**
  String lignePrixUnite(String unite);

  /// No description provided for @ligneNumeroLot.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de lot (facultatif)'**
  String get ligneNumeroLot;

  /// No description provided for @ligneExpiration.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'expiration *'**
  String get ligneExpiration;

  /// No description provided for @ligneExpirationAide.
  ///
  /// In fr, this message translates to:
  /// **'jj/mm/aaaa ou mm/aaaa'**
  String get ligneExpirationAide;

  /// No description provided for @ligneCalendrier.
  ///
  /// In fr, this message translates to:
  /// **'Choisir dans le calendrier'**
  String get ligneCalendrier;

  /// No description provided for @ligneResume.
  ///
  /// In fr, this message translates to:
  /// **'= {quantite} · total {total}'**
  String ligneResume(String quantite, String total);

  /// No description provided for @filtreAchat.
  ///
  /// In fr, this message translates to:
  /// **'Achat'**
  String get filtreAchat;

  /// No description provided for @filtreVente.
  ///
  /// In fr, this message translates to:
  /// **'Vente'**
  String get filtreVente;

  /// No description provided for @filtreTous.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get filtreTous;

  /// No description provided for @venteAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'ANNULÉE'**
  String get venteAnnulee;

  /// No description provided for @historiqueVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun mouvement. Enregistrez un achat pour ajouter du stock.'**
  String get historiqueVide;

  /// No description provided for @historiqueNombre.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 ligne} other{{n} lignes}}'**
  String historiqueNombre(int n);

  /// No description provided for @colVendeur.
  ///
  /// In fr, this message translates to:
  /// **'Vendeur'**
  String get colVendeur;

  /// No description provided for @colFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur'**
  String get colFournisseur;

  /// No description provided for @colDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get colDate;

  /// No description provided for @colPrixLigne.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get colPrixLigne;

  /// No description provided for @colQuantiteTotale.
  ///
  /// In fr, this message translates to:
  /// **'Quantité totale'**
  String get colQuantiteTotale;

  /// No description provided for @colCommentaire.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire'**
  String get colCommentaire;

  /// No description provided for @colDateExpiration.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'expiration'**
  String get colDateExpiration;

  /// No description provided for @lotIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Lot introuvable.'**
  String get lotIntrouvable;

  /// No description provided for @lotTitre.
  ///
  /// In fr, this message translates to:
  /// **'Lot de {designation}'**
  String lotTitre(String designation);

  /// No description provided for @lotNumero.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de lot'**
  String get lotNumero;

  /// No description provided for @lotExpire.
  ///
  /// In fr, this message translates to:
  /// **'{date} (périmé)'**
  String lotExpire(String date);

  /// No description provided for @lotQuantiteAchetee.
  ///
  /// In fr, this message translates to:
  /// **'Quantité achetée'**
  String get lotQuantiteAchetee;

  /// No description provided for @lotQuantiteVendue.
  ///
  /// In fr, this message translates to:
  /// **'Quantité vendue'**
  String get lotQuantiteVendue;

  /// No description provided for @lotQuantiteRestante.
  ///
  /// In fr, this message translates to:
  /// **'Quantité restante'**
  String get lotQuantiteRestante;

  /// No description provided for @lotPrixAchat.
  ///
  /// In fr, this message translates to:
  /// **'Prix d\'achat'**
  String get lotPrixAchat;

  /// No description provided for @lotDateAchat.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'achat'**
  String get lotDateAchat;

  /// No description provided for @lotStockInitial.
  ///
  /// In fr, this message translates to:
  /// **'Stock initial (sans achat)'**
  String get lotStockInitial;

  /// No description provided for @lotEnregistrePar.
  ///
  /// In fr, this message translates to:
  /// **'Enregistré par'**
  String get lotEnregistrePar;

  /// No description provided for @lotVoirProduit.
  ///
  /// In fr, this message translates to:
  /// **'Voir la fiche du produit'**
  String get lotVoirProduit;

  /// No description provided for @lotRetirer.
  ///
  /// In fr, this message translates to:
  /// **'Retirer ce lot'**
  String get lotRetirer;

  /// No description provided for @lotRetirerAide.
  ///
  /// In fr, this message translates to:
  /// **'Lot rappelé ou contrefait : sa quantité restante passe à 0 et il ne peut plus être vendu.'**
  String get lotRetirerAide;

  /// No description provided for @lotRetirerConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Le stock restant de ce lot ({quantite}) ne sera plus vendable. Cette action est définitive et sera inscrite dans le journal d\'audit.'**
  String lotRetirerConfirmation(String quantite);

  /// No description provided for @lotRetirerConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Retirer le lot'**
  String get lotRetirerConfirmer;

  /// No description provided for @lotRetireOk.
  ///
  /// In fr, this message translates to:
  /// **'Lot retiré : son stock est à 0.'**
  String get lotRetireOk;

  /// No description provided for @lotRetireLe.
  ///
  /// In fr, this message translates to:
  /// **'Lot retiré le {date}. Motif : {motif}'**
  String lotRetireLe(String date, String motif);

  /// No description provided for @motifRappel.
  ///
  /// In fr, this message translates to:
  /// **'Lot rappelé (fabricant ou autorité)'**
  String get motifRappel;

  /// No description provided for @motifContrefacon.
  ///
  /// In fr, this message translates to:
  /// **'Produit contrefait'**
  String get motifContrefacon;

  /// No description provided for @motifAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre motif'**
  String get motifAutre;

  /// No description provided for @motifDetails.
  ///
  /// In fr, this message translates to:
  /// **'Précisions (facultatif)'**
  String get motifDetails;

  /// No description provided for @motifDetailsObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Motif (obligatoire)'**
  String get motifDetailsObligatoire;

  /// No description provided for @motifObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez ou écrivez un motif.'**
  String get motifObligatoire;

  /// No description provided for @actionTauxDuJour.
  ///
  /// In fr, this message translates to:
  /// **'Taux du jour saisi'**
  String get actionTauxDuJour;

  /// No description provided for @actionPrixModifieEnCaisse.
  ///
  /// In fr, this message translates to:
  /// **'Prix modifié à la caisse'**
  String get actionPrixModifieEnCaisse;

  /// No description provided for @caisseTitre.
  ///
  /// In fr, this message translates to:
  /// **'Caisse'**
  String get caisseTitre;

  /// No description provided for @caisseRecherche.
  ///
  /// In fr, this message translates to:
  /// **'Désignation ou code-barres, puis Entrée'**
  String get caisseRecherche;

  /// No description provided for @caisseAucunProduit.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit trouvé.'**
  String get caisseAucunProduit;

  /// No description provided for @caissePanierVide.
  ///
  /// In fr, this message translates to:
  /// **'Le panier est vide. Cherchez un produit pour commencer la vente.'**
  String get caissePanierVide;

  /// No description provided for @caisseDetail.
  ///
  /// In fr, this message translates to:
  /// **'Détail ({unite})'**
  String caisseDetail(String unite);

  /// No description provided for @caisseRetirer.
  ///
  /// In fr, this message translates to:
  /// **'Retirer du panier'**
  String get caisseRetirer;

  /// No description provided for @caisseQuantite.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get caisseQuantite;

  /// No description provided for @caisseModifierPrix.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le prix'**
  String get caisseModifierPrix;

  /// No description provided for @caisseNouveauPrix.
  ///
  /// In fr, this message translates to:
  /// **'Prix de vente ({mode})'**
  String caisseNouveauPrix(String mode);

  /// No description provided for @caissePrixManquant.
  ///
  /// In fr, this message translates to:
  /// **'Pas de prix de vente pour cette unité'**
  String get caissePrixManquant;

  /// No description provided for @caissePrixModifie.
  ///
  /// In fr, this message translates to:
  /// **'Prix modifié (inscrit au journal d\'audit)'**
  String get caissePrixModifie;

  /// No description provided for @caisseStockDispo.
  ///
  /// In fr, this message translates to:
  /// **'Stock insuffisant : {quantite} disponible(s)'**
  String caisseStockDispo(String quantite);

  /// No description provided for @caisseTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total : {montant}'**
  String caisseTotal(String montant);

  /// No description provided for @caisseTotalCdf.
  ///
  /// In fr, this message translates to:
  /// **'Soit {montant}'**
  String caisseTotalCdf(String montant);

  /// No description provided for @caisseEncaisser.
  ///
  /// In fr, this message translates to:
  /// **'Encaisser'**
  String get caisseEncaisser;

  /// No description provided for @caisseEchec.
  ///
  /// In fr, this message translates to:
  /// **'La vente n\'a pas été enregistrée : {erreur}'**
  String caisseEchec(String erreur);

  /// No description provided for @caisseErreurQuantite.
  ///
  /// In fr, this message translates to:
  /// **'{designation} : quantité invalide.'**
  String caisseErreurQuantite(String designation);

  /// No description provided for @caisseErreurPrixManquant.
  ///
  /// In fr, this message translates to:
  /// **'{designation} : aucun prix de vente pour cette unité. Renseignez-le dans la fiche produit.'**
  String caisseErreurPrixManquant(String designation);

  /// No description provided for @caisseErreurPrixInterdit.
  ///
  /// In fr, this message translates to:
  /// **'{designation} : vous n\'avez pas le droit de modifier le prix.'**
  String caisseErreurPrixInterdit(String designation);

  /// No description provided for @caisseErreurClient.
  ///
  /// In fr, this message translates to:
  /// **'Vente à crédit : choisissez ou saisissez le client.'**
  String get caisseErreurClient;

  /// No description provided for @caisseErreurReference.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez la référence de la transaction Mobile Money.'**
  String get caisseErreurReference;

  /// No description provided for @caisseErreurPaiement.
  ///
  /// In fr, this message translates to:
  /// **'Paiement refusé : {detail}'**
  String caisseErreurPaiement(String detail);

  /// No description provided for @caisseErreurTaux.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez d\'abord le taux du jour.'**
  String get caisseErreurTaux;

  /// No description provided for @caisseStockInsuffisant.
  ///
  /// In fr, this message translates to:
  /// **'Stock insuffisant pour {designation} : {quantite} disponible(s). Vente refusée.'**
  String caisseStockInsuffisant(String designation, String quantite);

  /// No description provided for @tauxTitre.
  ///
  /// In fr, this message translates to:
  /// **'Taux du jour'**
  String get tauxTitre;

  /// No description provided for @tauxAvantPremiereVente.
  ///
  /// In fr, this message translates to:
  /// **'Aucun taux n\'a été saisi aujourd\'hui. Saisissez le taux USD → CDF avant la première vente.'**
  String get tauxAvantPremiereVente;

  /// No description provided for @tauxInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un taux valide (ex. : 2800).'**
  String get tauxInvalide;

  /// No description provided for @tauxASaisir.
  ///
  /// In fr, this message translates to:
  /// **'Taux du jour à saisir'**
  String get tauxASaisir;

  /// No description provided for @tauxAffiche.
  ///
  /// In fr, this message translates to:
  /// **'Taux : {taux}'**
  String tauxAffiche(String taux);

  /// No description provided for @paiementTitre.
  ///
  /// In fr, this message translates to:
  /// **'Encaissement'**
  String get paiementTitre;

  /// No description provided for @paiementEnUsd.
  ///
  /// In fr, this message translates to:
  /// **'En dollars : {montant}'**
  String paiementEnUsd(String montant);

  /// No description provided for @paiementEnCdf.
  ///
  /// In fr, this message translates to:
  /// **'En francs : {montant}'**
  String paiementEnCdf(String montant);

  /// No description provided for @paiementAPayer.
  ///
  /// In fr, this message translates to:
  /// **'À payer : {montant}'**
  String paiementAPayer(String montant);

  /// No description provided for @paiementEspeces.
  ///
  /// In fr, this message translates to:
  /// **'Espèces'**
  String get paiementEspeces;

  /// No description provided for @paiementMpesa.
  ///
  /// In fr, this message translates to:
  /// **'M-Pesa'**
  String get paiementMpesa;

  /// No description provided for @paiementOrangeMoney.
  ///
  /// In fr, this message translates to:
  /// **'Orange Money'**
  String get paiementOrangeMoney;

  /// No description provided for @paiementAirtelMoney.
  ///
  /// In fr, this message translates to:
  /// **'Airtel Money'**
  String get paiementAirtelMoney;

  /// No description provided for @paiementCredit.
  ///
  /// In fr, this message translates to:
  /// **'Crédit'**
  String get paiementCredit;

  /// No description provided for @paiementMontantRecu.
  ///
  /// In fr, this message translates to:
  /// **'Montant reçu (facultatif)'**
  String get paiementMontantRecu;

  /// No description provided for @paiementARendre.
  ///
  /// In fr, this message translates to:
  /// **'À rendre : {montant}'**
  String paiementARendre(String montant);

  /// No description provided for @paiementManque.
  ///
  /// In fr, this message translates to:
  /// **'Il manque {montant}'**
  String paiementManque(String montant);

  /// No description provided for @paiementReference.
  ///
  /// In fr, this message translates to:
  /// **'Référence de la transaction'**
  String get paiementReference;

  /// No description provided for @paiementReferenceAide.
  ///
  /// In fr, this message translates to:
  /// **'Recopiez la référence du SMS de confirmation.'**
  String get paiementReferenceAide;

  /// No description provided for @paiementClient.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get paiementClient;

  /// No description provided for @paiementNouveauClient.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau client…'**
  String get paiementNouveauClient;

  /// No description provided for @paiementClientNom.
  ///
  /// In fr, this message translates to:
  /// **'Nom du client'**
  String get paiementClientNom;

  /// No description provided for @paiementCreditAide.
  ///
  /// In fr, this message translates to:
  /// **'Une dette sera créée au nom de ce client (module Dettes).'**
  String get paiementCreditAide;

  /// No description provided for @paiementValider.
  ///
  /// In fr, this message translates to:
  /// **'Valider la vente'**
  String get paiementValider;

  /// No description provided for @ordonnanceBadge.
  ///
  /// In fr, this message translates to:
  /// **'ORDONNANCE'**
  String get ordonnanceBadge;

  /// No description provided for @ordonnanceAvertissement.
  ///
  /// In fr, this message translates to:
  /// **'Le panier contient un médicament sur ordonnance : vérifiez l\'ordonnance.'**
  String get ordonnanceAvertissement;

  /// No description provided for @ordonnanceVerifier.
  ///
  /// In fr, this message translates to:
  /// **'Médicament sur ordonnance : vérifiez l\'ordonnance. Noms facultatifs, mais conservés avec la vente.'**
  String get ordonnanceVerifier;

  /// No description provided for @ordonnancePatient.
  ///
  /// In fr, this message translates to:
  /// **'Nom du patient'**
  String get ordonnancePatient;

  /// No description provided for @ordonnancePrescripteur.
  ///
  /// In fr, this message translates to:
  /// **'Nom du prescripteur'**
  String get ordonnancePrescripteur;

  /// No description provided for @venteEnregistree.
  ///
  /// In fr, this message translates to:
  /// **'Vente {numero} enregistrée'**
  String venteEnregistree(String numero);

  /// No description provided for @venteEnregistreeTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total encaissé : {montant}. Le stock a été mis à jour.'**
  String venteEnregistreeTotal(String montant);

  /// No description provided for @venteNouvelle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle vente'**
  String get venteNouvelle;

  /// No description provided for @licenceTitre.
  ///
  /// In fr, this message translates to:
  /// **'Licence requise'**
  String get licenceTitre;

  /// No description provided for @licenceMessage.
  ///
  /// In fr, this message translates to:
  /// **'La version gratuite permet {quota} ventes par mois, et ce quota est atteint. Activez la licence (Paramètres → Licence) pour continuer à vendre.'**
  String licenceMessage(int quota);

  /// No description provided for @boutonFermer.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get boutonFermer;

  /// No description provided for @recuVente.
  ///
  /// In fr, this message translates to:
  /// **'Vente'**
  String get recuVente;

  /// No description provided for @recuDate.
  ///
  /// In fr, this message translates to:
  /// **'Date'**
  String get recuDate;

  /// No description provided for @recuVendeur.
  ///
  /// In fr, this message translates to:
  /// **'Vendeur'**
  String get recuVendeur;

  /// No description provided for @recuClient.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get recuClient;

  /// No description provided for @recuTotal.
  ///
  /// In fr, this message translates to:
  /// **'TOTAL'**
  String get recuTotal;

  /// No description provided for @recuSoit.
  ///
  /// In fr, this message translates to:
  /// **'Soit'**
  String get recuSoit;

  /// No description provided for @recuTaux.
  ///
  /// In fr, this message translates to:
  /// **'Taux'**
  String get recuTaux;

  /// No description provided for @recuPaiement.
  ///
  /// In fr, this message translates to:
  /// **'Paiement'**
  String get recuPaiement;

  /// No description provided for @recuReference.
  ///
  /// In fr, this message translates to:
  /// **'Référence'**
  String get recuReference;

  /// No description provided for @recuPatient.
  ///
  /// In fr, this message translates to:
  /// **'Patient'**
  String get recuPatient;

  /// No description provided for @recuPrescripteur.
  ///
  /// In fr, this message translates to:
  /// **'Prescripteur'**
  String get recuPrescripteur;

  /// No description provided for @recuAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'VENTE ANNULÉE'**
  String get recuAnnulee;

  /// No description provided for @recuMerci.
  ///
  /// In fr, this message translates to:
  /// **'Merci de votre visite !'**
  String get recuMerci;

  /// No description provided for @recuBoite.
  ///
  /// In fr, this message translates to:
  /// **'bte'**
  String get recuBoite;

  /// No description provided for @recuPlaquette.
  ///
  /// In fr, this message translates to:
  /// **'plq'**
  String get recuPlaquette;

  /// No description provided for @recuImprimer.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer le reçu'**
  String get recuImprimer;

  /// No description provided for @recuApercu.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu du reçu'**
  String get recuApercu;

  /// No description provided for @recuImprime.
  ///
  /// In fr, this message translates to:
  /// **'Reçu imprimé.'**
  String get recuImprime;

  /// No description provided for @recuEchec.
  ///
  /// In fr, this message translates to:
  /// **'Impression impossible : {erreur}. La vente est bien enregistrée.'**
  String recuEchec(String erreur);

  /// No description provided for @retourCaisse.
  ///
  /// In fr, this message translates to:
  /// **'Caisse'**
  String get retourCaisse;

  /// No description provided for @ventesDuJour.
  ///
  /// In fr, this message translates to:
  /// **'Ventes du jour'**
  String get ventesDuJour;

  /// No description provided for @ventesAucune.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vente ce jour-là.'**
  String get ventesAucune;

  /// No description provided for @ventesTotalJour.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =0{Aucune vente validée} =1{1 vente validée} other{{nombre} ventes validées}} : {montants}'**
  String ventesTotalJour(int nombre, String montants);

  /// No description provided for @ventesArticles.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =1{1 article} other{{nombre} articles}}'**
  String ventesArticles(int nombre);

  /// No description provided for @venteTitre.
  ///
  /// In fr, this message translates to:
  /// **'Vente {numero}'**
  String venteTitre(String numero);

  /// No description provided for @venteIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Vente introuvable.'**
  String get venteIntrouvable;

  /// No description provided for @venteAnnuleeMotif.
  ///
  /// In fr, this message translates to:
  /// **'Vente annulée. Motif : {motif}'**
  String venteAnnuleeMotif(String motif);

  /// No description provided for @venteAnnuler.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la vente'**
  String get venteAnnuler;

  /// No description provided for @venteAnnuleeOk.
  ///
  /// In fr, this message translates to:
  /// **'Vente annulée : le stock a été remis dans les lots d\'origine.'**
  String get venteAnnuleeOk;

  /// No description provided for @annulationConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'La vente {numero} sera annulée et son stock remis dans les lots d\'origine. L\'action sera inscrite au journal d\'audit.'**
  String annulationConfirmation(String numero);

  /// No description provided for @annulationMotif.
  ///
  /// In fr, this message translates to:
  /// **'Motif de l\'annulation (obligatoire)'**
  String get annulationMotif;

  /// No description provided for @annulationConfirmer.
  ///
  /// In fr, this message translates to:
  /// **'Annuler la vente'**
  String get annulationConfirmer;

  /// No description provided for @annulationInterdite.
  ///
  /// In fr, this message translates to:
  /// **'Seul le propriétaire ou le gérant peut annuler une vente.'**
  String get annulationInterdite;

  /// No description provided for @annulationMotifObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Le motif de l\'annulation est obligatoire.'**
  String get annulationMotifObligatoire;

  /// No description provided for @annulationDejaFaite.
  ///
  /// In fr, this message translates to:
  /// **'Cette vente est déjà annulée.'**
  String get annulationDejaFaite;

  /// No description provided for @dettesTitre.
  ///
  /// In fr, this message translates to:
  /// **'Dettes'**
  String get dettesTitre;

  /// No description provided for @dettesAucune.
  ///
  /// In fr, this message translates to:
  /// **'Aucun client ne doit d\'argent.'**
  String get dettesAucune;

  /// No description provided for @dettesTotal.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =1{1 client débiteur} other{{nombre} clients débiteurs}} — total dû : {montant}'**
  String dettesTotal(int nombre, String montant);

  /// No description provided for @dettesNombre.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =1{1 dette} other{{nombre} dettes}}'**
  String dettesNombre(int nombre);

  /// No description provided for @dettesDepuis.
  ///
  /// In fr, this message translates to:
  /// **'depuis le {date}'**
  String dettesDepuis(String date);

  /// No description provided for @clientIntrouvable.
  ///
  /// In fr, this message translates to:
  /// **'Client introuvable.'**
  String get clientIntrouvable;

  /// No description provided for @detteResteDu.
  ///
  /// In fr, this message translates to:
  /// **'Reste dû : {montant}'**
  String detteResteDu(String montant);

  /// No description provided for @detteRienDu.
  ///
  /// In fr, this message translates to:
  /// **'Ce client ne doit plus rien.'**
  String get detteRienDu;

  /// No description provided for @detteRembourser.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer un remboursement'**
  String get detteRembourser;

  /// No description provided for @detteListe.
  ///
  /// In fr, this message translates to:
  /// **'Dettes'**
  String get detteListe;

  /// No description provided for @detteStatut.
  ///
  /// In fr, this message translates to:
  /// **'{statut, select, en_cours{en cours} payee{payée} annulee{annulée} other{{statut}}}'**
  String detteStatut(String statut);

  /// No description provided for @dettePaye.
  ///
  /// In fr, this message translates to:
  /// **'déjà payé : {montant}'**
  String dettePaye(String montant);

  /// No description provided for @detteRemboursements.
  ///
  /// In fr, this message translates to:
  /// **'Remboursements'**
  String get detteRemboursements;

  /// No description provided for @detteAucunRemboursement.
  ///
  /// In fr, this message translates to:
  /// **'Aucun remboursement.'**
  String get detteAucunRemboursement;

  /// No description provided for @detteMontant.
  ///
  /// In fr, this message translates to:
  /// **'Montant remboursé'**
  String get detteMontant;

  /// No description provided for @detteMontantInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un montant valide.'**
  String get detteMontantInvalide;

  /// No description provided for @detteMontantTropEleve.
  ///
  /// In fr, this message translates to:
  /// **'Le montant dépasse ce qui est dû ({montant}).'**
  String detteMontantTropEleve(String montant);

  /// No description provided for @detteRemboursementOk.
  ///
  /// In fr, this message translates to:
  /// **'Remboursement enregistré. Reste dû : {montant}'**
  String detteRemboursementOk(String montant);

  /// No description provided for @parametresImprimante.
  ///
  /// In fr, this message translates to:
  /// **'Imprimante de reçus'**
  String get parametresImprimante;

  /// No description provided for @parametresImprimanteDescription.
  ///
  /// In fr, this message translates to:
  /// **'Imprimante thermique 58 ou 80 mm de cet appareil (Bluetooth ou USB)'**
  String get parametresImprimanteDescription;

  /// No description provided for @imprimanteAide.
  ///
  /// In fr, this message translates to:
  /// **'Réglage propre à cet appareil : chaque poste choisit son imprimante.'**
  String get imprimanteAide;

  /// No description provided for @imprimanteType.
  ///
  /// In fr, this message translates to:
  /// **'Liaison'**
  String get imprimanteType;

  /// No description provided for @imprimanteAucune.
  ///
  /// In fr, this message translates to:
  /// **'Pas d\'imprimante'**
  String get imprimanteAucune;

  /// No description provided for @imprimanteBluetooth.
  ///
  /// In fr, this message translates to:
  /// **'Bluetooth'**
  String get imprimanteBluetooth;

  /// No description provided for @imprimanteWindows.
  ///
  /// In fr, this message translates to:
  /// **'Imprimante installée (USB)'**
  String get imprimanteWindows;

  /// No description provided for @imprimanteNonChoisie.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez l\'imprimante ci-dessous.'**
  String get imprimanteNonChoisie;

  /// No description provided for @imprimanteChoisie.
  ///
  /// In fr, this message translates to:
  /// **'Imprimante : {nom}'**
  String imprimanteChoisie(String nom);

  /// No description provided for @imprimanteRechercher.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get imprimanteRechercher;

  /// No description provided for @imprimanteAucuneBluetooth.
  ///
  /// In fr, this message translates to:
  /// **'Aucune imprimante appairée. Appairez-la d\'abord dans les réglages Bluetooth du téléphone.'**
  String get imprimanteAucuneBluetooth;

  /// No description provided for @imprimanteAucuneWindows.
  ///
  /// In fr, this message translates to:
  /// **'Aucune imprimante installée. Installez le pilote de l\'imprimante (souvent « Generic / Text Only »).'**
  String get imprimanteAucuneWindows;

  /// No description provided for @imprimanteLargeur.
  ///
  /// In fr, this message translates to:
  /// **'Largeur du papier'**
  String get imprimanteLargeur;

  /// No description provided for @imprimanteAuto.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer le reçu automatiquement après chaque vente'**
  String get imprimanteAuto;

  /// No description provided for @imprimanteAccents.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer les accents'**
  String get imprimanteAccents;

  /// No description provided for @imprimanteAccentsAide.
  ///
  /// In fr, this message translates to:
  /// **'Uniquement si l\'imprimante gère la page de code PC850 ; sinon les accents sont retirés.'**
  String get imprimanteAccentsAide;

  /// No description provided for @imprimanteTest.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer un ticket de test'**
  String get imprimanteTest;

  /// No description provided for @imprimanteArticleTest.
  ///
  /// In fr, this message translates to:
  /// **'Ticket de test'**
  String get imprimanteArticleTest;

  /// No description provided for @produitPerimesBloques.
  ///
  /// In fr, this message translates to:
  /// **'dont périmé : {quantite} (bloqué)'**
  String produitPerimesBloques(String quantite);

  /// No description provided for @lotPerimeBloque.
  ///
  /// In fr, this message translates to:
  /// **'PÉRIMÉ — bloqué à la vente'**
  String get lotPerimeBloque;

  /// No description provided for @lotExpireDans.
  ///
  /// In fr, this message translates to:
  /// **'{jours, plural, =0{Expire aujourd\'hui} =1{Expire demain} other{Expire dans {jours} jours}}'**
  String lotExpireDans(int jours);

  /// No description provided for @caisseExpireLe.
  ///
  /// In fr, this message translates to:
  /// **'expire le {date}'**
  String caisseExpireLe(String date);

  /// No description provided for @alertesCalculLocal.
  ///
  /// In fr, this message translates to:
  /// **'Alertes calculées sur cet appareil, sans internet.'**
  String get alertesCalculLocal;

  /// No description provided for @alertesOngletPeremption.
  ///
  /// In fr, this message translates to:
  /// **'Péremption ({nombre})'**
  String alertesOngletPeremption(int nombre);

  /// No description provided for @alertesOngletStock.
  ///
  /// In fr, this message translates to:
  /// **'Stock bas ({nombre})'**
  String alertesOngletStock(int nombre);

  /// No description provided for @alertesAucunePeremption.
  ///
  /// In fr, this message translates to:
  /// **'Aucun lot n\'expire dans les 3 prochains mois.'**
  String get alertesAucunePeremption;

  /// No description provided for @alertesAucunStockBas.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit sous son seuil d\'alerte.'**
  String get alertesAucunStockBas;

  /// No description provided for @alertePerimeDepuis.
  ///
  /// In fr, this message translates to:
  /// **'{jours, plural, =0{Périmé aujourd\'hui ({date})} =1{Périmé depuis hier ({date})} other{Périmé depuis {jours} jours ({date})}}'**
  String alertePerimeDepuis(String date, int jours);

  /// No description provided for @alerteExpireDans.
  ///
  /// In fr, this message translates to:
  /// **'{jours, plural, =0{Expire aujourd\'hui ({date})} =1{Expire demain ({date})} other{Expire dans {jours} jours ({date})}}'**
  String alerteExpireDans(String date, int jours);

  /// No description provided for @alerteLot.
  ///
  /// In fr, this message translates to:
  /// **'lot {numero}'**
  String alerteLot(String numero);

  /// No description provided for @alerteSeuil.
  ///
  /// In fr, this message translates to:
  /// **'Seuil d\'alerte : {seuil}'**
  String alerteSeuil(String seuil);

  /// No description provided for @tableauPeremption.
  ///
  /// In fr, this message translates to:
  /// **'Lots à surveiller (≤ {mois} mois)'**
  String tableauPeremption(int mois);

  /// No description provided for @tableauDontPerimes.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =1{dont 1 lot périmé} other{dont {nombre} lots périmés}}'**
  String tableauDontPerimes(int nombre);

  /// No description provided for @tableauStockBas.
  ///
  /// In fr, this message translates to:
  /// **'Produits en stock bas'**
  String get tableauStockBas;

  /// No description provided for @requisitionBouton.
  ///
  /// In fr, this message translates to:
  /// **'Liste de réquisition'**
  String get requisitionBouton;

  /// No description provided for @requisitionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Réquisition'**
  String get requisitionTitre;

  /// No description provided for @requisitionAide.
  ///
  /// In fr, this message translates to:
  /// **'Produits en stock bas. Quantité suggérée : de quoi remonter à 2 fois le seuil. Décochez ou ajustez avant d\'envoyer.'**
  String get requisitionAide;

  /// No description provided for @requisitionVide.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit à commander : aucun stock n\'est sous son seuil.'**
  String get requisitionVide;

  /// No description provided for @requisitionDate.
  ///
  /// In fr, this message translates to:
  /// **'Date : {date}'**
  String requisitionDate(String date);

  /// No description provided for @requisitionFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur : {nom}'**
  String requisitionFournisseur(String nom);

  /// No description provided for @requisitionSansFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur non renseigné'**
  String get requisitionSansFournisseur;

  /// No description provided for @requisitionStock.
  ///
  /// In fr, this message translates to:
  /// **'stock : {quantite}'**
  String requisitionStock(String quantite);

  /// No description provided for @requisitionTotal.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =0{Aucun produit sélectionné} =1{1 produit à commander} other{{nombre} produits à commander}}'**
  String requisitionTotal(int nombre);

  /// No description provided for @requisitionBoites.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =1{1 boîte} other{{nombre} boîtes}}'**
  String requisitionBoites(int nombre);

  /// No description provided for @requisitionPlaquettes.
  ///
  /// In fr, this message translates to:
  /// **'{nombre, plural, =1{1 plaquette} other{{nombre} plaquettes}}'**
  String requisitionPlaquettes(int nombre);

  /// No description provided for @requisitionWhatsapp.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer par WhatsApp'**
  String get requisitionWhatsapp;

  /// No description provided for @requisitionImprimer.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer'**
  String get requisitionImprimer;

  /// No description provided for @requisitionCopier.
  ///
  /// In fr, this message translates to:
  /// **'Copier le texte'**
  String get requisitionCopier;

  /// No description provided for @requisitionCopiee.
  ///
  /// In fr, this message translates to:
  /// **'Liste copiée : collez-la dans le message de votre choix.'**
  String get requisitionCopiee;

  /// No description provided for @requisitionWhatsappEchec.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir WhatsApp. Utilisez « Copier le texte ».'**
  String get requisitionWhatsappEchec;

  /// No description provided for @requisitionPasImprimante.
  ///
  /// In fr, this message translates to:
  /// **'Aucune imprimante configurée sur cet appareil (Paramètres → Imprimante de reçus).'**
  String get requisitionPasImprimante;

  /// No description provided for @requisitionApercu.
  ///
  /// In fr, this message translates to:
  /// **'Aperçu du message'**
  String get requisitionApercu;

  /// No description provided for @actionAjustementInventaire.
  ///
  /// In fr, this message translates to:
  /// **'Correction d\'inventaire'**
  String get actionAjustementInventaire;

  /// No description provided for @actionClotureCaisse.
  ///
  /// In fr, this message translates to:
  /// **'Clôture de caisse'**
  String get actionClotureCaisse;

  /// No description provided for @jourPrecedent.
  ///
  /// In fr, this message translates to:
  /// **'Jour précédent'**
  String get jourPrecedent;

  /// No description provided for @jourSuivant.
  ///
  /// In fr, this message translates to:
  /// **'Jour suivant'**
  String get jourSuivant;

  /// No description provided for @aujourdhui.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd\'hui'**
  String get aujourdhui;

  /// No description provided for @journalierDetail.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{Aucune ligne} =1{1 ligne vendue} other{{n} lignes vendues}}'**
  String journalierDetail(int n);

  /// No description provided for @journalierAucuneVente.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vente ce jour-là.'**
  String get journalierAucuneVente;

  /// No description provided for @journalierResume.
  ///
  /// In fr, this message translates to:
  /// **'{ventes, plural, =0{Aucune vente} =1{1 vente} other{{ventes} ventes}} · {annulees, plural, =0{aucune annulée} =1{1 annulée} other{{annulees} annulées}}'**
  String journalierResume(int ventes, int annulees);

  /// No description provided for @colModePaiement.
  ///
  /// In fr, this message translates to:
  /// **'Mode de paiement'**
  String get colModePaiement;

  /// No description provided for @journalierTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total encaissé'**
  String get journalierTotal;

  /// No description provided for @journalierNoteMonnaies.
  ///
  /// In fr, this message translates to:
  /// **'Les montants USD et CDF sont totalisés séparément, sans conversion. Les ventes annulées sont barrées et exclues des totaux.'**
  String get journalierNoteMonnaies;

  /// No description provided for @colHeure.
  ///
  /// In fr, this message translates to:
  /// **'Heure'**
  String get colHeure;

  /// No description provided for @colQuantite.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get colQuantite;

  /// No description provided for @colPrixUnitaire.
  ///
  /// In fr, this message translates to:
  /// **'Prix unitaire'**
  String get colPrixUnitaire;

  /// No description provided for @colTotal.
  ///
  /// In fr, this message translates to:
  /// **'Total'**
  String get colTotal;

  /// No description provided for @inventaireJournalier.
  ///
  /// In fr, this message translates to:
  /// **'Inventaire journalier'**
  String get inventaireJournalier;

  /// No description provided for @inventairePhysique.
  ///
  /// In fr, this message translates to:
  /// **'Inventaire physique'**
  String get inventairePhysique;

  /// No description provided for @inventaireSansEcart.
  ///
  /// In fr, this message translates to:
  /// **'Pas d\'écart'**
  String get inventaireSansEcart;

  /// No description provided for @inventaireCorrige.
  ///
  /// In fr, this message translates to:
  /// **'Stock corrigé : {designation}'**
  String inventaireCorrige(String designation);

  /// No description provided for @inventaireAide.
  ///
  /// In fr, this message translates to:
  /// **'{comptes, plural, =0{Comptez chaque produit en rayon, puis comparez au stock théorique.} =1{1 produit compté.} other{{comptes} produits comptés.}}'**
  String inventaireAide(int comptes);

  /// No description provided for @inventaireTheorique.
  ///
  /// In fr, this message translates to:
  /// **'Théorique : {quantite}'**
  String inventaireTheorique(String quantite);

  /// No description provided for @inventaireCompte.
  ///
  /// In fr, this message translates to:
  /// **'Compté : {quantite}'**
  String inventaireCompte(String quantite);

  /// No description provided for @inventaireEcart.
  ///
  /// In fr, this message translates to:
  /// **'Écart : {ecart}'**
  String inventaireEcart(String ecart);

  /// No description provided for @inventaireCompter.
  ///
  /// In fr, this message translates to:
  /// **'Compter'**
  String get inventaireCompter;

  /// No description provided for @inventaireRecompter.
  ///
  /// In fr, this message translates to:
  /// **'Recompter'**
  String get inventaireRecompter;

  /// No description provided for @inventaireCorriger.
  ///
  /// In fr, this message translates to:
  /// **'Corriger le stock'**
  String get inventaireCorriger;

  /// No description provided for @inventaireConsigne.
  ///
  /// In fr, this message translates to:
  /// **'Comptez uniquement le stock vendable (lots non périmés).'**
  String get inventaireConsigne;

  /// No description provided for @inventaireBoitesPleines.
  ///
  /// In fr, this message translates to:
  /// **'Boîtes pleines'**
  String get inventaireBoitesPleines;

  /// No description provided for @inventairePlaquettesPleines.
  ///
  /// In fr, this message translates to:
  /// **'Plaquettes pleines'**
  String get inventairePlaquettesPleines;

  /// No description provided for @inventaireUnitesSeules.
  ///
  /// In fr, this message translates to:
  /// **'{unite} isolés'**
  String inventaireUnitesSeules(String unite);

  /// No description provided for @motifCasse.
  ///
  /// In fr, this message translates to:
  /// **'Casse'**
  String get motifCasse;

  /// No description provided for @motifPerte.
  ///
  /// In fr, this message translates to:
  /// **'Perte ou vol'**
  String get motifPerte;

  /// No description provided for @motifErreurSaisie.
  ///
  /// In fr, this message translates to:
  /// **'Erreur de saisie'**
  String get motifErreurSaisie;

  /// No description provided for @inventaireExpirationInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez une date d\'expiration valide et non dépassée (MM/AAAA).'**
  String get inventaireExpirationInvalide;

  /// No description provided for @inventaireConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'{designation} : le stock passera de {theorique} à {compte}.'**
  String inventaireConfirmation(
    String designation,
    String theorique,
    String compte,
  );

  /// No description provided for @inventaireExpirationExcedent.
  ///
  /// In fr, this message translates to:
  /// **'Date d\'expiration de l\'excédent (MM/AAAA)'**
  String get inventaireExpirationExcedent;

  /// No description provided for @inventaireAudit.
  ///
  /// In fr, this message translates to:
  /// **'La correction est enregistrée dans le journal d\'audit.'**
  String get inventaireAudit;

  /// No description provided for @clotureTitre.
  ///
  /// In fr, this message translates to:
  /// **'Clôture de caisse'**
  String get clotureTitre;

  /// No description provided for @clotureMontantInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Montant compté illisible.'**
  String get clotureMontantInvalide;

  /// No description provided for @clotureConfirmerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Clôturer la caisse ?'**
  String get clotureConfirmerTitre;

  /// No description provided for @clotureConfirmerTexte.
  ///
  /// In fr, this message translates to:
  /// **'Argent compté : {usd} et {cdf}. La clôture sera définitive.'**
  String clotureConfirmerTexte(String usd, String cdf);

  /// No description provided for @clotureValider.
  ///
  /// In fr, this message translates to:
  /// **'Clôturer la caisse'**
  String get clotureValider;

  /// No description provided for @clotureEnregistree.
  ///
  /// In fr, this message translates to:
  /// **'Clôture enregistrée'**
  String get clotureEnregistree;

  /// No description provided for @clotureEcartUsd.
  ///
  /// In fr, this message translates to:
  /// **'Écart USD : {ecart}'**
  String clotureEcartUsd(String ecart);

  /// No description provided for @clotureEcartCdf.
  ///
  /// In fr, this message translates to:
  /// **'Écart CDF : {ecart}'**
  String clotureEcartCdf(String ecart);

  /// No description provided for @clotureImprimer.
  ///
  /// In fr, this message translates to:
  /// **'Imprimer le ticket'**
  String get clotureImprimer;

  /// No description provided for @clotureHistorique.
  ///
  /// In fr, this message translates to:
  /// **'Clôtures précédentes'**
  String get clotureHistorique;

  /// No description provided for @clotureAucune.
  ///
  /// In fr, this message translates to:
  /// **'Aucune clôture enregistrée.'**
  String get clotureAucune;

  /// No description provided for @cloturePeriode.
  ///
  /// In fr, this message translates to:
  /// **'Depuis le {debut}'**
  String cloturePeriode(String debut);

  /// No description provided for @clotureVentes.
  ///
  /// In fr, this message translates to:
  /// **'{ventes, plural, =0{0 vente} =1{1 vente} other{{ventes} ventes}}{annulees, plural, =0{} =1{ (1 annulée)} other{ ({annulees} annulées)}}'**
  String clotureVentes(int ventes, int annulees);

  /// No description provided for @clotureEspecesUsd.
  ///
  /// In fr, this message translates to:
  /// **'Espèces USD'**
  String get clotureEspecesUsd;

  /// No description provided for @clotureEspecesCdf.
  ///
  /// In fr, this message translates to:
  /// **'Espèces CDF'**
  String get clotureEspecesCdf;

  /// No description provided for @clotureVentesEspeces.
  ///
  /// In fr, this message translates to:
  /// **'Ventes espèces'**
  String get clotureVentesEspeces;

  /// No description provided for @clotureRemboursements.
  ///
  /// In fr, this message translates to:
  /// **'Dettes réglées'**
  String get clotureRemboursements;

  /// No description provided for @clotureAttendu.
  ///
  /// In fr, this message translates to:
  /// **'Attendu'**
  String get clotureAttendu;

  /// No description provided for @clotureCompte.
  ///
  /// In fr, this message translates to:
  /// **'Argent compté'**
  String get clotureCompte;

  /// No description provided for @clotureEcart.
  ///
  /// In fr, this message translates to:
  /// **'Écart'**
  String get clotureEcart;

  /// No description provided for @clotureHorsCaisse.
  ///
  /// In fr, this message translates to:
  /// **'Hors caisse'**
  String get clotureHorsCaisse;

  /// No description provided for @clotureCommentaire.
  ///
  /// In fr, this message translates to:
  /// **'Commentaire'**
  String get clotureCommentaire;

  /// No description provided for @clotureDefinitive.
  ///
  /// In fr, this message translates to:
  /// **'Une fois enregistrée, la clôture ne peut plus être modifiée.'**
  String get clotureDefinitive;

  /// No description provided for @clotureTicketTitre.
  ///
  /// In fr, this message translates to:
  /// **'CLOTURE DE CAISSE'**
  String get clotureTicketTitre;

  /// No description provided for @clotureCaissier.
  ///
  /// In fr, this message translates to:
  /// **'Caissier'**
  String get clotureCaissier;

  /// No description provided for @clotureTicketPeriode.
  ///
  /// In fr, this message translates to:
  /// **'Du {debut} au {fin}'**
  String clotureTicketPeriode(String debut, String fin);

  /// No description provided for @clotureTicketEspeces.
  ///
  /// In fr, this message translates to:
  /// **'ESPECES'**
  String get clotureTicketEspeces;

  /// No description provided for @clotureTicketCompte.
  ///
  /// In fr, this message translates to:
  /// **'Compté'**
  String get clotureTicketCompte;

  /// No description provided for @clotureSignature.
  ///
  /// In fr, this message translates to:
  /// **'Signature :'**
  String get clotureSignature;

  /// No description provided for @boutonSupprimer.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get boutonSupprimer;

  /// No description provided for @moisNoms.
  ///
  /// In fr, this message translates to:
  /// **'janvier,février,mars,avril,mai,juin,juillet,août,septembre,octobre,novembre,décembre'**
  String get moisNoms;

  /// No description provided for @chargeLoyer.
  ///
  /// In fr, this message translates to:
  /// **'Loyer'**
  String get chargeLoyer;

  /// No description provided for @chargeTransport.
  ///
  /// In fr, this message translates to:
  /// **'Transport'**
  String get chargeTransport;

  /// No description provided for @chargeSalaires.
  ///
  /// In fr, this message translates to:
  /// **'Salaires des travailleurs'**
  String get chargeSalaires;

  /// No description provided for @chargeAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get chargeAutre;

  /// No description provided for @chargeAjouter.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une charge'**
  String get chargeAjouter;

  /// No description provided for @chargeMontant.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get chargeMontant;

  /// No description provided for @chargeDate.
  ///
  /// In fr, this message translates to:
  /// **'Date : {date}'**
  String chargeDate(String date);

  /// No description provided for @chargeDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description (facultatif)'**
  String get chargeDescription;

  /// No description provided for @chargeDescriptionRequise.
  ///
  /// In fr, this message translates to:
  /// **'Description (obligatoire)'**
  String get chargeDescriptionRequise;

  /// No description provided for @chargeDescriptionObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez la charge (obligatoire pour « Autre »).'**
  String get chargeDescriptionObligatoire;

  /// No description provided for @chargeMontantInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un montant supérieur à 0.'**
  String get chargeMontantInvalide;

  /// No description provided for @chargeInterdite.
  ///
  /// In fr, this message translates to:
  /// **'Seuls le propriétaire et le gérant gèrent les charges.'**
  String get chargeInterdite;

  /// No description provided for @chargeEnregistree.
  ///
  /// In fr, this message translates to:
  /// **'Charge enregistrée.'**
  String get chargeEnregistree;

  /// No description provided for @chargeSupprimerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette charge ?'**
  String get chargeSupprimerTitre;

  /// No description provided for @financeJour.
  ///
  /// In fr, this message translates to:
  /// **'Jour'**
  String get financeJour;

  /// No description provided for @financeMois.
  ///
  /// In fr, this message translates to:
  /// **'Mois'**
  String get financeMois;

  /// No description provided for @financePrecedent.
  ///
  /// In fr, this message translates to:
  /// **'Période précédente'**
  String get financePrecedent;

  /// No description provided for @financeSuivant.
  ///
  /// In fr, this message translates to:
  /// **'Période suivante'**
  String get financeSuivant;

  /// No description provided for @financeTitreRapport.
  ///
  /// In fr, this message translates to:
  /// **'Rapport financier'**
  String get financeTitreRapport;

  /// No description provided for @financeNombreVentes.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{Aucune vente} =1{1 vente} other{{n} ventes}}'**
  String financeNombreVentes(int n);

  /// No description provided for @financeSansTaux.
  ///
  /// In fr, this message translates to:
  /// **'Aucun taux saisi'**
  String get financeSansTaux;

  /// No description provided for @financeChiffreAffaires.
  ///
  /// In fr, this message translates to:
  /// **'Chiffre d\'affaires (ventes)'**
  String get financeChiffreAffaires;

  /// No description provided for @financeCoutAchat.
  ///
  /// In fr, this message translates to:
  /// **'Coût d\'achat des produits vendus'**
  String get financeCoutAchat;

  /// No description provided for @financeBeneficeBrut.
  ///
  /// In fr, this message translates to:
  /// **'Bénéfice brut'**
  String get financeBeneficeBrut;

  /// No description provided for @financeCharges.
  ///
  /// In fr, this message translates to:
  /// **'Charges de la période'**
  String get financeCharges;

  /// No description provided for @financeGainNet.
  ///
  /// In fr, this message translates to:
  /// **'Gain net'**
  String get financeGainNet;

  /// No description provided for @financeValeurStock.
  ///
  /// In fr, this message translates to:
  /// **'Valeur du stock (prix d\'achat)'**
  String get financeValeurStock;

  /// No description provided for @financeValeurPerimee.
  ///
  /// In fr, this message translates to:
  /// **'Stock périmé (perte, prix d\'achat)'**
  String get financeValeurPerimee;

  /// No description provided for @financeDettes.
  ///
  /// In fr, this message translates to:
  /// **'Dettes clients non payées'**
  String get financeDettes;

  /// No description provided for @financeAujourdhui.
  ///
  /// In fr, this message translates to:
  /// **'Situation actuelle'**
  String get financeAujourdhui;

  /// No description provided for @financeNoteActuel.
  ///
  /// In fr, this message translates to:
  /// **'Valeur du stock et dettes clients : situation actuelle. Montants CDF convertis en USD (ventes au taux de chaque vente, charges au taux de leur jour) ; équivalent CDF au taux indiqué.'**
  String get financeNoteActuel;

  /// No description provided for @financeSansPrixAchat.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 ligne vendue n\'a pas de prix d\'achat : le bénéfice est surestimé.} other{{n} lignes vendues n\'ont pas de prix d\'achat : le bénéfice est surestimé.}}'**
  String financeSansPrixAchat(int n);

  /// No description provided for @financeTauxManquant.
  ///
  /// In fr, this message translates to:
  /// **'Aucun taux du jour n\'a été saisi : des montants en CDF n\'ont pas pu être convertis.'**
  String get financeTauxManquant;

  /// No description provided for @financeGraphiqueTitre.
  ///
  /// In fr, this message translates to:
  /// **'Ventes et bénéfice brut par jour (USD)'**
  String get financeGraphiqueTitre;

  /// No description provided for @financeGraphiqueAide.
  ///
  /// In fr, this message translates to:
  /// **'Touchez un jour pour voir ses chiffres.'**
  String get financeGraphiqueAide;

  /// No description provided for @financeGraphiqueJour.
  ///
  /// In fr, this message translates to:
  /// **'Jour {jour} : ventes {ventes} · bénéfice {benefice}'**
  String financeGraphiqueJour(String jour, String ventes, String benefice);

  /// No description provided for @financeParJour.
  ///
  /// In fr, this message translates to:
  /// **'Détail par jour'**
  String get financeParJour;

  /// No description provided for @financeAucuneVente.
  ///
  /// In fr, this message translates to:
  /// **'Aucune vente ce mois-ci.'**
  String get financeAucuneVente;

  /// No description provided for @financeChargesPeriode.
  ///
  /// In fr, this message translates to:
  /// **'Charges de la période'**
  String get financeChargesPeriode;

  /// No description provided for @financeAucuneCharge.
  ///
  /// In fr, this message translates to:
  /// **'Aucune charge enregistrée pour cette période.'**
  String get financeAucuneCharge;

  /// No description provided for @financeExportPdf.
  ///
  /// In fr, this message translates to:
  /// **'Rapport PDF'**
  String get financeExportPdf;

  /// No description provided for @financeExportExcel.
  ///
  /// In fr, this message translates to:
  /// **'Rapport Excel'**
  String get financeExportExcel;

  /// No description provided for @financeExportOk.
  ///
  /// In fr, this message translates to:
  /// **'Fichier enregistré : {nom}'**
  String financeExportOk(String nom);

  /// No description provided for @financeExportAnnule.
  ///
  /// In fr, this message translates to:
  /// **'Export annulé.'**
  String get financeExportAnnule;

  /// No description provided for @financeGenereLe.
  ///
  /// In fr, this message translates to:
  /// **'Établi le {date}'**
  String financeGenereLe(String date);

  /// No description provided for @financeColLibelle.
  ///
  /// In fr, this message translates to:
  /// **'Libellé'**
  String get financeColLibelle;

  /// No description provided for @financeColUsd.
  ///
  /// In fr, this message translates to:
  /// **'Montant (USD)'**
  String get financeColUsd;

  /// No description provided for @financeColCdf.
  ///
  /// In fr, this message translates to:
  /// **'Équivalent (CDF)'**
  String get financeColCdf;

  /// No description provided for @financeColVentes.
  ///
  /// In fr, this message translates to:
  /// **'Ventes'**
  String get financeColVentes;

  /// No description provided for @financeColNombre.
  ///
  /// In fr, this message translates to:
  /// **'Nb ventes'**
  String get financeColNombre;

  /// No description provided for @financeColType.
  ///
  /// In fr, this message translates to:
  /// **'Type'**
  String get financeColType;

  /// No description provided for @financeColDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get financeColDescription;

  /// No description provided for @financeColMontant.
  ///
  /// In fr, this message translates to:
  /// **'Montant'**
  String get financeColMontant;

  /// No description provided for @financeColDevise.
  ///
  /// In fr, this message translates to:
  /// **'Devise'**
  String get financeColDevise;

  /// No description provided for @financeFeuilleRapport.
  ///
  /// In fr, this message translates to:
  /// **'Rapport'**
  String get financeFeuilleRapport;

  /// No description provided for @financeFeuilleJours.
  ///
  /// In fr, this message translates to:
  /// **'Par jour'**
  String get financeFeuilleJours;

  /// No description provided for @financeFeuilleCharges.
  ///
  /// In fr, this message translates to:
  /// **'Charges'**
  String get financeFeuilleCharges;

  /// No description provided for @inspectionTitre.
  ///
  /// In fr, this message translates to:
  /// **'Rapport d\'inventaire et de lots'**
  String get inspectionTitre;

  /// No description provided for @inspectionPdf.
  ///
  /// In fr, this message translates to:
  /// **'Inventaire et lots (PDF)'**
  String get inspectionPdf;

  /// No description provided for @inspectionExcel.
  ///
  /// In fr, this message translates to:
  /// **'Inventaire et lots (Excel)'**
  String get inspectionExcel;

  /// No description provided for @inspectionFeuille.
  ///
  /// In fr, this message translates to:
  /// **'Lots'**
  String get inspectionFeuille;

  /// No description provided for @inspectionColLot.
  ///
  /// In fr, this message translates to:
  /// **'N° de lot'**
  String get inspectionColLot;

  /// No description provided for @inspectionColExpiration.
  ///
  /// In fr, this message translates to:
  /// **'Expiration'**
  String get inspectionColExpiration;

  /// No description provided for @inspectionColPrixAchat.
  ///
  /// In fr, this message translates to:
  /// **'Prix d\'achat unitaire'**
  String get inspectionColPrixAchat;

  /// No description provided for @inspectionColValeur.
  ///
  /// In fr, this message translates to:
  /// **'Valeur (achat)'**
  String get inspectionColValeur;

  /// No description provided for @inspectionColFournisseur.
  ///
  /// In fr, this message translates to:
  /// **'Fournisseur'**
  String get inspectionColFournisseur;

  /// No description provided for @inspectionColEtat.
  ///
  /// In fr, this message translates to:
  /// **'État'**
  String get inspectionColEtat;

  /// No description provided for @inspectionColUnites.
  ///
  /// In fr, this message translates to:
  /// **'Unités'**
  String get inspectionColUnites;

  /// No description provided for @inspectionPerime.
  ///
  /// In fr, this message translates to:
  /// **'PÉRIMÉ'**
  String get inspectionPerime;

  /// No description provided for @inspectionBientot.
  ///
  /// In fr, this message translates to:
  /// **'Expire dans {mois} mois ou moins'**
  String inspectionBientot(int mois);

  /// No description provided for @inspectionNormal.
  ///
  /// In fr, this message translates to:
  /// **'Normal'**
  String get inspectionNormal;

  /// No description provided for @inspectionResume.
  ///
  /// In fr, this message translates to:
  /// **'{lots, plural, =0{Aucun lot en stock} =1{1 lot en stock} other{{lots} lots en stock}} · {perimes, plural, =0{aucun périmé} =1{1 périmé} other{{perimes} périmés}} · valeur d\'achat : {valeur}'**
  String inspectionResume(int lots, int perimes, String valeur);

  /// No description provided for @syncHorsLigne.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne'**
  String get syncHorsLigne;

  /// No description provided for @syncHorsLigneEnAttente.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne · {n, plural, =1{1 en attente} other{{n} en attente}}'**
  String syncHorsLigneEnAttente(int n);

  /// No description provided for @syncEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation…'**
  String get syncEnCours;

  /// No description provided for @syncAJourInstant.
  ///
  /// In fr, this message translates to:
  /// **'À jour (à l\'instant)'**
  String get syncAJourInstant;

  /// No description provided for @syncAJourMinutes.
  ///
  /// In fr, this message translates to:
  /// **'À jour (il y a {n} min)'**
  String syncAJourMinutes(int n);

  /// No description provided for @syncAJourHeures.
  ///
  /// In fr, this message translates to:
  /// **'À jour (il y a {n} h)'**
  String syncAJourHeures(int n);

  /// No description provided for @syncAJourJours.
  ///
  /// In fr, this message translates to:
  /// **'À jour (il y a {n} j)'**
  String syncAJourJours(int n);

  /// No description provided for @syncErreur.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation refusée'**
  String get syncErreur;

  /// No description provided for @syncToucherPourSynchroniser.
  ///
  /// In fr, this message translates to:
  /// **'Toucher pour synchroniser maintenant'**
  String get syncToucherPourSynchroniser;

  /// No description provided for @setupDejaClient.
  ///
  /// In fr, this message translates to:
  /// **'Vous utilisez déjà PharmaGest ?'**
  String get setupDejaClient;

  /// No description provided for @setupRestaurer.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer une sauvegarde'**
  String get setupRestaurer;

  /// No description provided for @setupPatron.
  ///
  /// In fr, this message translates to:
  /// **'Patron à distance'**
  String get setupPatron;

  /// No description provided for @compteIntroRestaurer.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous avec le compte en ligne du propriétaire : toute la pharmacie (produits, stock, ventes, employés) sera récupérée sur cet appareil.'**
  String get compteIntroRestaurer;

  /// No description provided for @compteIntroPatron.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous avec votre compte de propriétaire pour suivre votre pharmacie en temps réel, en lecture seule.'**
  String get compteIntroPatron;

  /// No description provided for @champEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get champEmail;

  /// No description provided for @champMotDePasse.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get champMotDePasse;

  /// No description provided for @compteSeConnecter.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get compteSeConnecter;

  /// No description provided for @compteCreer.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get compteCreer;

  /// No description provided for @compteChoisirPharmacie.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez la pharmacie'**
  String get compteChoisirPharmacie;

  /// No description provided for @compteRecuperer.
  ///
  /// In fr, this message translates to:
  /// **'Récupérer les données'**
  String get compteRecuperer;

  /// No description provided for @compteRestauration.
  ///
  /// In fr, this message translates to:
  /// **'Récupération des données… Ne fermez pas l\'application.'**
  String get compteRestauration;

  /// No description provided for @compteRetour.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get compteRetour;

  /// No description provided for @erreurCompteIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation non disponible dans cette version de l\'application.'**
  String get erreurCompteIndisponible;

  /// No description provided for @erreurIdentifiants.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect.'**
  String get erreurIdentifiants;

  /// No description provided for @erreurConfirmationEmail.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrez le lien de confirmation reçu par e-mail, puis connectez-vous.'**
  String get erreurConfirmationEmail;

  /// No description provided for @erreurMotDePasseCourt.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe trop faible (au moins 8 caractères).'**
  String get erreurMotDePasseCourt;

  /// No description provided for @erreurNonConnecte.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous d\'abord à votre compte en ligne.'**
  String get erreurNonConnecte;

  /// No description provided for @erreurPharmacieAbsente.
  ///
  /// In fr, this message translates to:
  /// **'Créez d\'abord la pharmacie sur cet appareil.'**
  String get erreurPharmacieAbsente;

  /// No description provided for @erreurCompteAutrePharmacie.
  ///
  /// In fr, this message translates to:
  /// **'Ce compte est déjà lié à une autre pharmacie. Pour la récupérer, utilisez « Restaurer une sauvegarde » sur un appareil neuf.'**
  String get erreurCompteAutrePharmacie;

  /// No description provided for @erreurAppareilNonVide.
  ///
  /// In fr, this message translates to:
  /// **'Cet appareil contient déjà une pharmacie.'**
  String get erreurAppareilNonVide;

  /// No description provided for @erreurAucuneSauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Aucune pharmacie n\'est liée à ce compte.'**
  String get erreurAucuneSauvegarde;

  /// No description provided for @erreurHorsLigne.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion internet. Réessayez plus tard.'**
  String get erreurHorsLigne;

  /// No description provided for @erreurServeurRefus.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur a refusé : {message}'**
  String erreurServeurRefus(String message);

  /// No description provided for @parametresSynchro.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation et sauvegarde'**
  String get parametresSynchro;

  /// No description provided for @parametresSynchroDescription.
  ///
  /// In fr, this message translates to:
  /// **'Compte en ligne, sauvegarde sur le serveur, patron à distance'**
  String get parametresSynchroDescription;

  /// No description provided for @synchroNonDisponible.
  ///
  /// In fr, this message translates to:
  /// **'Cette version de l\'application n\'est reliée à aucun serveur : tout fonctionne hors ligne, sans sauvegarde en ligne.'**
  String get synchroNonDisponible;

  /// No description provided for @synchroIntro.
  ///
  /// In fr, this message translates to:
  /// **'Liez la pharmacie à votre compte en ligne : les données sont sauvegardées sur le serveur et peuvent être restaurées sur un nouvel appareil. Vous pourrez aussi suivre la pharmacie depuis votre téléphone (Patron à distance).'**
  String get synchroIntro;

  /// No description provided for @synchroCompte.
  ///
  /// In fr, this message translates to:
  /// **'Compte : {email}'**
  String synchroCompte(String email);

  /// No description provided for @synchroLier.
  ///
  /// In fr, this message translates to:
  /// **'Lier cette pharmacie et sauvegarder'**
  String get synchroLier;

  /// No description provided for @synchroLiee.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacie liée : sauvegarde automatique activée.'**
  String get synchroLiee;

  /// No description provided for @synchroEnAttente.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 modification en attente d\'envoi} other{{n} modifications en attente d\'envoi}}'**
  String synchroEnAttente(int n);

  /// No description provided for @synchroDerniere.
  ///
  /// In fr, this message translates to:
  /// **'Dernière synchronisation : {date}'**
  String synchroDerniere(String date);

  /// No description provided for @synchroMaintenant.
  ///
  /// In fr, this message translates to:
  /// **'Synchroniser maintenant'**
  String get synchroMaintenant;

  /// No description provided for @synchroDeconnecter.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter du compte en ligne'**
  String get synchroDeconnecter;

  /// No description provided for @synchroPatronAide.
  ///
  /// In fr, this message translates to:
  /// **'Sur votre téléphone : installez PharmaGest, choisissez « Patron à distance » et connectez-vous avec ce compte.'**
  String get synchroPatronAide;

  /// No description provided for @patronTitre.
  ///
  /// In fr, this message translates to:
  /// **'Patron à distance'**
  String get patronTitre;

  /// No description provided for @patronLectureSeule.
  ///
  /// In fr, this message translates to:
  /// **'Lecture seule · données reçues de la pharmacie'**
  String get patronLectureSeule;

  /// No description provided for @patronNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Alertes'**
  String get patronNotifications;

  /// No description provided for @patronNouvelles.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 nouvelle alerte} other{{n} nouvelles alertes}}'**
  String patronNouvelles(int n);

  /// No description provided for @patronAucuneNotification.
  ///
  /// In fr, this message translates to:
  /// **'Aucune alerte ces 7 derniers jours.'**
  String get patronAucuneNotification;

  /// No description provided for @patronMarquerLu.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme lu'**
  String get patronMarquerLu;

  /// No description provided for @patronNouvelleAlerte.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle alerte : {type}'**
  String patronNouvelleAlerte(String type);

  /// No description provided for @notifVenteAnnulee.
  ///
  /// In fr, this message translates to:
  /// **'Vente annulée'**
  String get notifVenteAnnulee;

  /// No description provided for @notifEcartCaisse.
  ///
  /// In fr, this message translates to:
  /// **'Écart de caisse'**
  String get notifEcartCaisse;

  /// No description provided for @notifModificationPrix.
  ///
  /// In fr, this message translates to:
  /// **'Prix modifié'**
  String get notifModificationPrix;

  /// No description provided for @notifMotif.
  ///
  /// In fr, this message translates to:
  /// **'Motif : {motif}'**
  String notifMotif(String motif);

  /// No description provided for @patronVentesJour.
  ///
  /// In fr, this message translates to:
  /// **'Ventes du jour'**
  String get patronVentesJour;

  /// No description provided for @patronNombreVentes.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =0{Aucune vente} =1{1 vente} other{{n} ventes}}'**
  String patronNombreVentes(int n);

  /// No description provided for @patronAnnulees.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 vente annulée} other{{n} ventes annulées}}'**
  String patronAnnulees(int n);

  /// No description provided for @patronEncaissements.
  ///
  /// In fr, this message translates to:
  /// **'Encaissements du jour par mode'**
  String get patronEncaissements;

  /// No description provided for @patronAucunEncaissement.
  ///
  /// In fr, this message translates to:
  /// **'Aucun encaissement aujourd\'hui.'**
  String get patronAucunEncaissement;

  /// No description provided for @patronBenefice.
  ///
  /// In fr, this message translates to:
  /// **'Bénéfice'**
  String get patronBenefice;

  /// No description provided for @patronBeneficeJour.
  ///
  /// In fr, this message translates to:
  /// **'Bénéfice brut du jour'**
  String get patronBeneficeJour;

  /// No description provided for @patronBeneficeMois.
  ///
  /// In fr, this message translates to:
  /// **'Bénéfice brut du mois'**
  String get patronBeneficeMois;

  /// No description provided for @patronGainNetMois.
  ///
  /// In fr, this message translates to:
  /// **'Gain net du mois (après charges)'**
  String get patronGainNetMois;

  /// No description provided for @patronStockBas.
  ///
  /// In fr, this message translates to:
  /// **'Stock bas : {n, plural, =0{aucun produit} =1{1 produit} other{{n} produits}}'**
  String patronStockBas(int n);

  /// No description provided for @patronPeremptions.
  ///
  /// In fr, this message translates to:
  /// **'Péremptions : {n, plural, =0{aucun lot} =1{1 lot} other{{n} lots}}'**
  String patronPeremptions(int n);

  /// No description provided for @patronPerime.
  ///
  /// In fr, this message translates to:
  /// **'périmé'**
  String get patronPerime;

  /// No description provided for @patronDansJours.
  ///
  /// In fr, this message translates to:
  /// **'expire dans {n} j'**
  String patronDansJours(int n);

  /// No description provided for @patronDernieresActions.
  ///
  /// In fr, this message translates to:
  /// **'Dernières actions'**
  String get patronDernieresActions;

  /// No description provided for @produitsNombrePlus.
  ///
  /// In fr, this message translates to:
  /// **'Plus de {n} produits : affinez la recherche ou faites défiler'**
  String produitsNombrePlus(int n);

  /// No description provided for @licenceVersionGratuite.
  ///
  /// In fr, this message translates to:
  /// **'Version gratuite'**
  String get licenceVersionGratuite;

  /// No description provided for @licenceCompteur.
  ///
  /// In fr, this message translates to:
  /// **'{ventes} / {quota} ventes ce mois'**
  String licenceCompteur(int ventes, int quota);

  /// No description provided for @licenceRestantes.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Encore 1 vente possible ce mois} other{Encore {n} ventes possibles ce mois}}'**
  String licenceRestantes(int n);

  /// No description provided for @licenceQuotaAtteint.
  ///
  /// In fr, this message translates to:
  /// **'Quota atteint : activez la licence pour continuer à vendre.'**
  String get licenceQuotaAtteint;

  /// No description provided for @licenceActiveTitre.
  ///
  /// In fr, this message translates to:
  /// **'Licence active'**
  String get licenceActiveTitre;

  /// No description provided for @licenceCleAffichee.
  ///
  /// In fr, this message translates to:
  /// **'Clé : {cle}'**
  String licenceCleAffichee(String cle);

  /// No description provided for @licenceSansEcheance.
  ///
  /// In fr, this message translates to:
  /// **'Sans date de fin'**
  String get licenceSansEcheance;

  /// No description provided for @licenceEcheance.
  ///
  /// In fr, this message translates to:
  /// **'Valable jusqu\'au {date}'**
  String licenceEcheance(String date);

  /// No description provided for @licenceHorsLigne.
  ///
  /// In fr, this message translates to:
  /// **'Le logiciel fonctionne sans internet.'**
  String get licenceHorsLigne;

  /// No description provided for @licenceIntro.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez la clé de licence reçue à l\'achat. Une connexion internet est nécessaire une seule fois, pour la vérifier.'**
  String get licenceIntro;

  /// No description provided for @licenceChampCle.
  ///
  /// In fr, this message translates to:
  /// **'Clé de licence'**
  String get licenceChampCle;

  /// No description provided for @licenceActiver.
  ///
  /// In fr, this message translates to:
  /// **'Activer la licence'**
  String get licenceActiver;

  /// No description provided for @licenceUneSeuleFois.
  ///
  /// In fr, this message translates to:
  /// **'Après l\'activation, plus besoin d\'internet : la licence est enregistrée sur cet appareil et dans la sauvegarde de la pharmacie.'**
  String get licenceUneSeuleFois;

  /// No description provided for @licenceActivee.
  ///
  /// In fr, this message translates to:
  /// **'Licence activée. Merci !'**
  String get licenceActivee;

  /// No description provided for @licenceErreurInterdite.
  ///
  /// In fr, this message translates to:
  /// **'Seul le propriétaire peut activer la licence.'**
  String get licenceErreurInterdite;

  /// No description provided for @licenceErreurFormat.
  ///
  /// In fr, this message translates to:
  /// **'Clé incorrecte. Elle a la forme PHG-XXXX-XXXX-XXXX.'**
  String get licenceErreurFormat;

  /// No description provided for @licenceErreurInconnue.
  ///
  /// In fr, this message translates to:
  /// **'Cette clé n\'existe pas. Vérifiez chaque caractère.'**
  String get licenceErreurInconnue;

  /// No description provided for @licenceErreurDejaUtilisee.
  ///
  /// In fr, this message translates to:
  /// **'Cette clé est déjà utilisée par une autre pharmacie.'**
  String get licenceErreurDejaUtilisee;

  /// No description provided for @licenceErreurDesactivee.
  ///
  /// In fr, this message translates to:
  /// **'Cette clé a été désactivée. Contactez votre vendeur.'**
  String get licenceErreurDesactivee;

  /// No description provided for @licenceErreurExpiree.
  ///
  /// In fr, this message translates to:
  /// **'Cette clé a expiré. Contactez votre vendeur.'**
  String get licenceErreurExpiree;

  /// No description provided for @licenceErreurReponse.
  ///
  /// In fr, this message translates to:
  /// **'Réponse du serveur non valide. Réessayez plus tard.'**
  String get licenceErreurReponse;

  /// No description provided for @licenceErreurIndisponible.
  ///
  /// In fr, this message translates to:
  /// **'L\'activation en ligne n\'est pas disponible dans cette version du logiciel.'**
  String get licenceErreurIndisponible;

  /// No description provided for @licenceErreurHorsLigne.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion internet. Connectez-vous puis réessayez (une seule fois suffit).'**
  String get licenceErreurHorsLigne;

  /// No description provided for @tableauNouvelleVente.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle vente'**
  String get tableauNouvelleVente;

  /// No description provided for @tableauVentesJour.
  ///
  /// In fr, this message translates to:
  /// **'Ventes du jour'**
  String get tableauVentesJour;

  /// No description provided for @tableauSynchronisation.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation'**
  String get tableauSynchronisation;

  /// No description provided for @tableauSyncNonLiee.
  ///
  /// In fr, this message translates to:
  /// **'Les données restent sur cet appareil. Activez la sauvegarde en ligne pour ne rien perdre.'**
  String get tableauSyncNonLiee;

  /// No description provided for @tableauSyncLocale.
  ///
  /// In fr, this message translates to:
  /// **'Version sans serveur : les données restent sur cet appareil. Pensez à la sauvegarde manuelle (Paramètres).'**
  String get tableauSyncLocale;

  /// No description provided for @tableauSyncActiver.
  ///
  /// In fr, this message translates to:
  /// **'Activer'**
  String get tableauSyncActiver;

  /// No description provided for @parametresEnregistres.
  ///
  /// In fr, this message translates to:
  /// **'Modifications enregistrées.'**
  String get parametresEnregistres;

  /// No description provided for @parametresPharmacie.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacie'**
  String get parametresPharmacie;

  /// No description provided for @parametresPharmacieDescription.
  ///
  /// In fr, this message translates to:
  /// **'Nom, adresse et téléphone imprimés sur les reçus'**
  String get parametresPharmacieDescription;

  /// No description provided for @parametresTaux.
  ///
  /// In fr, this message translates to:
  /// **'Taux du jour'**
  String get parametresTaux;

  /// No description provided for @parametresTauxAucun.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore saisi aujourd\'hui'**
  String get parametresTauxAucun;

  /// No description provided for @parametresSeuils.
  ///
  /// In fr, this message translates to:
  /// **'Seuils d\'alerte'**
  String get parametresSeuils;

  /// No description provided for @parametresSeuilsDescription.
  ///
  /// In fr, this message translates to:
  /// **'Péremption et stock bas'**
  String get parametresSeuilsDescription;

  /// No description provided for @parametresSeuilsResume.
  ///
  /// In fr, this message translates to:
  /// **'Péremption : {mois} mois · stock bas : {seuil}'**
  String parametresSeuilsResume(int mois, int seuil);

  /// No description provided for @parametresLangue.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get parametresLangue;

  /// No description provided for @langueTraductionEnCours.
  ///
  /// In fr, this message translates to:
  /// **'Swahili et lingala : traduction en cours, les textes restent en français pour l\'instant.'**
  String get langueTraductionEnCours;

  /// No description provided for @parametresSauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde manuelle'**
  String get parametresSauvegarde;

  /// No description provided for @parametresSauvegardeDescription.
  ///
  /// In fr, this message translates to:
  /// **'Copier toutes les données dans un fichier, ou les restaurer'**
  String get parametresSauvegardeDescription;

  /// No description provided for @pharmacieTitre.
  ///
  /// In fr, this message translates to:
  /// **'Informations de la pharmacie'**
  String get pharmacieTitre;

  /// No description provided for @pharmacieIntro.
  ///
  /// In fr, this message translates to:
  /// **'Elles apparaissent en haut de chaque reçu.'**
  String get pharmacieIntro;

  /// No description provided for @pharmacieNom.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la pharmacie'**
  String get pharmacieNom;

  /// No description provided for @pharmacieNomObligatoire.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est obligatoire.'**
  String get pharmacieNomObligatoire;

  /// No description provided for @pharmacieAdresse.
  ///
  /// In fr, this message translates to:
  /// **'Adresse'**
  String get pharmacieAdresse;

  /// No description provided for @pharmacieTelephone.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get pharmacieTelephone;

  /// No description provided for @seuilsTitre.
  ///
  /// In fr, this message translates to:
  /// **'Seuils d\'alerte'**
  String get seuilsTitre;

  /// No description provided for @seuilsPeremption.
  ///
  /// In fr, this message translates to:
  /// **'Alerte de péremption'**
  String get seuilsPeremption;

  /// No description provided for @seuilsPeremptionAide.
  ///
  /// In fr, this message translates to:
  /// **'Un lot est signalé quand il expire dans moins de :'**
  String get seuilsPeremptionAide;

  /// No description provided for @seuilsMois.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{1 mois} other{{n} mois}}'**
  String seuilsMois(int n);

  /// No description provided for @seuilsStock.
  ///
  /// In fr, this message translates to:
  /// **'Seuil de stock bas proposé'**
  String get seuilsStock;

  /// No description provided for @seuilsStockAide.
  ///
  /// In fr, this message translates to:
  /// **'Valeur proposée pour les nouveaux produits (chaque produit garde son propre seuil).'**
  String get seuilsStockAide;

  /// No description provided for @seuilsStockInvalide.
  ///
  /// In fr, this message translates to:
  /// **'Saisissez un nombre entier (0 ou plus).'**
  String get seuilsStockInvalide;

  /// No description provided for @sauvegardeTitre.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde manuelle'**
  String get sauvegardeTitre;

  /// No description provided for @sauvegardeIntro.
  ///
  /// In fr, this message translates to:
  /// **'Copiez toutes les données (produits, ventes, achats, employés…) dans un fichier, à garder sur une clé USB ou un autre appareil. Faites-le au moins une fois par semaine si la sauvegarde en ligne n\'est pas activée.'**
  String get sauvegardeIntro;

  /// No description provided for @sauvegardeExporter.
  ///
  /// In fr, this message translates to:
  /// **'Créer une sauvegarde'**
  String get sauvegardeExporter;

  /// No description provided for @sauvegardeExporterAide.
  ///
  /// In fr, this message translates to:
  /// **'Enregistre un fichier .pgsauv'**
  String get sauvegardeExporterAide;

  /// No description provided for @sauvegardeExportee.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde enregistrée.'**
  String get sauvegardeExportee;

  /// No description provided for @sauvegardeRestaurer.
  ///
  /// In fr, this message translates to:
  /// **'Restaurer une sauvegarde'**
  String get sauvegardeRestaurer;

  /// No description provided for @sauvegardeRestaurerAide.
  ///
  /// In fr, this message translates to:
  /// **'Remplace les données de cet appareil par celles d\'un fichier .pgsauv'**
  String get sauvegardeRestaurerAide;

  /// No description provided for @sauvegardeRestaurerTitre.
  ///
  /// In fr, this message translates to:
  /// **'Remplacer les données ?'**
  String get sauvegardeRestaurerTitre;

  /// No description provided for @sauvegardeRestaurerConfirmation.
  ///
  /// In fr, this message translates to:
  /// **'Toutes les données de cet appareil seront remplacées par celles du fichier « {fichier} ». Les ventes faites depuis cette sauvegarde seront perdues, sauf si elles sont sur le serveur en ligne.'**
  String sauvegardeRestaurerConfirmation(String fichier);

  /// No description provided for @sauvegardePreteTitre.
  ///
  /// In fr, this message translates to:
  /// **'Restauration prête'**
  String get sauvegardePreteTitre;

  /// No description provided for @sauvegardePrete.
  ///
  /// In fr, this message translates to:
  /// **'Pharmacie « {pharmacie} » : {produits} produits, {ventes} ventes. Fermez puis rouvrez PharmaGest pour terminer la restauration.'**
  String sauvegardePrete(String pharmacie, int produits, int ventes);

  /// No description provided for @sauvegardeEnAttente.
  ///
  /// In fr, this message translates to:
  /// **'Une restauration attend : fermez puis rouvrez PharmaGest pour l\'appliquer.'**
  String get sauvegardeEnAttente;

  /// No description provided for @sauvegardeErreurInterdite.
  ///
  /// In fr, this message translates to:
  /// **'Seul le propriétaire peut sauvegarder ou restaurer les données.'**
  String get sauvegardeErreurInterdite;

  /// No description provided for @sauvegardeErreurFichier.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier n\'est pas une sauvegarde PharmaGest.'**
  String get sauvegardeErreurFichier;

  /// No description provided for @sauvegardeErreurPasPharmaGest.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier ne contient pas de pharmacie PharmaGest valide.'**
  String get sauvegardeErreurPasPharmaGest;

  /// No description provided for @sauvegardeErreurVersion.
  ///
  /// In fr, this message translates to:
  /// **'Cette sauvegarde vient d\'une version plus récente de PharmaGest : mettez d\'abord le logiciel à jour.'**
  String get sauvegardeErreurVersion;

  /// No description provided for @actionActivationLicence.
  ///
  /// In fr, this message translates to:
  /// **'Activation de la licence'**
  String get actionActivationLicence;

  /// No description provided for @actionModificationParametres.
  ///
  /// In fr, this message translates to:
  /// **'Modification des paramètres'**
  String get actionModificationParametres;

  /// No description provided for @actionRestauration.
  ///
  /// In fr, this message translates to:
  /// **'Restauration d\'une sauvegarde'**
  String get actionRestauration;

  /// No description provided for @actionSauvegarde.
  ///
  /// In fr, this message translates to:
  /// **'Sauvegarde manuelle'**
  String get actionSauvegarde;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['fr', 'ln', 'sw'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
    case 'ln':
      return AppLocalizationsLn();
    case 'sw':
      return AppLocalizationsSw();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
