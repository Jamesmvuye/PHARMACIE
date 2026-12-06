// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Lingala (`ln`).
class AppLocalizationsLn extends AppLocalizations {
  AppLocalizationsLn([String locale = 'ln']) : super(locale);

  @override
  String get appTitle => 'PharmaGest';

  @override
  String get menuTitle => 'Menu';

  @override
  String get menuDashboard => 'Tableau de bord';

  @override
  String get menuSales => 'Ventes';

  @override
  String get menuPurchases => 'Achats';

  @override
  String get menuProducts => 'Produits';

  @override
  String get menuInventory => 'Inventaire';

  @override
  String get menuFinance => 'Finances';

  @override
  String get menuAlerts => 'Alertes';

  @override
  String get menuSettings => 'Paramètres';

  @override
  String get menuDeconnexion => 'Changer d\'utilisateur';

  @override
  String get comingSoonBody =>
      'Cet écran sera développé dans une prochaine étape.';

  @override
  String get chargement => 'Chargement…';

  @override
  String get roleProprietaire => 'Propriétaire';

  @override
  String get roleGerant => 'Gérant';

  @override
  String get roleCaissier => 'Caissier';

  @override
  String get roleVendeur => 'Vendeur';

  @override
  String get champNomPharmacie => 'Nom de la pharmacie';

  @override
  String get champVotreNom => 'Votre nom';

  @override
  String get champNom => 'Nom';

  @override
  String get champPin => 'Code PIN (4 à 6 chiffres)';

  @override
  String get champPinConfirmation => 'Confirmez le code PIN';

  @override
  String get champRole => 'Rôle';

  @override
  String get erreurChampObligatoire => 'Ce champ est obligatoire.';

  @override
  String get erreurPinFormat => 'Le code PIN doit contenir 4 à 6 chiffres.';

  @override
  String get erreurPinDifferent => 'Les deux codes PIN ne sont pas identiques.';

  @override
  String get erreurPermission =>
      'Vous n\'avez pas le droit d\'effectuer cette action.';

  @override
  String get erreurSoiMeme =>
      'Vous ne pouvez pas modifier votre propre compte.';

  @override
  String get erreurNomDejaUtilise => 'Un employé actif porte déjà ce nom.';

  @override
  String get erreurDejaConfigure => 'La pharmacie est déjà configurée.';

  @override
  String get erreurIntrouvable => 'Ce compte n\'existe plus.';

  @override
  String erreurInattendue(String message) {
    return 'Une erreur est survenue : $message';
  }

  @override
  String get boutonValider => 'Valider';

  @override
  String get boutonAnnuler => 'Annuler';

  @override
  String get boutonEnregistrer => 'Enregistrer';

  @override
  String get setupTitre => 'Bienvenue dans PharmaGest';

  @override
  String get setupIntro =>
      'Créez le compte du propriétaire. Ces informations restent sur cet appareil et fonctionnent sans internet.';

  @override
  String get setupBouton => 'Créer mon compte';

  @override
  String get connexionTitre => 'Qui êtes-vous ?';

  @override
  String get connexionAucunUtilisateur => 'Aucun utilisateur actif.';

  @override
  String get connexionSaisirPin => 'Saisissez votre code PIN';

  @override
  String get connexionAutreUtilisateur => 'Ce n\'est pas moi';

  @override
  String connexionPinIncorrect(int restants) {
    String _temp0 = intl.Intl.pluralLogic(
      restants,
      locale: localeName,
      other: 'Code PIN incorrect. Il reste $restants essais.',
      one: 'Code PIN incorrect. Il reste 1 essai.',
    );
    return '$_temp0';
  }

  @override
  String connexionBloquee(int secondes) {
    return 'Trop d\'essais. Réessayez dans $secondes s.';
  }

  @override
  String get connexionIndisponible => 'Ce compte est désactivé.';

  @override
  String get parametresEmployes => 'Employés';

  @override
  String get parametresEmployesDescription =>
      'Ajouter, désactiver, changer le rôle';

  @override
  String get parametresJournal => 'Journal d\'audit';

  @override
  String get parametresJournalDescription =>
      'Prix, suppressions, annulations, stock';

  @override
  String get parametresLicence => 'Licence';

  @override
  String get parametresLicenceDescription => 'Activer la version complète';

  @override
  String get retourParametres => 'Paramètres';

  @override
  String get employesAjouter => 'Ajouter un employé';

  @override
  String get employesChangerRole => 'Changer le rôle';

  @override
  String get employesDesactiver => 'Désactiver';

  @override
  String get employesReactiver => 'Réactiver';

  @override
  String get employesInactif => 'Inactif';

  @override
  String get employesVous => 'C\'est vous';

  @override
  String employesConfirmerDesactivation(String nom) {
    return 'Désactiver $nom ? Cette personne ne pourra plus se connecter.';
  }

  @override
  String get journalDu => 'Du';

  @override
  String get journalAu => 'Au';

  @override
  String get journalUtilisateur => 'Utilisateur';

  @override
  String get journalTous => 'Tous';

  @override
  String get journalReinitialiser => 'Réinitialiser';

  @override
  String get journalAucuneEntree => 'Aucune opération pour ces filtres.';

  @override
  String get journalAvant => 'Avant';

  @override
  String get journalApres => 'Après';

  @override
  String get journalSysteme => 'Système';

  @override
  String journalLimite(int nombre) {
    return 'Les $nombre opérations les plus récentes sont affichées. Affinez les filtres pour voir plus loin.';
  }

  @override
  String get actionCreation => 'Création';

  @override
  String get actionModificationPrix => 'Modification de prix';

  @override
  String get actionSuppression => 'Suppression';

  @override
  String get actionAnnulation => 'Annulation';

  @override
  String get actionModificationStock => 'Mouvement de stock';

  @override
  String get actionChangementRole => 'Changement de rôle';

  @override
  String get actionActivation => 'Réactivation';

  @override
  String get actionDesactivation => 'Désactivation';

  @override
  String get actionChangementPin => 'Changement de code PIN';

  @override
  String get actionConnexion => 'Connexion';

  @override
  String get produitsRecherche => 'Rechercher un produit (désignation)';

  @override
  String get produitsNouveau => 'Nouveau produit';

  @override
  String get produitsCategories => 'Catégories';

  @override
  String get produitsImporter => 'Importer Excel / CSV';

  @override
  String get produitsToutesCategories => 'Toutes les catégories';

  @override
  String get produitsAucun =>
      'Aucun produit. Ajoutez-en un ou importez votre fichier Excel.';

  @override
  String produitsAucunResultat(String texte) {
    return 'Aucun produit ne correspond à « $texte ».';
  }

  @override
  String produitsNombre(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n produits',
      one: '1 produit',
      zero: 'Aucun produit',
    );
    return '$_temp0';
  }

  @override
  String get retourProduits => 'Produits';

  @override
  String get colCategorie => 'Catégorie';

  @override
  String get colDesignation => 'Désignation';

  @override
  String get colFormeDosage => 'Forme / Dosage';

  @override
  String get colStock => 'Stock disponible';

  @override
  String get colPrix => 'Prix de vente';

  @override
  String get colExpiration => 'Prochaine expiration';

  @override
  String get stockRupture => 'Rupture';

  @override
  String quantiteBoites(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n boîtes',
      one: '1 boîte',
    );
    return '$_temp0';
  }

  @override
  String quantitePlaquettes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n plaquettes',
      one: '1 plaquette',
    );
    return '$_temp0';
  }

  @override
  String prixParBoite(String prix) {
    return '$prix / boîte';
  }

  @override
  String prixParPlaquette(String prix) {
    return '$prix / plaquette';
  }

  @override
  String prixParUnite(String prix, String unite) {
    return '$prix / $unite';
  }

  @override
  String get ficheTitreNouveau => 'Nouveau produit';

  @override
  String get ficheTitreModifier => 'Modifier le produit';

  @override
  String get ficheSectionIdentification => 'Identification';

  @override
  String get ficheSectionConditionnement =>
      'Conditionnement et unités de vente';

  @override
  String get ficheSectionPrix => 'Prix de vente';

  @override
  String get ficheSectionStock => 'Stock (calculé à partir des lots)';

  @override
  String get champDesignation => 'Désignation (nom du produit) *';

  @override
  String get champCategorie => 'Catégorie';

  @override
  String get aucuneCategorie => 'Aucune catégorie';

  @override
  String get champForme => 'Forme (comprimé, sirop, injectable…)';

  @override
  String get champDosage => 'Dosage (ex. 500 mg)';

  @override
  String get champReference => 'Référence (facultatif)';

  @override
  String get champCodeBarre => 'Code-barres (facultatif)';

  @override
  String get champSurOrdonnance => 'Vendu sur ordonnance';

  @override
  String get champNomUnite => 'Plus petite unité (comprimé, flacon…)';

  @override
  String get champAvecPlaquettes => 'La boîte contient des plaquettes';

  @override
  String get champPlaquettesParBoite => 'Plaquettes par boîte';

  @override
  String get champUnitesParPlaquette => 'Unités par plaquette';

  @override
  String get champUnitesParBoite => 'Unités par boîte';

  @override
  String resumeBoite(String detail) {
    return '1 boîte = $detail';
  }

  @override
  String get champDevise => 'Devise des prix';

  @override
  String get champPrixBoite => 'Prix d\'une boîte';

  @override
  String get champVentePlaquette => 'Vendu aussi à la plaquette';

  @override
  String get champPrixPlaquette => 'Prix d\'une plaquette';

  @override
  String get champVenteDetail => 'Vendu aussi au détail (à l\'unité)';

  @override
  String get champPrixUnite => 'Prix d\'une unité';

  @override
  String get champUniteVente => 'Unité de vente habituelle';

  @override
  String get uniteBoite => 'Boîte';

  @override
  String get unitePlaquette => 'Plaquette';

  @override
  String get uniteDetail => 'Unité (détail)';

  @override
  String get champSeuil =>
      'Seuil d\'alerte (dans l\'unité de vente habituelle)';

  @override
  String get erreurNombreInvalide => 'Nombre entier positif attendu.';

  @override
  String get erreurMontantInvalide => 'Montant invalide (ex. 3,50).';

  @override
  String get erreurDesignationVide => 'La désignation est obligatoire.';

  @override
  String get erreurCodeBarreDejaUtilise =>
      'Ce code-barres est déjà utilisé par un autre produit.';

  @override
  String get erreurConditionnement => 'Conditionnement incohérent.';

  @override
  String get erreurNomCategorieVide =>
      'Le nom de la catégorie est obligatoire.';

  @override
  String get erreurCategorieExiste => 'Cette catégorie existe déjà.';

  @override
  String get ficheEnregistre => 'Produit enregistré.';

  @override
  String get ficheSupprimer => 'Supprimer le produit';

  @override
  String ficheConfirmerSuppression(String nom) {
    return 'Supprimer « $nom » ? Il disparaîtra des listes ; l\'historique est conservé.';
  }

  @override
  String get ficheAucunLot =>
      'Aucun lot en stock. Le stock s\'ajoute par les achats.';

  @override
  String ficheLot(String numero, String date, String quantite) {
    return 'Lot $numero · expire le $date · $quantite';
  }

  @override
  String get ficheProduitIntrouvable => 'Produit introuvable.';

  @override
  String ficheStockTotal(String quantite) {
    return 'Stock disponible : $quantite';
  }

  @override
  String get categoriesAjouter => 'Ajouter une catégorie';

  @override
  String get categoriesNom => 'Nom de la catégorie';

  @override
  String get categoriesRenommer => 'Renommer';

  @override
  String get categoriesSupprimer => 'Supprimer';

  @override
  String categoriesConfirmerSuppression(String nom) {
    return 'Supprimer la catégorie « $nom » ? Ses produits resteront, sans catégorie.';
  }

  @override
  String get categoriesAucune => 'Aucune catégorie pour l\'instant.';

  @override
  String get importTitre => 'Importer une liste de produits';

  @override
  String get importIntro =>
      'Choisissez votre fichier Excel (.xlsx) ou CSV. Vous indiquerez ensuite quelle colonne correspond à quel champ. Le stock ne s\'importe pas : il s\'ajoute par les achats (lots).';

  @override
  String get importChoisir => 'Choisir un fichier';

  @override
  String get importFormatNonSupporte =>
      'Format non lisible. Ouvrez le fichier dans Excel et enregistrez-le en .xlsx ou .csv.';

  @override
  String get importFichierVide => 'Le fichier ne contient aucune donnée.';

  @override
  String get importFeuille => 'Feuille';

  @override
  String get importEntetes =>
      'La première ligne contient les titres des colonnes';

  @override
  String get importCorrespondance => 'Correspondance des colonnes';

  @override
  String get importIgnorer => '— Ne pas importer —';

  @override
  String importColonne(String lettre) {
    return 'Colonne $lettre';
  }

  @override
  String get importDeviseDefaut =>
      'Devise des prix (si le fichier ne la précise pas)';

  @override
  String get importDoublons => 'Si un produit existe déjà (même désignation)';

  @override
  String get importDoublonsIgnorer => 'Ne pas le modifier';

  @override
  String get importDoublonsMettreAJour =>
      'Mettre à jour ses informations et ses prix';

  @override
  String get importApercu => 'Aperçu';

  @override
  String importResume(int valides, int erreurs) {
    return '$valides produit(s) prêt(s) à importer · $erreurs ligne(s) avec erreur';
  }

  @override
  String get importErreursTitre => 'Lignes qui ne seront pas importées';

  @override
  String importLigneErreur(int ligne, String message) {
    return 'Ligne $ligne : $message';
  }

  @override
  String get erreurImportDesignationVide => 'désignation vide (obligatoire)';

  @override
  String erreurImportNombre(String valeur, String champ) {
    return '« $valeur » n\'est pas valide ($champ)';
  }

  @override
  String erreurImportConditionnement(String valeur) {
    return 'unités par boîte et par plaquette incohérentes ($valeur)';
  }

  @override
  String get importDesignationObligatoire =>
      'Choisissez la colonne qui contient la désignation (obligatoire).';

  @override
  String importLancer(int n) {
    return 'Importer $n produit(s)';
  }

  @override
  String get importTermine => 'Import terminé';

  @override
  String importRapport(int crees, int misAJour, int ignores, int categories) {
    return '$crees créé(s) · $misAJour mis à jour · $ignores ignoré(s) · $categories catégorie(s) créée(s)';
  }

  @override
  String get importVoirProduits => 'Voir les produits';

  @override
  String get importAutreFichier => 'Choisir un autre fichier';

  @override
  String get ciDesignation => 'Désignation';

  @override
  String get ciCategorie => 'Catégorie';

  @override
  String get ciForme => 'Forme';

  @override
  String get ciDosage => 'Dosage';

  @override
  String get ciReference => 'Référence';

  @override
  String get ciCodeBarre => 'Code-barres';

  @override
  String get ciSurOrdonnance => 'Sur ordonnance (oui/non)';

  @override
  String get ciNomUnite => 'Unité (comprimé, flacon…)';

  @override
  String get ciUnitesParBoite => 'Unités par boîte';

  @override
  String get ciUnitesParPlaquette => 'Unités par plaquette';

  @override
  String get ciPrixBoite => 'Prix de vente boîte';

  @override
  String get ciPrixPlaquette => 'Prix de vente plaquette';

  @override
  String get ciPrixUnite => 'Prix de vente unité';

  @override
  String get ciDevise => 'Devise';

  @override
  String get ciSeuil => 'Seuil d\'alerte';

  @override
  String get actionRetraitLot => 'Retrait de lot';

  @override
  String get retourAchats => 'Achats';

  @override
  String get achatNouveau => 'Nouvel achat';

  @override
  String get achatSectionFournisseur => 'Fournisseur';

  @override
  String get achatFournisseur => 'Choisir un fournisseur';

  @override
  String get achatSansFournisseur => 'Aucun fournisseur';

  @override
  String get fournisseurNouveau => 'Nouveau fournisseur';

  @override
  String get fournisseurNom => 'Nom du fournisseur *';

  @override
  String get fournisseurTelephone => 'Téléphone (facultatif)';

  @override
  String fournisseurNouveauChoisi(String nom) {
    return '$nom (nouveau fournisseur)';
  }

  @override
  String achatSectionLignes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Produits achetés ($n lignes)',
      one: 'Produits achetés (1 ligne)',
      zero: 'Produits achetés',
    );
    return '$_temp0';
  }

  @override
  String get achatAucuneLigne => 'Aucune ligne. Ajoutez les produits reçus.';

  @override
  String get achatAjouterLigne => 'Ajouter une ligne';

  @override
  String achatTotal(String total) {
    return 'Total : $total';
  }

  @override
  String get achatTotalLigne => 'total';

  @override
  String achatLot(String numero) {
    return 'lot $numero';
  }

  @override
  String achatExpire(String date) {
    return 'expire le $date';
  }

  @override
  String get achatProduitNouveau => 'nouveau produit';

  @override
  String get achatRetirerLigne => 'Retirer cette ligne';

  @override
  String get achatCommentaire => 'Commentaire (n° de facture…, facultatif)';

  @override
  String get achatValider => 'Valider l\'achat';

  @override
  String get achatValiderAide =>
      'À la validation, chaque ligne crée un lot et le stock augmente. Tout est enregistré d\'un seul bloc : en cas d\'erreur, rien n\'est enregistré.';

  @override
  String get achatEnregistre => 'Achat enregistré : le stock est mis à jour.';

  @override
  String achatEchec(String erreur) {
    return 'L\'achat n\'a pas été enregistré (rien n\'a été modifié) : $erreur';
  }

  @override
  String achatErreurLigne(int ligne, String texte) {
    return 'Ligne $ligne : $texte';
  }

  @override
  String get erreurAchatAucuneLigne => 'Ajoutez au moins une ligne.';

  @override
  String get erreurAchatQuantite =>
      'Quantité invalide (nombre entier supérieur à 0).';

  @override
  String get erreurAchatPrix => 'Prix d\'achat invalide.';

  @override
  String get erreurAchatPerime => 'Ce lot est déjà périmé.';

  @override
  String get erreurAchatNomFournisseur =>
      'Le nom du fournisseur est obligatoire.';

  @override
  String get erreurDateExpiration => 'Date invalide : jj/mm/aaaa ou mm/aaaa.';

  @override
  String get ligneTitreAjout => 'Ajouter une ligne';

  @override
  String get ligneTitreModif => 'Modifier la ligne';

  @override
  String get ligneAjouter => 'Ajouter';

  @override
  String get ligneRechercheProduit => 'Produit (tapez la désignation)';

  @override
  String ligneCreerProduit(String nom) {
    return 'Créer le produit « $nom »';
  }

  @override
  String get ligneCreerProduitAide =>
      'Seule la désignation est nécessaire ; complétez la fiche plus tard.';

  @override
  String get ligneChangerProduit => 'Changer';

  @override
  String get ligneNouveauProduit =>
      'Nouveau produit : il sera créé à la validation de l\'achat.';

  @override
  String get ligneUnitesParBoite => 'Unités par boîte (facultatif, ex. 30)';

  @override
  String ligneEnBoites(int n) {
    return 'Boîtes (de $n)';
  }

  @override
  String ligneEnUnites(String unite) {
    return 'Unités ($unite)';
  }

  @override
  String get ligneQuantiteBoites => 'Nombre de boîtes *';

  @override
  String ligneQuantiteUnites(String unite) {
    return 'Nombre d\'unités ($unite) *';
  }

  @override
  String get lignePrixBoite => 'Prix d\'achat d\'une boîte *';

  @override
  String lignePrixUnite(String unite) {
    return 'Prix d\'achat d\'une unité ($unite) *';
  }

  @override
  String get ligneNumeroLot => 'Numéro de lot (facultatif)';

  @override
  String get ligneExpiration => 'Date d\'expiration *';

  @override
  String get ligneExpirationAide => 'jj/mm/aaaa ou mm/aaaa';

  @override
  String get ligneCalendrier => 'Choisir dans le calendrier';

  @override
  String ligneResume(String quantite, String total) {
    return '= $quantite · total $total';
  }

  @override
  String get filtreAchat => 'Achat';

  @override
  String get filtreVente => 'Vente';

  @override
  String get filtreTous => 'Tous';

  @override
  String get venteAnnulee => 'ANNULÉE';

  @override
  String get historiqueVide =>
      'Aucun mouvement. Enregistrez un achat pour ajouter du stock.';

  @override
  String historiqueNombre(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lignes',
      one: '1 ligne',
    );
    return '$_temp0';
  }

  @override
  String get colVendeur => 'Vendeur';

  @override
  String get colFournisseur => 'Fournisseur';

  @override
  String get colDate => 'Date';

  @override
  String get colPrixLigne => 'Prix';

  @override
  String get colQuantiteTotale => 'Quantité totale';

  @override
  String get colCommentaire => 'Commentaire';

  @override
  String get colDateExpiration => 'Date d\'expiration';

  @override
  String get lotIntrouvable => 'Lot introuvable.';

  @override
  String lotTitre(String designation) {
    return 'Lot de $designation';
  }

  @override
  String get lotNumero => 'Numéro de lot';

  @override
  String lotExpire(String date) {
    return '$date (périmé)';
  }

  @override
  String get lotQuantiteAchetee => 'Quantité achetée';

  @override
  String get lotQuantiteVendue => 'Quantité vendue';

  @override
  String get lotQuantiteRestante => 'Quantité restante';

  @override
  String get lotPrixAchat => 'Prix d\'achat';

  @override
  String get lotDateAchat => 'Date d\'achat';

  @override
  String get lotStockInitial => 'Stock initial (sans achat)';

  @override
  String get lotEnregistrePar => 'Enregistré par';

  @override
  String get lotVoirProduit => 'Voir la fiche du produit';

  @override
  String get lotRetirer => 'Retirer ce lot';

  @override
  String get lotRetirerAide =>
      'Lot rappelé ou contrefait : sa quantité restante passe à 0 et il ne peut plus être vendu.';

  @override
  String lotRetirerConfirmation(String quantite) {
    return 'Le stock restant de ce lot ($quantite) ne sera plus vendable. Cette action est définitive et sera inscrite dans le journal d\'audit.';
  }

  @override
  String get lotRetirerConfirmer => 'Retirer le lot';

  @override
  String get lotRetireOk => 'Lot retiré : son stock est à 0.';

  @override
  String lotRetireLe(String date, String motif) {
    return 'Lot retiré le $date. Motif : $motif';
  }

  @override
  String get motifRappel => 'Lot rappelé (fabricant ou autorité)';

  @override
  String get motifContrefacon => 'Produit contrefait';

  @override
  String get motifAutre => 'Autre motif';

  @override
  String get motifDetails => 'Précisions (facultatif)';

  @override
  String get motifDetailsObligatoire => 'Motif (obligatoire)';

  @override
  String get motifObligatoire => 'Choisissez ou écrivez un motif.';

  @override
  String get actionTauxDuJour => 'Taux du jour saisi';

  @override
  String get actionPrixModifieEnCaisse => 'Prix modifié à la caisse';

  @override
  String get caisseTitre => 'Caisse';

  @override
  String get caisseRecherche => 'Désignation ou code-barres, puis Entrée';

  @override
  String get caisseAucunProduit => 'Aucun produit trouvé.';

  @override
  String get caissePanierVide =>
      'Le panier est vide. Cherchez un produit pour commencer la vente.';

  @override
  String caisseDetail(String unite) {
    return 'Détail ($unite)';
  }

  @override
  String get caisseRetirer => 'Retirer du panier';

  @override
  String get caisseQuantite => 'Quantité';

  @override
  String get caisseModifierPrix => 'Modifier le prix';

  @override
  String caisseNouveauPrix(String mode) {
    return 'Prix de vente ($mode)';
  }

  @override
  String get caissePrixManquant => 'Pas de prix de vente pour cette unité';

  @override
  String get caissePrixModifie => 'Prix modifié (inscrit au journal d\'audit)';

  @override
  String caisseStockDispo(String quantite) {
    return 'Stock insuffisant : $quantite disponible(s)';
  }

  @override
  String caisseTotal(String montant) {
    return 'Total : $montant';
  }

  @override
  String caisseTotalCdf(String montant) {
    return 'Soit $montant';
  }

  @override
  String get caisseEncaisser => 'Encaisser';

  @override
  String caisseEchec(String erreur) {
    return 'La vente n\'a pas été enregistrée : $erreur';
  }

  @override
  String caisseErreurQuantite(String designation) {
    return '$designation : quantité invalide.';
  }

  @override
  String caisseErreurPrixManquant(String designation) {
    return '$designation : aucun prix de vente pour cette unité. Renseignez-le dans la fiche produit.';
  }

  @override
  String caisseErreurPrixInterdit(String designation) {
    return '$designation : vous n\'avez pas le droit de modifier le prix.';
  }

  @override
  String get caisseErreurClient =>
      'Vente à crédit : choisissez ou saisissez le client.';

  @override
  String get caisseErreurReference =>
      'Saisissez la référence de la transaction Mobile Money.';

  @override
  String caisseErreurPaiement(String detail) {
    return 'Paiement refusé : $detail';
  }

  @override
  String get caisseErreurTaux => 'Saisissez d\'abord le taux du jour.';

  @override
  String caisseStockInsuffisant(String designation, String quantite) {
    return 'Stock insuffisant pour $designation : $quantite disponible(s). Vente refusée.';
  }

  @override
  String get tauxTitre => 'Taux du jour';

  @override
  String get tauxAvantPremiereVente =>
      'Aucun taux n\'a été saisi aujourd\'hui. Saisissez le taux USD → CDF avant la première vente.';

  @override
  String get tauxInvalide => 'Saisissez un taux valide (ex. : 2800).';

  @override
  String get tauxASaisir => 'Taux du jour à saisir';

  @override
  String tauxAffiche(String taux) {
    return 'Taux : $taux';
  }

  @override
  String get paiementTitre => 'Encaissement';

  @override
  String paiementEnUsd(String montant) {
    return 'En dollars : $montant';
  }

  @override
  String paiementEnCdf(String montant) {
    return 'En francs : $montant';
  }

  @override
  String paiementAPayer(String montant) {
    return 'À payer : $montant';
  }

  @override
  String get paiementEspeces => 'Espèces';

  @override
  String get paiementMpesa => 'M-Pesa';

  @override
  String get paiementOrangeMoney => 'Orange Money';

  @override
  String get paiementAirtelMoney => 'Airtel Money';

  @override
  String get paiementCredit => 'Crédit';

  @override
  String get paiementMontantRecu => 'Montant reçu (facultatif)';

  @override
  String paiementARendre(String montant) {
    return 'À rendre : $montant';
  }

  @override
  String paiementManque(String montant) {
    return 'Il manque $montant';
  }

  @override
  String get paiementReference => 'Référence de la transaction';

  @override
  String get paiementReferenceAide =>
      'Recopiez la référence du SMS de confirmation.';

  @override
  String get paiementClient => 'Client';

  @override
  String get paiementNouveauClient => 'Nouveau client…';

  @override
  String get paiementClientNom => 'Nom du client';

  @override
  String get paiementCreditAide =>
      'Une dette sera créée au nom de ce client (module Dettes).';

  @override
  String get paiementValider => 'Valider la vente';

  @override
  String get ordonnanceBadge => 'ORDONNANCE';

  @override
  String get ordonnanceAvertissement =>
      'Le panier contient un médicament sur ordonnance : vérifiez l\'ordonnance.';

  @override
  String get ordonnanceVerifier =>
      'Médicament sur ordonnance : vérifiez l\'ordonnance. Noms facultatifs, mais conservés avec la vente.';

  @override
  String get ordonnancePatient => 'Nom du patient';

  @override
  String get ordonnancePrescripteur => 'Nom du prescripteur';

  @override
  String venteEnregistree(String numero) {
    return 'Vente $numero enregistrée';
  }

  @override
  String venteEnregistreeTotal(String montant) {
    return 'Total encaissé : $montant. Le stock a été mis à jour.';
  }

  @override
  String get venteNouvelle => 'Nouvelle vente';

  @override
  String get licenceTitre => 'Licence requise';

  @override
  String licenceMessage(int quota) {
    return 'La version gratuite permet $quota ventes par mois, et ce quota est atteint. Activez la licence (Paramètres → Licence) pour continuer à vendre.';
  }

  @override
  String get boutonFermer => 'Fermer';

  @override
  String get recuVente => 'Vente';

  @override
  String get recuDate => 'Date';

  @override
  String get recuVendeur => 'Vendeur';

  @override
  String get recuClient => 'Client';

  @override
  String get recuTotal => 'TOTAL';

  @override
  String get recuSoit => 'Soit';

  @override
  String get recuTaux => 'Taux';

  @override
  String get recuPaiement => 'Paiement';

  @override
  String get recuReference => 'Référence';

  @override
  String get recuPatient => 'Patient';

  @override
  String get recuPrescripteur => 'Prescripteur';

  @override
  String get recuAnnulee => 'VENTE ANNULÉE';

  @override
  String get recuMerci => 'Merci de votre visite !';

  @override
  String get recuBoite => 'bte';

  @override
  String get recuPlaquette => 'plq';

  @override
  String get recuImprimer => 'Imprimer le reçu';

  @override
  String get recuApercu => 'Aperçu du reçu';

  @override
  String get recuImprime => 'Reçu imprimé.';

  @override
  String recuEchec(String erreur) {
    return 'Impression impossible : $erreur. La vente est bien enregistrée.';
  }

  @override
  String get retourCaisse => 'Caisse';

  @override
  String get ventesDuJour => 'Ventes du jour';

  @override
  String get ventesAucune => 'Aucune vente ce jour-là.';

  @override
  String ventesTotalJour(int nombre, String montants) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre ventes validées',
      one: '1 vente validée',
      zero: 'Aucune vente validée',
    );
    return '$_temp0 : $montants';
  }

  @override
  String ventesArticles(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre articles',
      one: '1 article',
    );
    return '$_temp0';
  }

  @override
  String venteTitre(String numero) {
    return 'Vente $numero';
  }

  @override
  String get venteIntrouvable => 'Vente introuvable.';

  @override
  String venteAnnuleeMotif(String motif) {
    return 'Vente annulée. Motif : $motif';
  }

  @override
  String get venteAnnuler => 'Annuler la vente';

  @override
  String get venteAnnuleeOk =>
      'Vente annulée : le stock a été remis dans les lots d\'origine.';

  @override
  String annulationConfirmation(String numero) {
    return 'La vente $numero sera annulée et son stock remis dans les lots d\'origine. L\'action sera inscrite au journal d\'audit.';
  }

  @override
  String get annulationMotif => 'Motif de l\'annulation (obligatoire)';

  @override
  String get annulationConfirmer => 'Annuler la vente';

  @override
  String get annulationInterdite =>
      'Seul le propriétaire ou le gérant peut annuler une vente.';

  @override
  String get annulationMotifObligatoire =>
      'Le motif de l\'annulation est obligatoire.';

  @override
  String get annulationDejaFaite => 'Cette vente est déjà annulée.';

  @override
  String get dettesTitre => 'Dettes';

  @override
  String get dettesAucune => 'Aucun client ne doit d\'argent.';

  @override
  String dettesTotal(int nombre, String montant) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre clients débiteurs',
      one: '1 client débiteur',
    );
    return '$_temp0 — total dû : $montant';
  }

  @override
  String dettesNombre(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre dettes',
      one: '1 dette',
    );
    return '$_temp0';
  }

  @override
  String dettesDepuis(String date) {
    return 'depuis le $date';
  }

  @override
  String get clientIntrouvable => 'Client introuvable.';

  @override
  String detteResteDu(String montant) {
    return 'Reste dû : $montant';
  }

  @override
  String get detteRienDu => 'Ce client ne doit plus rien.';

  @override
  String get detteRembourser => 'Enregistrer un remboursement';

  @override
  String get detteListe => 'Dettes';

  @override
  String detteStatut(String statut) {
    String _temp0 = intl.Intl.selectLogic(statut, {
      'en_cours': 'en cours',
      'payee': 'payée',
      'annulee': 'annulée',
      'other': '$statut',
    });
    return '$_temp0';
  }

  @override
  String dettePaye(String montant) {
    return 'déjà payé : $montant';
  }

  @override
  String get detteRemboursements => 'Remboursements';

  @override
  String get detteAucunRemboursement => 'Aucun remboursement.';

  @override
  String get detteMontant => 'Montant remboursé';

  @override
  String get detteMontantInvalide => 'Saisissez un montant valide.';

  @override
  String detteMontantTropEleve(String montant) {
    return 'Le montant dépasse ce qui est dû ($montant).';
  }

  @override
  String detteRemboursementOk(String montant) {
    return 'Remboursement enregistré. Reste dû : $montant';
  }

  @override
  String get parametresImprimante => 'Imprimante de reçus';

  @override
  String get parametresImprimanteDescription =>
      'Imprimante thermique 58 ou 80 mm de cet appareil (Bluetooth ou USB)';

  @override
  String get imprimanteAide =>
      'Réglage propre à cet appareil : chaque poste choisit son imprimante.';

  @override
  String get imprimanteType => 'Liaison';

  @override
  String get imprimanteAucune => 'Pas d\'imprimante';

  @override
  String get imprimanteBluetooth => 'Bluetooth';

  @override
  String get imprimanteWindows => 'Imprimante installée (USB)';

  @override
  String get imprimanteNonChoisie => 'Choisissez l\'imprimante ci-dessous.';

  @override
  String imprimanteChoisie(String nom) {
    return 'Imprimante : $nom';
  }

  @override
  String get imprimanteRechercher => 'Rechercher';

  @override
  String get imprimanteAucuneBluetooth =>
      'Aucune imprimante appairée. Appairez-la d\'abord dans les réglages Bluetooth du téléphone.';

  @override
  String get imprimanteAucuneWindows =>
      'Aucune imprimante installée. Installez le pilote de l\'imprimante (souvent « Generic / Text Only »).';

  @override
  String get imprimanteLargeur => 'Largeur du papier';

  @override
  String get imprimanteAuto =>
      'Imprimer le reçu automatiquement après chaque vente';

  @override
  String get imprimanteAccents => 'Imprimer les accents';

  @override
  String get imprimanteAccentsAide =>
      'Uniquement si l\'imprimante gère la page de code PC850 ; sinon les accents sont retirés.';

  @override
  String get imprimanteTest => 'Imprimer un ticket de test';

  @override
  String get imprimanteArticleTest => 'Ticket de test';

  @override
  String produitPerimesBloques(String quantite) {
    return 'dont périmé : $quantite (bloqué)';
  }

  @override
  String get lotPerimeBloque => 'PÉRIMÉ — bloqué à la vente';

  @override
  String lotExpireDans(int jours) {
    String _temp0 = intl.Intl.pluralLogic(
      jours,
      locale: localeName,
      other: 'Expire dans $jours jours',
      one: 'Expire demain',
      zero: 'Expire aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String caisseExpireLe(String date) {
    return 'expire le $date';
  }

  @override
  String get alertesCalculLocal =>
      'Alertes calculées sur cet appareil, sans internet.';

  @override
  String alertesOngletPeremption(int nombre) {
    return 'Péremption ($nombre)';
  }

  @override
  String alertesOngletStock(int nombre) {
    return 'Stock bas ($nombre)';
  }

  @override
  String get alertesAucunePeremption =>
      'Aucun lot n\'expire dans les 3 prochains mois.';

  @override
  String get alertesAucunStockBas => 'Aucun produit sous son seuil d\'alerte.';

  @override
  String alertePerimeDepuis(String date, int jours) {
    String _temp0 = intl.Intl.pluralLogic(
      jours,
      locale: localeName,
      other: 'Périmé depuis $jours jours ($date)',
      one: 'Périmé depuis hier ($date)',
      zero: 'Périmé aujourd\'hui ($date)',
    );
    return '$_temp0';
  }

  @override
  String alerteExpireDans(String date, int jours) {
    String _temp0 = intl.Intl.pluralLogic(
      jours,
      locale: localeName,
      other: 'Expire dans $jours jours ($date)',
      one: 'Expire demain ($date)',
      zero: 'Expire aujourd\'hui ($date)',
    );
    return '$_temp0';
  }

  @override
  String alerteLot(String numero) {
    return 'lot $numero';
  }

  @override
  String alerteSeuil(String seuil) {
    return 'Seuil d\'alerte : $seuil';
  }

  @override
  String tableauPeremption(int mois) {
    return 'Lots à surveiller (≤ $mois mois)';
  }

  @override
  String tableauDontPerimes(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: 'dont $nombre lots périmés',
      one: 'dont 1 lot périmé',
    );
    return '$_temp0';
  }

  @override
  String get tableauStockBas => 'Produits en stock bas';

  @override
  String get requisitionBouton => 'Liste de réquisition';

  @override
  String get requisitionTitre => 'Réquisition';

  @override
  String get requisitionAide =>
      'Produits en stock bas. Quantité suggérée : de quoi remonter à 2 fois le seuil. Décochez ou ajustez avant d\'envoyer.';

  @override
  String get requisitionVide =>
      'Aucun produit à commander : aucun stock n\'est sous son seuil.';

  @override
  String requisitionDate(String date) {
    return 'Date : $date';
  }

  @override
  String requisitionFournisseur(String nom) {
    return 'Fournisseur : $nom';
  }

  @override
  String get requisitionSansFournisseur => 'Fournisseur non renseigné';

  @override
  String requisitionStock(String quantite) {
    return 'stock : $quantite';
  }

  @override
  String requisitionTotal(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre produits à commander',
      one: '1 produit à commander',
      zero: 'Aucun produit sélectionné',
    );
    return '$_temp0';
  }

  @override
  String requisitionBoites(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre boîtes',
      one: '1 boîte',
    );
    return '$_temp0';
  }

  @override
  String requisitionPlaquettes(int nombre) {
    String _temp0 = intl.Intl.pluralLogic(
      nombre,
      locale: localeName,
      other: '$nombre plaquettes',
      one: '1 plaquette',
    );
    return '$_temp0';
  }

  @override
  String get requisitionWhatsapp => 'Envoyer par WhatsApp';

  @override
  String get requisitionImprimer => 'Imprimer';

  @override
  String get requisitionCopier => 'Copier le texte';

  @override
  String get requisitionCopiee =>
      'Liste copiée : collez-la dans le message de votre choix.';

  @override
  String get requisitionWhatsappEchec =>
      'Impossible d\'ouvrir WhatsApp. Utilisez « Copier le texte ».';

  @override
  String get requisitionPasImprimante =>
      'Aucune imprimante configurée sur cet appareil (Paramètres → Imprimante de reçus).';

  @override
  String get requisitionApercu => 'Aperçu du message';

  @override
  String get actionAjustementInventaire => 'Correction d\'inventaire';

  @override
  String get actionClotureCaisse => 'Clôture de caisse';

  @override
  String get jourPrecedent => 'Jour précédent';

  @override
  String get jourSuivant => 'Jour suivant';

  @override
  String get aujourdhui => 'Aujourd\'hui';

  @override
  String journalierDetail(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lignes vendues',
      one: '1 ligne vendue',
      zero: 'Aucune ligne',
    );
    return '$_temp0';
  }

  @override
  String get journalierAucuneVente => 'Aucune vente ce jour-là.';

  @override
  String journalierResume(int ventes, int annulees) {
    String _temp0 = intl.Intl.pluralLogic(
      ventes,
      locale: localeName,
      other: '$ventes ventes',
      one: '1 vente',
      zero: 'Aucune vente',
    );
    String _temp1 = intl.Intl.pluralLogic(
      annulees,
      locale: localeName,
      other: '$annulees annulées',
      one: '1 annulée',
      zero: 'aucune annulée',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get colModePaiement => 'Mode de paiement';

  @override
  String get journalierTotal => 'Total encaissé';

  @override
  String get journalierNoteMonnaies =>
      'Les montants USD et CDF sont totalisés séparément, sans conversion. Les ventes annulées sont barrées et exclues des totaux.';

  @override
  String get colHeure => 'Heure';

  @override
  String get colQuantite => 'Quantité';

  @override
  String get colPrixUnitaire => 'Prix unitaire';

  @override
  String get colTotal => 'Total';

  @override
  String get inventaireJournalier => 'Inventaire journalier';

  @override
  String get inventairePhysique => 'Inventaire physique';

  @override
  String get inventaireSansEcart => 'Pas d\'écart';

  @override
  String inventaireCorrige(String designation) {
    return 'Stock corrigé : $designation';
  }

  @override
  String inventaireAide(int comptes) {
    String _temp0 = intl.Intl.pluralLogic(
      comptes,
      locale: localeName,
      other: '$comptes produits comptés.',
      one: '1 produit compté.',
      zero:
          'Comptez chaque produit en rayon, puis comparez au stock théorique.',
    );
    return '$_temp0';
  }

  @override
  String inventaireTheorique(String quantite) {
    return 'Théorique : $quantite';
  }

  @override
  String inventaireCompte(String quantite) {
    return 'Compté : $quantite';
  }

  @override
  String inventaireEcart(String ecart) {
    return 'Écart : $ecart';
  }

  @override
  String get inventaireCompter => 'Compter';

  @override
  String get inventaireRecompter => 'Recompter';

  @override
  String get inventaireCorriger => 'Corriger le stock';

  @override
  String get inventaireConsigne =>
      'Comptez uniquement le stock vendable (lots non périmés).';

  @override
  String get inventaireBoitesPleines => 'Boîtes pleines';

  @override
  String get inventairePlaquettesPleines => 'Plaquettes pleines';

  @override
  String inventaireUnitesSeules(String unite) {
    return '$unite isolés';
  }

  @override
  String get motifCasse => 'Casse';

  @override
  String get motifPerte => 'Perte ou vol';

  @override
  String get motifErreurSaisie => 'Erreur de saisie';

  @override
  String get inventaireExpirationInvalide =>
      'Saisissez une date d\'expiration valide et non dépassée (MM/AAAA).';

  @override
  String inventaireConfirmation(
    String designation,
    String theorique,
    String compte,
  ) {
    return '$designation : le stock passera de $theorique à $compte.';
  }

  @override
  String get inventaireExpirationExcedent =>
      'Date d\'expiration de l\'excédent (MM/AAAA)';

  @override
  String get inventaireAudit =>
      'La correction est enregistrée dans le journal d\'audit.';

  @override
  String get clotureTitre => 'Clôture de caisse';

  @override
  String get clotureMontantInvalide => 'Montant compté illisible.';

  @override
  String get clotureConfirmerTitre => 'Clôturer la caisse ?';

  @override
  String clotureConfirmerTexte(String usd, String cdf) {
    return 'Argent compté : $usd et $cdf. La clôture sera définitive.';
  }

  @override
  String get clotureValider => 'Clôturer la caisse';

  @override
  String get clotureEnregistree => 'Clôture enregistrée';

  @override
  String clotureEcartUsd(String ecart) {
    return 'Écart USD : $ecart';
  }

  @override
  String clotureEcartCdf(String ecart) {
    return 'Écart CDF : $ecart';
  }

  @override
  String get clotureImprimer => 'Imprimer le ticket';

  @override
  String get clotureHistorique => 'Clôtures précédentes';

  @override
  String get clotureAucune => 'Aucune clôture enregistrée.';

  @override
  String cloturePeriode(String debut) {
    return 'Depuis le $debut';
  }

  @override
  String clotureVentes(int ventes, int annulees) {
    String _temp0 = intl.Intl.pluralLogic(
      ventes,
      locale: localeName,
      other: '$ventes ventes',
      one: '1 vente',
      zero: '0 vente',
    );
    String _temp1 = intl.Intl.pluralLogic(
      annulees,
      locale: localeName,
      other: ' ($annulees annulées)',
      one: ' (1 annulée)',
      zero: '',
    );
    return '$_temp0$_temp1';
  }

  @override
  String get clotureEspecesUsd => 'Espèces USD';

  @override
  String get clotureEspecesCdf => 'Espèces CDF';

  @override
  String get clotureVentesEspeces => 'Ventes espèces';

  @override
  String get clotureRemboursements => 'Dettes réglées';

  @override
  String get clotureAttendu => 'Attendu';

  @override
  String get clotureCompte => 'Argent compté';

  @override
  String get clotureEcart => 'Écart';

  @override
  String get clotureHorsCaisse => 'Hors caisse';

  @override
  String get clotureCommentaire => 'Commentaire';

  @override
  String get clotureDefinitive =>
      'Une fois enregistrée, la clôture ne peut plus être modifiée.';

  @override
  String get clotureTicketTitre => 'CLOTURE DE CAISSE';

  @override
  String get clotureCaissier => 'Caissier';

  @override
  String clotureTicketPeriode(String debut, String fin) {
    return 'Du $debut au $fin';
  }

  @override
  String get clotureTicketEspeces => 'ESPECES';

  @override
  String get clotureTicketCompte => 'Compté';

  @override
  String get clotureSignature => 'Signature :';

  @override
  String get boutonSupprimer => 'Supprimer';

  @override
  String get moisNoms =>
      'janvier,février,mars,avril,mai,juin,juillet,août,septembre,octobre,novembre,décembre';

  @override
  String get chargeLoyer => 'Loyer';

  @override
  String get chargeTransport => 'Transport';

  @override
  String get chargeSalaires => 'Salaires des travailleurs';

  @override
  String get chargeAutre => 'Autre';

  @override
  String get chargeAjouter => 'Ajouter une charge';

  @override
  String get chargeMontant => 'Montant';

  @override
  String chargeDate(String date) {
    return 'Date : $date';
  }

  @override
  String get chargeDescription => 'Description (facultatif)';

  @override
  String get chargeDescriptionRequise => 'Description (obligatoire)';

  @override
  String get chargeDescriptionObligatoire =>
      'Décrivez la charge (obligatoire pour « Autre »).';

  @override
  String get chargeMontantInvalide => 'Saisissez un montant supérieur à 0.';

  @override
  String get chargeInterdite =>
      'Seuls le propriétaire et le gérant gèrent les charges.';

  @override
  String get chargeEnregistree => 'Charge enregistrée.';

  @override
  String get chargeSupprimerTitre => 'Supprimer cette charge ?';

  @override
  String get financeJour => 'Jour';

  @override
  String get financeMois => 'Mois';

  @override
  String get financePrecedent => 'Période précédente';

  @override
  String get financeSuivant => 'Période suivante';

  @override
  String get financeTitreRapport => 'Rapport financier';

  @override
  String financeNombreVentes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ventes',
      one: '1 vente',
      zero: 'Aucune vente',
    );
    return '$_temp0';
  }

  @override
  String get financeSansTaux => 'Aucun taux saisi';

  @override
  String get financeChiffreAffaires => 'Chiffre d\'affaires (ventes)';

  @override
  String get financeCoutAchat => 'Coût d\'achat des produits vendus';

  @override
  String get financeBeneficeBrut => 'Bénéfice brut';

  @override
  String get financeCharges => 'Charges de la période';

  @override
  String get financeGainNet => 'Gain net';

  @override
  String get financeValeurStock => 'Valeur du stock (prix d\'achat)';

  @override
  String get financeValeurPerimee => 'Stock périmé (perte, prix d\'achat)';

  @override
  String get financeDettes => 'Dettes clients non payées';

  @override
  String get financeAujourdhui => 'Situation actuelle';

  @override
  String get financeNoteActuel =>
      'Valeur du stock et dettes clients : situation actuelle. Montants CDF convertis en USD (ventes au taux de chaque vente, charges au taux de leur jour) ; équivalent CDF au taux indiqué.';

  @override
  String financeSansPrixAchat(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other:
          '$n lignes vendues n\'ont pas de prix d\'achat : le bénéfice est surestimé.',
      one: '1 ligne vendue n\'a pas de prix d\'achat : le bénéfice est surestimé.',
    );
    return '$_temp0';
  }

  @override
  String get financeTauxManquant =>
      'Aucun taux du jour n\'a été saisi : des montants en CDF n\'ont pas pu être convertis.';

  @override
  String get financeGraphiqueTitre => 'Ventes et bénéfice brut par jour (USD)';

  @override
  String get financeGraphiqueAide => 'Touchez un jour pour voir ses chiffres.';

  @override
  String financeGraphiqueJour(String jour, String ventes, String benefice) {
    return 'Jour $jour : ventes $ventes · bénéfice $benefice';
  }

  @override
  String get financeParJour => 'Détail par jour';

  @override
  String get financeAucuneVente => 'Aucune vente ce mois-ci.';

  @override
  String get financeChargesPeriode => 'Charges de la période';

  @override
  String get financeAucuneCharge =>
      'Aucune charge enregistrée pour cette période.';

  @override
  String get financeExportPdf => 'Rapport PDF';

  @override
  String get financeExportExcel => 'Rapport Excel';

  @override
  String financeExportOk(String nom) {
    return 'Fichier enregistré : $nom';
  }

  @override
  String get financeExportAnnule => 'Export annulé.';

  @override
  String financeGenereLe(String date) {
    return 'Établi le $date';
  }

  @override
  String get financeColLibelle => 'Libellé';

  @override
  String get financeColUsd => 'Montant (USD)';

  @override
  String get financeColCdf => 'Équivalent (CDF)';

  @override
  String get financeColVentes => 'Ventes';

  @override
  String get financeColNombre => 'Nb ventes';

  @override
  String get financeColType => 'Type';

  @override
  String get financeColDescription => 'Description';

  @override
  String get financeColMontant => 'Montant';

  @override
  String get financeColDevise => 'Devise';

  @override
  String get financeFeuilleRapport => 'Rapport';

  @override
  String get financeFeuilleJours => 'Par jour';

  @override
  String get financeFeuilleCharges => 'Charges';

  @override
  String get inspectionTitre => 'Rapport d\'inventaire et de lots';

  @override
  String get inspectionPdf => 'Inventaire et lots (PDF)';

  @override
  String get inspectionExcel => 'Inventaire et lots (Excel)';

  @override
  String get inspectionFeuille => 'Lots';

  @override
  String get inspectionColLot => 'N° de lot';

  @override
  String get inspectionColExpiration => 'Expiration';

  @override
  String get inspectionColPrixAchat => 'Prix d\'achat unitaire';

  @override
  String get inspectionColValeur => 'Valeur (achat)';

  @override
  String get inspectionColFournisseur => 'Fournisseur';

  @override
  String get inspectionColEtat => 'État';

  @override
  String get inspectionColUnites => 'Unités';

  @override
  String get inspectionPerime => 'PÉRIMÉ';

  @override
  String inspectionBientot(int mois) {
    return 'Expire dans $mois mois ou moins';
  }

  @override
  String get inspectionNormal => 'Normal';

  @override
  String inspectionResume(int lots, int perimes, String valeur) {
    String _temp0 = intl.Intl.pluralLogic(
      lots,
      locale: localeName,
      other: '$lots lots en stock',
      one: '1 lot en stock',
      zero: 'Aucun lot en stock',
    );
    String _temp1 = intl.Intl.pluralLogic(
      perimes,
      locale: localeName,
      other: '$perimes périmés',
      one: '1 périmé',
      zero: 'aucun périmé',
    );
    return '$_temp0 · $_temp1 · valeur d\'achat : $valeur';
  }

  @override
  String get syncHorsLigne => 'Hors ligne';

  @override
  String syncHorsLigneEnAttente(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n en attente',
      one: '1 en attente',
    );
    return 'Hors ligne · $_temp0';
  }

  @override
  String get syncEnCours => 'Synchronisation…';

  @override
  String get syncAJourInstant => 'À jour (à l\'instant)';

  @override
  String syncAJourMinutes(int n) {
    return 'À jour (il y a $n min)';
  }

  @override
  String syncAJourHeures(int n) {
    return 'À jour (il y a $n h)';
  }

  @override
  String syncAJourJours(int n) {
    return 'À jour (il y a $n j)';
  }

  @override
  String get syncErreur => 'Synchronisation refusée';

  @override
  String get syncToucherPourSynchroniser =>
      'Toucher pour synchroniser maintenant';

  @override
  String get setupDejaClient => 'Vous utilisez déjà PharmaGest ?';

  @override
  String get setupRestaurer => 'Restaurer une sauvegarde';

  @override
  String get setupPatron => 'Patron à distance';

  @override
  String get compteIntroRestaurer =>
      'Connectez-vous avec le compte en ligne du propriétaire : toute la pharmacie (produits, stock, ventes, employés) sera récupérée sur cet appareil.';

  @override
  String get compteIntroPatron =>
      'Connectez-vous avec votre compte de propriétaire pour suivre votre pharmacie en temps réel, en lecture seule.';

  @override
  String get champEmail => 'Adresse e-mail';

  @override
  String get champMotDePasse => 'Mot de passe';

  @override
  String get compteSeConnecter => 'Se connecter';

  @override
  String get compteCreer => 'Créer un compte';

  @override
  String get compteChoisirPharmacie => 'Choisissez la pharmacie';

  @override
  String get compteRecuperer => 'Récupérer les données';

  @override
  String get compteRestauration =>
      'Récupération des données… Ne fermez pas l\'application.';

  @override
  String get compteRetour => 'Retour';

  @override
  String get erreurCompteIndisponible =>
      'Synchronisation non disponible dans cette version de l\'application.';

  @override
  String get erreurIdentifiants => 'E-mail ou mot de passe incorrect.';

  @override
  String get erreurConfirmationEmail =>
      'Ouvrez le lien de confirmation reçu par e-mail, puis connectez-vous.';

  @override
  String get erreurMotDePasseCourt =>
      'Mot de passe trop faible (au moins 8 caractères).';

  @override
  String get erreurNonConnecte =>
      'Connectez-vous d\'abord à votre compte en ligne.';

  @override
  String get erreurPharmacieAbsente =>
      'Créez d\'abord la pharmacie sur cet appareil.';

  @override
  String get erreurCompteAutrePharmacie =>
      'Ce compte est déjà lié à une autre pharmacie. Pour la récupérer, utilisez « Restaurer une sauvegarde » sur un appareil neuf.';

  @override
  String get erreurAppareilNonVide =>
      'Cet appareil contient déjà une pharmacie.';

  @override
  String get erreurAucuneSauvegarde =>
      'Aucune pharmacie n\'est liée à ce compte.';

  @override
  String get erreurHorsLigne =>
      'Pas de connexion internet. Réessayez plus tard.';

  @override
  String erreurServeurRefus(String message) {
    return 'Le serveur a refusé : $message';
  }

  @override
  String get parametresSynchro => 'Synchronisation et sauvegarde';

  @override
  String get parametresSynchroDescription =>
      'Compte en ligne, sauvegarde sur le serveur, patron à distance';

  @override
  String get synchroNonDisponible =>
      'Cette version de l\'application n\'est reliée à aucun serveur : tout fonctionne hors ligne, sans sauvegarde en ligne.';

  @override
  String get synchroIntro =>
      'Liez la pharmacie à votre compte en ligne : les données sont sauvegardées sur le serveur et peuvent être restaurées sur un nouvel appareil. Vous pourrez aussi suivre la pharmacie depuis votre téléphone (Patron à distance).';

  @override
  String synchroCompte(String email) {
    return 'Compte : $email';
  }

  @override
  String get synchroLier => 'Lier cette pharmacie et sauvegarder';

  @override
  String get synchroLiee => 'Pharmacie liée : sauvegarde automatique activée.';

  @override
  String synchroEnAttente(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n modifications en attente d\'envoi',
      one: '1 modification en attente d\'envoi',
    );
    return '$_temp0';
  }

  @override
  String synchroDerniere(String date) {
    return 'Dernière synchronisation : $date';
  }

  @override
  String get synchroMaintenant => 'Synchroniser maintenant';

  @override
  String get synchroDeconnecter => 'Se déconnecter du compte en ligne';

  @override
  String get synchroPatronAide =>
      'Sur votre téléphone : installez PharmaGest, choisissez « Patron à distance » et connectez-vous avec ce compte.';

  @override
  String get patronTitre => 'Patron à distance';

  @override
  String get patronLectureSeule =>
      'Lecture seule · données reçues de la pharmacie';

  @override
  String get patronNotifications => 'Alertes';

  @override
  String patronNouvelles(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nouvelles alertes',
      one: '1 nouvelle alerte',
    );
    return '$_temp0';
  }

  @override
  String get patronAucuneNotification => 'Aucune alerte ces 7 derniers jours.';

  @override
  String get patronMarquerLu => 'Marquer comme lu';

  @override
  String patronNouvelleAlerte(String type) {
    return 'Nouvelle alerte : $type';
  }

  @override
  String get notifVenteAnnulee => 'Vente annulée';

  @override
  String get notifEcartCaisse => 'Écart de caisse';

  @override
  String get notifModificationPrix => 'Prix modifié';

  @override
  String notifMotif(String motif) {
    return 'Motif : $motif';
  }

  @override
  String get patronVentesJour => 'Ventes du jour';

  @override
  String patronNombreVentes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ventes',
      one: '1 vente',
      zero: 'Aucune vente',
    );
    return '$_temp0';
  }

  @override
  String patronAnnulees(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ventes annulées',
      one: '1 vente annulée',
    );
    return '$_temp0';
  }

  @override
  String get patronEncaissements => 'Encaissements du jour par mode';

  @override
  String get patronAucunEncaissement => 'Aucun encaissement aujourd\'hui.';

  @override
  String get patronBenefice => 'Bénéfice';

  @override
  String get patronBeneficeJour => 'Bénéfice brut du jour';

  @override
  String get patronBeneficeMois => 'Bénéfice brut du mois';

  @override
  String get patronGainNetMois => 'Gain net du mois (après charges)';

  @override
  String patronStockBas(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n produits',
      one: '1 produit',
      zero: 'aucun produit',
    );
    return 'Stock bas : $_temp0';
  }

  @override
  String patronPeremptions(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n lots',
      one: '1 lot',
      zero: 'aucun lot',
    );
    return 'Péremptions : $_temp0';
  }

  @override
  String get patronPerime => 'périmé';

  @override
  String patronDansJours(int n) {
    return 'expire dans $n j';
  }

  @override
  String get patronDernieresActions => 'Dernières actions';

  @override
  String produitsNombrePlus(int n) {
    return 'Plus de $n produits : affinez la recherche ou faites défiler';
  }

  @override
  String get licenceVersionGratuite => 'Version gratuite';

  @override
  String licenceCompteur(int ventes, int quota) {
    return '$ventes / $quota ventes ce mois';
  }

  @override
  String licenceRestantes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Encore $n ventes possibles ce mois',
      one: 'Encore 1 vente possible ce mois',
    );
    return '$_temp0';
  }

  @override
  String get licenceQuotaAtteint =>
      'Quota atteint : activez la licence pour continuer à vendre.';

  @override
  String get licenceActiveTitre => 'Licence active';

  @override
  String licenceCleAffichee(String cle) {
    return 'Clé : $cle';
  }

  @override
  String get licenceSansEcheance => 'Sans date de fin';

  @override
  String licenceEcheance(String date) {
    return 'Valable jusqu\'au $date';
  }

  @override
  String get licenceHorsLigne => 'Le logiciel fonctionne sans internet.';

  @override
  String get licenceIntro =>
      'Saisissez la clé de licence reçue à l\'achat. Une connexion internet est nécessaire une seule fois, pour la vérifier.';

  @override
  String get licenceChampCle => 'Clé de licence';

  @override
  String get licenceActiver => 'Activer la licence';

  @override
  String get licenceUneSeuleFois =>
      'Après l\'activation, plus besoin d\'internet : la licence est enregistrée sur cet appareil et dans la sauvegarde de la pharmacie.';

  @override
  String get licenceActivee => 'Licence activée. Merci !';

  @override
  String get licenceErreurInterdite =>
      'Seul le propriétaire peut activer la licence.';

  @override
  String get licenceErreurFormat =>
      'Clé incorrecte. Elle a la forme PHG-XXXX-XXXX-XXXX.';

  @override
  String get licenceErreurInconnue =>
      'Cette clé n\'existe pas. Vérifiez chaque caractère.';

  @override
  String get licenceErreurDejaUtilisee =>
      'Cette clé est déjà utilisée par une autre pharmacie.';

  @override
  String get licenceErreurDesactivee =>
      'Cette clé a été désactivée. Contactez votre vendeur.';

  @override
  String get licenceErreurExpiree =>
      'Cette clé a expiré. Contactez votre vendeur.';

  @override
  String get licenceErreurReponse =>
      'Réponse du serveur non valide. Réessayez plus tard.';

  @override
  String get licenceErreurIndisponible =>
      'L\'activation en ligne n\'est pas disponible dans cette version du logiciel.';

  @override
  String get licenceErreurHorsLigne =>
      'Pas de connexion internet. Connectez-vous puis réessayez (une seule fois suffit).';

  @override
  String get tableauNouvelleVente => 'Nouvelle vente';

  @override
  String get tableauVentesJour => 'Ventes du jour';

  @override
  String get tableauSynchronisation => 'Synchronisation';

  @override
  String get tableauSyncNonLiee =>
      'Les données restent sur cet appareil. Activez la sauvegarde en ligne pour ne rien perdre.';

  @override
  String get tableauSyncLocale =>
      'Version sans serveur : les données restent sur cet appareil. Pensez à la sauvegarde manuelle (Paramètres).';

  @override
  String get tableauSyncActiver => 'Activer';

  @override
  String get parametresEnregistres => 'Modifications enregistrées.';

  @override
  String get parametresPharmacie => 'Pharmacie';

  @override
  String get parametresPharmacieDescription =>
      'Nom, adresse et téléphone imprimés sur les reçus';

  @override
  String get parametresTaux => 'Taux du jour';

  @override
  String get parametresTauxAucun => 'Pas encore saisi aujourd\'hui';

  @override
  String get parametresSeuils => 'Seuils d\'alerte';

  @override
  String get parametresSeuilsDescription => 'Péremption et stock bas';

  @override
  String parametresSeuilsResume(int mois, int seuil) {
    return 'Péremption : $mois mois · stock bas : $seuil';
  }

  @override
  String get parametresLangue => 'Langue';

  @override
  String get langueTraductionEnCours =>
      'Swahili et lingala : traduction en cours, les textes restent en français pour l\'instant.';

  @override
  String get parametresSauvegarde => 'Sauvegarde manuelle';

  @override
  String get parametresSauvegardeDescription =>
      'Copier toutes les données dans un fichier, ou les restaurer';

  @override
  String get pharmacieTitre => 'Informations de la pharmacie';

  @override
  String get pharmacieIntro => 'Elles apparaissent en haut de chaque reçu.';

  @override
  String get pharmacieNom => 'Nom de la pharmacie';

  @override
  String get pharmacieNomObligatoire => 'Le nom est obligatoire.';

  @override
  String get pharmacieAdresse => 'Adresse';

  @override
  String get pharmacieTelephone => 'Téléphone';

  @override
  String get seuilsTitre => 'Seuils d\'alerte';

  @override
  String get seuilsPeremption => 'Alerte de péremption';

  @override
  String get seuilsPeremptionAide =>
      'Un lot est signalé quand il expire dans moins de :';

  @override
  String seuilsMois(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n mois',
      one: '1 mois',
    );
    return '$_temp0';
  }

  @override
  String get seuilsStock => 'Seuil de stock bas proposé';

  @override
  String get seuilsStockAide =>
      'Valeur proposée pour les nouveaux produits (chaque produit garde son propre seuil).';

  @override
  String get seuilsStockInvalide => 'Saisissez un nombre entier (0 ou plus).';

  @override
  String get sauvegardeTitre => 'Sauvegarde manuelle';

  @override
  String get sauvegardeIntro =>
      'Copiez toutes les données (produits, ventes, achats, employés…) dans un fichier, à garder sur une clé USB ou un autre appareil. Faites-le au moins une fois par semaine si la sauvegarde en ligne n\'est pas activée.';

  @override
  String get sauvegardeExporter => 'Créer une sauvegarde';

  @override
  String get sauvegardeExporterAide => 'Enregistre un fichier .pgsauv';

  @override
  String get sauvegardeExportee => 'Sauvegarde enregistrée.';

  @override
  String get sauvegardeRestaurer => 'Restaurer une sauvegarde';

  @override
  String get sauvegardeRestaurerAide =>
      'Remplace les données de cet appareil par celles d\'un fichier .pgsauv';

  @override
  String get sauvegardeRestaurerTitre => 'Remplacer les données ?';

  @override
  String sauvegardeRestaurerConfirmation(String fichier) {
    return 'Toutes les données de cet appareil seront remplacées par celles du fichier « $fichier ». Les ventes faites depuis cette sauvegarde seront perdues, sauf si elles sont sur le serveur en ligne.';
  }

  @override
  String get sauvegardePreteTitre => 'Restauration prête';

  @override
  String sauvegardePrete(String pharmacie, int produits, int ventes) {
    return 'Pharmacie « $pharmacie » : $produits produits, $ventes ventes. Fermez puis rouvrez PharmaGest pour terminer la restauration.';
  }

  @override
  String get sauvegardeEnAttente =>
      'Une restauration attend : fermez puis rouvrez PharmaGest pour l\'appliquer.';

  @override
  String get sauvegardeErreurInterdite =>
      'Seul le propriétaire peut sauvegarder ou restaurer les données.';

  @override
  String get sauvegardeErreurFichier =>
      'Ce fichier n\'est pas une sauvegarde PharmaGest.';

  @override
  String get sauvegardeErreurPasPharmaGest =>
      'Ce fichier ne contient pas de pharmacie PharmaGest valide.';

  @override
  String get sauvegardeErreurVersion =>
      'Cette sauvegarde vient d\'une version plus récente de PharmaGest : mettez d\'abord le logiciel à jour.';

  @override
  String get actionActivationLicence => 'Activation de la licence';

  @override
  String get actionModificationParametres => 'Modification des paramètres';

  @override
  String get actionRestauration => 'Restauration d\'une sauvegarde';

  @override
  String get actionSauvegarde => 'Sauvegarde manuelle';
}
