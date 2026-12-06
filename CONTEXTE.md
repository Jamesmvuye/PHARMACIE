# CONTEXTE — PharmaGest

> **À relire au début de chaque étape.** Ce fichier résume le projet, les contraintes et les décisions déjà prises. Le mettre à jour à la fin de chaque étape.

## 1. Le produit

**PharmaGest** : logiciel de gestion de pharmacie pour la **RDC** (Lubumbashi, Goma, Kinshasa).
Cibles : **Android**, **Windows**, puis **web**.

## 2. Contraintes non négociables

1. **OFFLINE-FIRST** : tout fonctionne sans internet (coupures fréquentes). Toute donnée est écrite **d'abord en local (SQLite)**, puis synchronisée avec **Supabase** quand la connexion revient.
2. **Léger** : doit tourner sur des Android d'entrée de gamme et de vieux PC. Peu de données mobiles → pas de polices/images distantes, synchronisation par petits lots (deltas), pas d'animations coûteuses.
3. **Deux monnaies : USD et CDF**, avec un **taux du jour saisi par le pharmacien**.
4. **Interface en français**, avec internationalisation prévue pour ajouter **swahili (sw)** et **lingala (ln)** plus tard.
5. **Une seule pharmacie par compte.**
6. **Version gratuite limitée à 30 ventes par mois**, puis activation d'une **licence payante**.

## 3. Stack

| Besoin | Choix |
|---|---|
| UI | Flutter (stable 3.50.1 / Dart 3.14) — package `material_ui` (voir §6) |
| État | Riverpod (`flutter_riverpod` 3.x) |
| Base locale | Drift (`drift`, `drift_flutter`, `drift_dev`, `build_runner`) |
| Navigation | `go_router` |
| Synchronisation | `supabase_flutter` |
| Dates, monnaies, traductions | `intl` + `flutter_localizations` (gen-l10n, ARB) |

## 4. Architecture

Par fonctionnalité : `lib/features/<module>/{data,domain,presentation}`, plus `lib/core`.

```
lib/
  main.dart                 # démarrage (Supabase optionnel, jamais bloquant)
  app.dart                  # MaterialApp.router, thème, i18n
  l10n/                     # app_fr.arb (+ app_localizations*.dart générés)
  core/
    database/               # app_database.dart, tables.dart, enums.dart, exceptions.dart
      daos/                 # un DAO par table (+ stock_dao.dart = règle du stock)
    theme/                  # app_theme.dart (gros boutons, contraste fort)
    router/                 # app_router.dart, redirection.dart (gardes), app_destinations.dart, main_shell.dart
    sync/                   # config Supabase, moteur de synchro, serveur, compte en ligne, contrôleur, indicateur, générateur SQL
    utils/                  # dates.dart, pin_hasher.dart, texte.dart (normaliserRecherche), monnaie.dart (formaterMontant/parserMontant)
    widgets/                # placeholder_page.dart, page_centree.dart, champ_pin.dart
  features/
    auth/                   # domain/permissions.dart (MATRICE DES DROITS), erreurs_auth.dart
                            # data/auth_service.dart, gestion_employes.dart
                            # presentation/ auth_controller.dart (session), pages premier lancement / connexion
    products/               # domain/conditionnement.dart (boîtes/plaquettes/unités)
                            # data/catalogue_service.dart (fiche, liste, catégories), import_produits.dart (Excel/CSV)
                            # presentation/ products_page, produit_form_page, categories_page, import_produits_page,
                            #               providers.dart, libelles_produits.dart
    purchases/              # domain/brouillon_achat.dart (LigneBrouillon, ChoixFournisseur, lireDateExpiration)
                            # data/achats_service.dart (validation tout-ou-rien), historique_service.dart (mouvements, détail lot)
                            # presentation/ purchases_page (historique), nouvel_achat_page, ligne_achat_dialog, lot_page
    sales/                  # domain/panier.dart (LignePanier, modes boîte/plaquette/détail, totaux USD+CDF)
                            #        paiement_mobile.dart (PasserellePaiement : API Mobile Money à brancher)
                            #        recu.dart (mise en page 58/80 mm), escpos.dart (octets ESC/POS)
                            #        ticket_cloture.dart (ticket de clôture 58/80 mm)
                            # data/caisse_service.dart (valider/annuler une vente), dettes_service.dart,
                            #      cloture_service.dart (EtatCaisse : attendu espèces, Mobile Money/crédit à part ; cloturer),
                            #      ventes_service.dart (ventes du jour, détail, reçu), impression.dart
                            #      (+ transports_natifs.dart : Bluetooth Android, imprimante Windows ; transports_stub.dart pour le web)
                            # presentation/ sales_page (CAISSE), paiement_dialog, taux_dialog, recu_actions,
                            #               ventes_jour_page, vente_detail_page, dettes_page, dette_client_page, cloture_page
    alerts/                 # domain/regles_alertes.dart (LA règle « ≤ 3 mois », EtatPeremption), requisition.dart
                            # data/alertes_service.dart (péremption, stock bas, réquisition + dernier fournisseur)
                            # presentation/ alerts_page (2 onglets), requisition_page, marquage.dart (couleurs, LotAlerte),
                            #               providers.dart (alertesProvider, ouvrirLienProvider), libelles_alertes.dart
    dashboard/              # dashboard_page : compteurs d'alertes (le reste viendra avec Finances)
    inventory/              # data/inventaire_service.dart (journee : lignes vendues + totaux ; corriger : ajustement)
                            # presentation/ inventory_page (2 onglets), inventaire_journalier, inventaire_physique, providers.dart
    finance/                # domain/rapport_financier.dart (PeriodeRapport, RapportFinancier, JourFinancier, LigneLotInventaire)
                            # data/finance_service.dart (charges, rapport, lotsPourInspection)
                            # presentation/ finance_page, graphique_finance (barres, CustomPainter), exports_finance (PDF/Excel),
                            #               providers.dart (enregistrerFichierProvider), libelles_finance.dart
    settings/               # employes_page, journal_audit_page, imprimante_page
      └─ data/  domain/  presentation/
```

Noms de modules en **anglais** dans le code ; libellés en **français** dans l'UI :
Tableau de bord = `dashboard`, Ventes = `sales`, Achats = `purchases`, Produits = `products`, Inventaire = `inventory`, Finances = `finance`, Alertes = `alerts`, Paramètres = `settings`.

## 5. Ce qui est fait (étape 1)

- Projet Flutter créé (`cd.pharmagest.pharmagest`) : plateformes **android, windows, web**.
- Dépendances installées ; Drift + l10n générés (`dart run build_runner build`, `flutter gen-l10n`).
- Thème lisible : vert foncé `#0B6B3A` (contraste ≈ 7:1 sur blanc), texte `#111`, boutons ≥ 56 px de haut, polices système (aucune police externe).
- Menu principal à 8 entrées : panneau fixe à gauche (≥ 840 px de large : PC/tablette) ou tiroir ☰ (téléphone). Chaque entrée ouvre un écran provisoire « Cet écran sera développé dans une prochaine étape ».
- Test : `test/menu_test.dart` (8 entrées + navigation).

## 5 bis. Ce qui est fait (étape 2 : schéma de la base locale)

17 tables Drift (`lib/core/database/tables.dart`), noms SQL en français : `categories`, `produits`, `fournisseurs`, `clients`, `lots`, `achats`, `lignes_achat`, `ventes`, `lignes_vente`, `dettes`, `paiements_dette`, `charges`, `taux_change`, `clotures_caisse`, `utilisateurs`, `journal_audit`, `parametres`. (L'ancienne table `app_settings` est supprimée, remplacée par `parametres`.)

Chaque table a le mixin `ColonnesSync` : `id` (UUID v7 texte), `created_at`, `updated_at`, `deleted`, `synced`.

DAO (`lib/core/database/daos/`), accessibles via `db.<nom>Dao` :
`categoriesDao`, `produitsDao`, `fournisseursDao`, `clientsDao`, `lotsDao`, **`stockDao`**, `achatsDao`, `ventesDao`, `dettesDao`, `chargesDao`, `tauxChangeDao`, `cloturesCaisseDao`, `utilisateursDao`, `journalAuditDao`, `parametresDao`.

**RÈGLE DU STOCK** : aucune colonne de stock. Stock = somme de `quantite_restante_unites` des lots `deleted = false` et non expirés (un lot reste utilisable jusqu'à la fin du jour de `date_expiration`). Elle est implémentée **une seule fois** dans `StockDao.lotCompteDansStock`. Le stock bouge uniquement par :
- `AchatsDao.enregistrerAchat` → crée un lot par ligne (aussi `LotsDao.ajouterLot` pour le stock initial) ;
- `VentesDao.enregistrerVente` → transaction tout-ou-rien, sortie **FEFO** (lot qui expire en premier), une `ligne_vente` par lot consommé, `StockInsuffisantException` sinon ;
- `VentesDao.annulerVente` → remet les unités dans leurs lots d'origine, annule la dette.
- `LotsDao.retirerLot` → lot rappelé/contrefait : quantité restante → 0, motif obligatoire (étape 5).
- `LotsDao.ajusterInventaire` → correction après inventaire physique (étape 8) : manque retiré FEFO, excédent = nouveau lot `INVENTAIRE` ; motif obligatoire, audit `ajustement_inventaire`.
`LotsDao` n'a volontairement aucune autre méthode pour fixer une quantité.

Écritures : toujours via `db.modifier(...)` / `db.supprimerLogiquement(...)` (ou les DAO) pour que `updated_at` et `synced = false` soient mis à jour. La suppression est toujours logique.

Tests : `test/database/stock_test.dart` (17 tests sur la règle du stock), `test/database/daos_test.dart` (18 tests sur les autres DAO). Total 36 tests verts, `flutter analyze` : 0 problème.

## 5 ter. Ce qui est fait (étape 3 : comptes, droits, audit)

- **Premier lancement** (`/premier-lancement`) : nom de la pharmacie, nom, PIN + confirmation → crée `parametres` + compte **propriétaire**, puis ouvre la session. Impossible à refaire une fois configuré (`MotifRefus.dejaConfigure`).
- **Connexion** (`/connexion`) : liste des utilisateurs actifs (gros boutons), puis PIN. 100 % hors ligne. **5 PIN faux → blocage 30 s** (en mémoire, par utilisateur). Chaque connexion réussie est tracée.
- **Session en mémoire uniquement** (`AuthController`, Riverpod) : à chaque démarrage, on choisit son nom et on tape son PIN. Bouton « Changer d'utilisateur » en bas du menu.
- **Droits** : `features/auth/domain/permissions.dart` = source unique (`aLaPermission(role, Permission)`).
  - propriétaire : tout ; gérant : tout sauf `gererProprietaire` et `gererLicence` ;
  - caissier : `ventes`, `modifierPrixVente`, `encaissement`, `clotureCaisse` (`annulerVente` retiré à l'étape 6 : propriétaire ou gérant uniquement) ;
  - vendeur : `ventes` uniquement.
  - **Menus** filtrés par `destinationsPour(role)` ; caissier et vendeur ne voient que **Ventes**. **Routes** protégées par `calculerRedirection` (une URL interdite renvoie à l'accueil du rôle).
  - ⚠️ `modifierPrixVente`, `annulerVente`, `supprimer`, `clotureCaisse` (« sa » caisse) devront être **vérifiés dans les écrans Ventes/Caisse** quand ils seront codés.
- **Employés** (Paramètres → Employés, propriétaire/gérant) : ajouter, désactiver/réactiver, changer le rôle, via `GestionEmployes` (jamais directement `UtilisateursDao`). Règles : seul un propriétaire gère/attribue le rôle propriétaire ; personne ne modifie son propre compte (garantit ≥ 1 propriétaire actif) ; pas deux employés actifs du même nom.
- **Journal d'audit automatique** :
  - `AppDatabase.utilisateurCourantId` = utilisateur connecté (fixé par la session) → auteur par défaut de toute entrée.
  - Tracé automatiquement : **modification de prix** (`ProduitsDao.modifier`), **toute suppression** (`supprimerLogiquement`, ancienne ligne complète en JSON), **annulation de vente**, **chaque mouvement de stock** (entrée de lot, sortie par vente, retour par annulation : quantité avant/après + motif), création de vente, création/rôle/activation/PIN des utilisateurs, connexions.
  - Codes d'action : `ActionsAudit` (`journal_audit_dao.dart`). Le hash du PIN n'est jamais écrit dans le journal.
  - Écran Paramètres → Journal d'audit (propriétaire/gérant) : filtres Du / Au / Utilisateur, 200 entrées max affichées.
- Tests : 66 verts (`test/auth/*`, `test/database/audit_test.dart`, `test/app_flow_test.dart` = parcours complet premier lancement → ajout vendeur → connexion vendeur → menus masqués).

## 5 quater. Ce qui est fait (étape 4 : écrans Produits)

Routes : `/products` (liste), `/products/nouveau`, `/products/categories`, `/products/import`, `/products/:id` (fiche). Les routes fixes sont déclarées **avant** `:id`.

- **Liste** (`products_page.dart`) : recherche rapide (anti-rebond 250 ms) **uniquement sur la désignation**, sans accents ni majuscules (colonne `designation_normalisee`, indexée) ; filtre par catégorie ; tri alphabétique. Colonnes : Catégorie, Désignation, Forme/Dosage, Stock disponible, Prix de vente, Prochaine expiration. La référence et le code-barres ne sont **jamais** affichés à la place du nom. Tableau si largeur ≥ 760 px, cartes sinon (téléphone). Stock « Rupture » en rouge ; expiration en rouge si ≤ 30 j, orange si ≤ 90 j.
- **Fiche** (`produit_form_page.dart`, via `CatalogueService.enregistrer`) : seule la **désignation** est obligatoire ; référence et code-barres facultatifs (code-barres unique) ; case « Vendu sur ordonnance ». Section conditionnement : nom de la plus petite unité (comprimé, flacon…), boîte avec ou sans plaquettes, résumé « 1 boîte = 3 plaquettes × 10 comprimés = 30 comprimés ». Prix boîte / plaquette / détail, devise, unité de vente habituelle, seuil. Stock et lots en lecture seule (le stock ne se saisit jamais ici). Bouton Supprimer seulement avec `Permission.supprimer`.
- **Unités** : stock toujours en plus petite unité ; affichage décomposé `formaterQuantite` → « 2 boîtes + 7 comprimés » (ou « 2 boîtes + 2 plaquettes + 5 comprimés »). Vente possible à la boîte, à la plaquette (`UniteVente.plaquette`, nouvelle) ou au détail.
- **Catégories** (`categories_page.dart`) : ajouter, renommer, supprimer ; nom unique (sans accents/majuscules). Supprimer une catégorie **conserve** ses produits (sans catégorie).
- **Import Excel/CSV** (`import_produits_page.dart` + `import_produits.dart`) : `.xlsx` (paquet `excel`), `.csv`/`.txt` (séparateur `;` `,` ou tabulation détecté, guillemets, UTF-8 avec repli latin-1). `.xls` refusé avec message (« enregistrez en .xlsx ou .csv »). Écran de **correspondance des colonnes** : choix de la feuille, case « 1re ligne = en-têtes », une liste déroulante par champ, préremplie par `devinerCorrespondance` (mots-clés ; un en-tête contenant « code » ou « réf » n'est jamais pris comme désignation). Aperçu, erreurs par ligne (désignation vide, nombre invalide), devise par défaut, doublons (même désignation normalisée) : **ignorer** ou **mettre à jour** (seuls les champs présents dans le fichier ; la devise n'est changée que si le fichier donne des prix). Catégories créées automatiquement. Tout l'import = une transaction. **Le stock n'est pas importé** (il passe par les lots/achats).
- **Audit des prix** : toute modification de `prix_vente_boite`, `prix_vente_plaquette`, `prix_vente_unite` ou `devise` (fiche **et** import) passe par `ProduitsDao.modifier` → entrée `modification_prix` (ancien/nouveau JSON). Changer seulement la désignation n'est pas un changement de prix.
- Tests ajoutés : `test/core/utils_test.dart`, `test/products/{conditionnement,catalogue,import,produits_ecrans}_test.dart`, `test/database/migration_test.dart` (v1 → v2). Utilitaires de test widget : `test/outils_app.dart` (`demarrerConnecte`, `attendre`, `defilerJusqua`). **Total : 102 tests verts**, `flutter analyze` : 0 problème.

## 5 quinquies. Ce qui est fait (étape 5 : module Achats)

Routes : `/purchases` (historique), `/purchases/nouveau`, `/purchases/lots/:id` (détail d'un lot). Les lots de la fiche produit ouvrent aussi `/purchases/lots/:id`.

- **Nouvel achat** (`nouvel_achat_page.dart`) : fournisseur existant (liste), **nouveau** (nom obligatoire, téléphone facultatif) ou aucun. Lignes saisies dans une fenêtre (`ligne_achat_dialog.dart`) : produit cherché **par désignation** (si absent : « Créer le produit « X » », avec sa seule désignation et facultativement les unités par boîte) ; quantité en **boîtes ou unités** ; prix d'achat (par boîte ou par unité selon le mode) ; **devise par ligne** ; n° de lot facultatif ; date d'expiration au clavier (`31/05/2027`, `05/2027` = fin du mois, comme sur les boîtes) ou au calendrier ; refus d'un lot déjà périmé. Code et référence jamais demandés. Lignes modifiables/supprimables avant validation ; total par devise.
- **Validation** (`AchatsService.valider`) : **une seule transaction** pour nouveau fournisseur, nouveaux produits (un seul par désignation normalisée, réutilise un produit existant du même nom), achat, lignes et lots → le stock augmente. En cas d'échec, rien n'est écrit (testé : ni achat, ni lot, ni fournisseur, ni produit). Contrôles avant écriture : `AchatInvalideException(MotifAchat, ligne:)`. L'achat est attribué à l'utilisateur connecté.
- **Historique** (`purchases_page.dart` + `HistoriqueService.lister`) : une ligne par ligne d'achat ou par ligne de vente (= un lot consommé). Colonnes : Catégorie, Vendeur (utilisateur), Fournisseur, Date, Désignation (+ pastille Achat/Vente/Vente annulée), Prix (**montant de la ligne**), Quantité totale (« 2 boîtes + 7 unités »), Commentaire (pour une vente : son numéro), Date d'expiration du lot. Pour une vente, le fournisseur est celui du lot vendu. Filtre en haut **Achat / Vente / Tous** (Achat par défaut) ; 300 lignes max par type, plus récentes d'abord. Tableau si largeur ≥ 900 px, cartes sinon. Clic → détail du lot.
- **Détail d'un lot** (`lot_page.dart`) : n° de lot, expiration (rouge si périmé), quantités achetée / vendue / restante, prix d'achat unitaire, fournisseur, date d'achat (ou « stock initial »), enregistré par. Bouton **« Retirer ce lot »** (permission `supprimer`) : motif obligatoire (lot rappelé / produit contrefait / autre + précisions) → `LotsDao.retirerLot` : quantité restante **0**, `lots.motif_retrait` + `lots.retire_le`, entrée d'audit `retrait_lot` (quantité avant/après + motif). Irréversible ; bannière rouge « Lot retiré le … Motif : … ».
- Annuler une vente dont le lot a été retiré **ne remet pas** les unités en stock.
- Tests : `test/purchases/achats_test.dart` (dont « achat de 10 unités → stock 10 », tout-ou-rien, retrait, historique), `test/purchases/achats_ecrans_test.dart` (saisie complète à l'écran → stock 10 ; retrait depuis la fiche produit ; filtre), migration v2 → v3. **Total : 121 tests verts**, `flutter analyze` : 0 problème.

## 5 sexies. Ce qui est fait (étape 6 : caisse, reçus, annulation, licence, dettes)

Routes : `/sales` (caisse), `/sales/ventes` (ventes du jour), `/sales/ventes/:id` (détail), `/sales/dettes` (débiteurs, permission `encaissement`), `/sales/dettes/:id` (historique d'un client), `/settings/imprimante`. Les sous-pages de `/sales` s'empilent sur la caisse : **le panier en cours est conservé** quand on consulte les ventes ou les dettes.

- **Caisse** (`sales_page.dart`) : champ de recherche (focus automatique, anti-rebond 200 ms) **par désignation** ; un **code-barres** exact (douchette qui envoie Entrée) ajoute directement le produit, sinon Entrée ajoute le 1er résultat. Résultats avec stock, prix et pastille ORDONNANCE ; produit en rupture non cliquable. Panier : choix **Boîte / Plaquette / Détail (comprimé)**, quantité − / + (ou saisie), **prix affiché automatiquement** (catalogue), modifiable seulement avec `modifierPrixVente` (→ audit `prix_modifie_caisse`). Avertissements : prix manquant, stock insuffisant (rouge, contrôle avant encaissement). Totaux **USD et CDF** au taux du jour. Deux colonnes ≥ 900 px, une colonne sur téléphone.
- **Taux du jour** : si aucun taux n'est saisi **aujourd'hui**, il est demandé à l'ouverture de la caisse (prérempli avec le dernier taux) et avant tout encaissement. Pastille « Taux : 1 $ = 2 800 FC » dans l'en-tête, modifiable avec `finances`. Chaque saisie est auditée (`taux_du_jour`).
- **Encaissement** (`paiement_dialog.dart`) : devise de paiement (USD ou CDF, montants affichés), **Espèces** (montant reçu facultatif → monnaie à rendre), **M-Pesa / Orange Money / Airtel Money** (référence de transaction **obligatoire**, saisie manuelle en V1), **Crédit** (client existant ou nouveau, **obligatoire** → dette créée). Interface `PasserellePaiement` (`paiement_mobile.dart`) : V1 = `SaisieManuelleReference` ; une API se branchera par `PasserellesPaiement({ModePaiement.mpesa: …})` sans toucher à la caisse.
- **Validation** (`CaisseService.valider`) : une transaction ; la vente est enregistrée **dans la devise de paiement** (prix des lignes convertis au taux ; CDF arrondi au franc) ; sortie **FEFO** ; **refus si stock insuffisant** (rien n'est écrit) ; **prix d'achat** du lot copié sur chaque ligne de vente (bénéfice).
- **Ordonnance** : bandeau orange dans le panier et dans l'encaissement ; nom du patient et du prescripteur **facultatifs mais tracés** (`ventes.nom_patient`, `ventes.nom_prescripteur`, repris dans l'audit et sur le reçu).
- **Reçu** : ESC/POS 58 mm (32 caractères) ou 80 mm (48) : nom/adresse/téléphone de la pharmacie, n° de vente, date, vendeur, client, articles, **total dans les deux monnaies**, taux, mode de paiement, référence, patient/prescripteur. Impression automatique après la vente (réglable), réimpression et **aperçu à l'écran** depuis le détail d'une vente. Si l'impression échoue, la vente reste enregistrée (message). Accents retirés par défaut (option PC850).
- **Imprimante** (Paramètres → Imprimante de reçus, réglage **propre à l'appareil**, table `reglages_appareil`, jamais synchronisée) : Android = **Bluetooth** (imprimante appairée, `print_bluetooth_thermal`) ; Windows = **imprimante installée** (USB) en données brutes via le spouleur (`win32` : `OpenPrinter` / `StartDocPrinter` RAW / `WritePrinter`). Largeur 58/80, impression auto, accents, ticket de test.
- **Annulation** (détail d'une vente) : **propriétaire ou gérant uniquement**, **motif obligatoire** (`ventes.motif_annulation`) ; le stock retourne dans le **lot d'origine**, la dette éventuelle est annulée, audit `annulation` (numéro + motif).
- **Licence** : en version gratuite, la **31e vente du mois est refusée** (`LicenceRequiseException`, contrôle dans la transaction de `VentesDao.enregistrerVente`) avec un message qui invite à activer la licence. Les ventes annulées **comptent** dans le quota. Licence active (`parametres.licence_active`) = illimité.
- **Dettes** : liste des clients débiteurs (reste dû par devise, nombre de dettes, plus ancienne d'abord) ; fiche client : reste dû, **remboursement partiel** (montant, devise, mode, référence Mobile Money) réparti sur les dettes **les plus anciennes d'abord** (une transaction, refus si supérieur au dû), historique des dettes et des remboursements (qui a encaissé). Chaque remboursement est audité.
- Tests : `test/sales/caisse_test.dart` (23 : **stock 10 → vente de 3 → 7**, FEFO, refus stock insuffisant, devises, Mobile Money, crédit, prix modifiés, ordonnance, annulation, licence, taux, dettes), `recu_test.dart` (mise en page, ESC/POS, réglages), `imprimantes_windows_test.dart` (Windows seulement), `caisse_ecrans_test.dart` (6 parcours à l'écran : taux → recherche → 3 unités → espèces → **écran Produits « 7 unités »** ; stock insuffisant ; annulation gérant ; caissier sans bouton Annuler ; remboursement partiel ; 31e vente bloquée), migration v3 → v4. **Total : 160 tests verts**, `flutter analyze` : 0 problème.

## 5 septies. Ce qui est fait (étape 7 : module Alertes)

Routes : `/alerts` (onglet Péremption), `/alerts?onglet=stock`, `/alerts/requisition`. Permission `alertes` (propriétaire, gérant).

- **Règle de péremption** (`alerts/domain/regles_alertes.dart`, seul endroit) : un lot est **« bientôt »** s'il expire dans **3 mois ou moins** (aujourd'hui + 3 mois, même quantième ramené au dernier jour du mois : 30/11 → 28 ou 29/02), **« périmé »** si sa date est passée (utilisable jusqu'à la fin du jour d'expiration, comme la règle du stock).
- **Marquage** (`alerts/presentation/marquage.dart`) : **bordure rouge** = bientôt ; **fond rouge clair + bordure** = périmé (texte noir lisible) ; **orange** = stock bas. Appliqué :
  - **liste des produits** : bordure rouge si le prochain lot vendable expire dans ≤ 3 mois ; fond rouge s'il reste du stock périmé (« dont périmé : … (bloqué) ») ; colonne **Stock en orange** si stock ≤ seuil ; date de prochaine expiration en rouge si ≤ 3 mois ;
  - **fiche produit** : les lots avec du reste, **périmés compris** (fond rouge, « PÉRIMÉ — bloqué à la vente »), « Expire dans N jours » si ≤ 3 mois ;
  - **caisse** (« articles ») : bordure rouge sur le résultat et la ligne du panier si le prochain lot vendu (FEFO) expire dans ≤ 3 mois.
- **Lots expirés bloqués à la vente** : déjà garanti par la règle du stock (ils ne comptent plus et la sortie FEFO ne les prend jamais) ; testé (stock seulement périmé → vente refusée ; périmé + valide → seul le valide sort). Pour les sortir des alertes : « Retirer ce lot » depuis l'alerte (page du lot).
- **Stock bas** : stock disponible (hors périmés) **≤ seuil** (`produits.seuil_alerte_stock`, **3 par défaut**, modifiable sur la fiche, exprimé dans l'unité de vente du produit). Une seule règle : `seuilEnUnites` / `estStockBas` (`stock_dao.dart`). Un produit jamais approvisionné (stock 0) est donc en stock bas.
- **Écran Alertes** : onglets « Péremption (n) » (périmés d'abord, du plus ancien, puis expiration la plus proche ; clic → page du lot) et « Stock bas (n) » (ruptures d'abord, puis stock/seuil le plus bas ; clic → fiche produit).
- **Compteurs** : badge rouge sur l'entrée **Alertes** du menu (péremption + stock bas) ; **tableau de bord** : « Lots à surveiller (dont N périmés) » et « Produits en stock bas », cliquables.
- **Calcul local** (`AlertesService`, aucune connexion) via `alertesProvider`, recalculé : à l'ouverture (1re lecture), au **retour au premier plan** (`AppLifecycleListener` dans `MainShell`) et après **chaque achat, vente, annulation, remboursement, retrait de lot, modification/import de produit** — tous passent par `rafraichirCatalogue` (appelé par `rafraichirAchats` / `rafraichirVentes`), qui invalide les alertes. Tout nouvel écran qui modifie le stock doit appeler l'une de ces fonctions.
- **Liste de réquisition** (`requisition_page.dart`) : produits en stock bas, **quantité suggérée = 2 × seuil − stock** (unité de vente, au moins 1), ajustable (− / +) ou décochable ; regroupés par **dernier fournisseur** connu (dernier achat). Actions : **WhatsApp** (lien `https://wa.me/?text=…`, paquet `url_launcher`, l'utilisateur choisit le destinataire ; `<queries>` VIEW https ajouté au manifeste Android), **Imprimer** (imprimante de reçus de l'appareil, `ticketRequisition`), **Copier le texte**. Aperçu du message à l'écran.
- Tests : `test/alerts/alertes_test.dart` (11 : règle des 3 mois et fins de mois, tri, exclusions lot vide/produit supprimé, stock bas et seuil par produit, drapeaux du catalogue, **lots expirés bloqués à la vente**, quantité suggérée, dernier fournisseur, texte WhatsApp), `test/alerts/alertes_ecrans_test.dart` (3 : bordure/fond/orange dans la liste et la fiche ; badge, tableau de bord, onglets, réquisition → lien WhatsApp ; **badge recalculé après une vente à la caisse**). `demarrerConnecte` accepte des `overrides` Riverpod. **Total : 174 tests verts**, `flutter analyze` : 0 problème.

## 5 octies. Ce qui est fait (étape 8 : inventaire journalier, inventaire physique, clôture de caisse)

Routes : `/inventory` (onglet Inventaire journalier), `/inventory?onglet=physique`, `/sales/cloture` (permission `clotureCaisse` : caissier, gérant, propriétaire ; bouton « Clôture de caisse » dans l'en-tête de la caisse). L'Inventaire reste réservé au propriétaire et au gérant (permission `inventaire`).

- **Inventaire journalier** (`inventaire_journalier.dart` + `InventaireService.journee`) : sélecteur de date (jour précédent / calendrier / suivant / Aujourd'hui). Une ligne par vente × produit × mode (boîte/plaquette/détail), ordre chronologique. Colonnes : Heure, **Désignation** (jamais de code ni de référence), Quantité (« 2 boîtes », « 3 comprimés »), Prix unitaire, Total, Vendeur, Mode de paiement. Tableau ≥ 900 px, cartes sinon ; clic → détail de la vente. **Totaux par mode de paiement et par monnaie** (USD et CDF jamais additionnés ni convertis) + total par monnaie. Ventes annulées **listées barrées**, **exclues** des totaux.
- **Inventaire physique** (`inventaire_physique.dart`) : recherche par désignation ; par produit : stock théorique, bouton **Compter** (boîtes pleines + plaquettes pleines + unités isolées → total en unités, écart en direct), puis **Compté** et **Écart** (rouge = manque, orange = excédent). On compte le stock **vendable** (lots périmés exclus, comme la règle du stock). Les comptages restent en mémoire pendant la séance (non enregistrés) ; seules les corrections sont écrites.
- **Correction** (propriétaire/gérant, `InventaireService.corriger` → `LotsDao.ajusterInventaire`, une transaction) : motif obligatoire (Casse / Perte ou vol / Erreur de saisie / Autre + précisions) ; **manque** retiré des lots FEFO ; **excédent** = nouveau lot `INVENTAIRE` au prix d'achat du dernier lot, **date d'expiration obligatoire** (lue sur les boîtes, non dépassée). Une entrée d'audit `ajustement_inventaire` par lot touché (quantité avant/après, théorique, compté, écart, motif). Puis `rafraichirCatalogue` (alertes recalculées).
- **Clôture de caisse** (`cloture_page.dart` + `ClotureService`) : **une seule caisse** (le tiroir), clôturée par équipes successives ; chaque clôture couvre **[clôture précédente, maintenant)** (ou depuis le début du jour si aucune), tous vendeurs confondus. **Attendu = ventes en espèces + dettes remboursées en espèces**, par monnaie ; **Mobile Money** (ventes + remboursements) et **crédit** affichés à part (« Hors caisse »), jamais dans l'attendu. Argent compté USD et CDF (champ vide = 0), écart en direct (compté − attendu), commentaire facultatif, confirmation « définitive ». L'attendu est **recalculé à l'enregistrement** ; le détail est figé en JSON (`clotures_caisse.details`) pour réimprimer à l'identique. Audit `cloture_caisse`.
- **Clôture non modifiable** : aucune méthode de modification dans `CloturesCaisseDao` **et** deux déclencheurs SQLite (`clotures_caisse_figees_maj` / `_suppr`) refusent tout UPDATE des colonnes métier et tout DELETE (`RAISE(ABORT, 'cloture_caisse_figee')`). Seuls `synced` et `updated_at` restent modifiables (synchronisation future).
- **Ticket de clôture** (`ticketCloture`, 58/80 mm) : pharmacie, date, caissier, période, nombre de ventes ; par monnaie : ventes espèces, dettes réglées, attendu, compté, écart signé ; Hors caisse ; commentaire ; signature. Impression automatique si une imprimante est réglée, puis fenêtre Aperçu / Imprimer ; historique des clôtures avec aperçu et réimpression. `recu_actions.dart` : `imprimerTicket` / `afficherTicket` génériques.
- Tests : `test/sales/cloture_test.dart` (attendu espèces seulement, remboursements, période après la clôture précédente, écarts + détail + audit, vendeur refusé, montant négatif, **UPDATE/DELETE refusés par la base**, historique, ticket ≤ 32 colonnes), `test/inventory/inventaire_test.dart` (manque FEFO, excédent → lot INVENTAIRE, date obligatoire, sans écart, motif vide, caissier refusé, totaux journaliers), `test/inventory/inventaire_ecrans_test.dart` (journalier ; comptage + correction + audit ; caissier sans menu Inventaire ; clôture complète à l'écran), migration v4 → v5. **Total : 195 tests verts**, `flutter analyze` : 0 problème.

## 5 nonies. Ce qui est fait (étape 9 : module Finances)

Route : `/finance` (permission `finances` : propriétaire et gérant ; menu masqué pour caissier et vendeur).

- **Charges** (`FinanceService.ajouterCharge` / `supprimerCharge`, table `charges` existante, aucune migration) : type **Loyer / Transport / Salaires des travailleurs / Autre**, montant (> 0), devise USD ou CDF, date (par défaut aujourd'hui si la période affichée le contient), description (**obligatoire pour « Autre »**). Ajout tracé (`creation`, table `charges`), suppression logique tracée (`suppression`). Liste des charges de la période sous le rapport, avec suppression.
- **Rapport journalier / mensuel** (`FinanceService.rapport`, sélecteur Jour/Mois + précédent/calendrier/suivant) : chiffre d'affaires (ventes **validées**, crédit compris, annulées exclues), **coût d'achat** = Σ `quantite_unites × prix_achat_unitaire` des lignes de vente (devise du lot), **bénéfice brut**, **charges** (détail par type), **gain net**, **valeur du stock** vendable au prix d'achat (+ stock périmé à part, « perte »), **dettes clients** non payées (reste dû). Stock et dettes = **situation actuelle** (pas historisée).
- **Monnaies** : tout en **USD** (centimes) avec l'**équivalent CDF**. Conversions CDF → USD : ventes et coûts au **taux de chaque vente** (`ventes.taux_du_jour`), charges au **taux de leur jour**, stock/dettes au **taux de référence** = dernier taux connu à la fin de la période (aujourd'hui si en cours). L'équivalent CDF affiché utilise ce taux de référence. Sans aucun taux saisi : montants CDF ignorés + avertissement. Lignes vendues sans prix d'achat (0) comptées → avertissement « bénéfice surestimé ».
- **Graphique** (`graphique_finance.dart`, mois seulement) : barres groupées ventes (bleu `#257DE0`) / bénéfice brut (orange `#F47230`) par jour, un seul axe USD, bénéfice négatif sous l'axe, légende, toucher/glisser = valeurs du jour. Palette validée (daltonisme ΔE 26,6) ; l'orange < 3:1 sur blanc ⇒ **tableau « Détail par jour »** sous le graphique (vue texte). Aucune dépendance de graphique (CustomPainter, léger).
- **Exports** (`exports_finance.dart`) : **Rapport PDF** et **Rapport Excel** (feuilles Rapport, Par jour [mois], Charges ; montants en nombres USD et CDF) ; **Inventaire et lots** PDF (A4 paysage) / Excel pour l'inspection : chaque lot avec du reste, **périmés compris**, désignation, catégorie, n° de lot, expiration, quantité (« 2 boîtes + 7 comprimés »), prix d'achat unitaire, valeur, fournisseur (via la ligne d'achat), état (PÉRIMÉ / ≤ 3 mois / normal) + résumé. Enregistrement via `FilePicker.saveFile` (dialogue Windows ; sélecteur de fichiers Android) derrière `enregistrerFichierProvider` (remplacé dans les tests). Noms : `rapport_2026-12.pdf`, `rapport_2026-12-05.xlsx`, `inventaire_lots_2026-12-05.pdf`.
- **PDF** : paquet `pdf` 3.12 (pur Dart). Polices intégrées Helvetica = **Latin-1 seulement** : tout texte passe par `textePdf` (espaces fines, tirets longs, œ, ≈… remplacés). Le message « Helvetica has no Unicode support » en test est un simple avertissement de mode debug. Pour d'autres alphabets un jour : embarquer une police TTF en asset (jamais téléchargée).
- Tests : `test/finance/finance_test.dart` (8 : chiffres du jour avec vente CDF, crédit, annulée, autre jour, charges USD/CDF, stock vendable/périmé, dettes après remboursement partiel ; ligne sans prix d'achat ; 31 points du mois ; règles et audit des charges ; lots pour inspection + Excel/PDF ; exports du rapport ; `textePdf`), `test/finance/finance_ecrans_test.dart` (2 : rapport à l'écran USD + CDF, ajout d'une charge → gain net, PDF exporté, mois → graphique touché + tableau, Excel du mois et des lots ; caissier sans menu). **Total : 205 tests verts**, `flutter analyze` : 0 problème.

## 5 decies. Ce qui est fait (étape 10 : synchronisation Supabase, patron à distance, sauvegarde)

Code : `lib/core/sync/` (moteur, serveur, compte, contrôleur, indicateur), `lib/features/sync/presentation/` (pages compte et paramètres), `lib/features/patron/` (tableau du patron), `supabase/migrations/20261205000000_pharmagest_sync.sql`.

- **Serveur (Supabase)** : la migration SQL est **générée** depuis le schéma Drift (`genererSqlSupabase`, `schema_supabase.dart`) ; un test vérifie que le fichier est à jour (`flutter test test/sync/schema_supabase_test.dart --update-goldens` pour le régénérer **après toute évolution du schéma local**, puis l'appliquer sur Supabase). Mêmes 18 tables que la base locale (sans `synced`, sans `reglages_appareil`) + `pharmacie_id` (= `parametres.id` local), `recu_le` (heure de réception, curseur), `appareil_id`. Index `(pharmacie_id, recu_le, id)`. Pas de clés étrangères côté serveur (sauf `pharmacie_id`), pas d'unicité du numéro de vente (une collision bloquerait l'envoi).
- **Comptes et RLS** : tables `pharmacies` (id, nom, proprietaire_id) et `membres` (rôle `proprietaire` = lecture+écriture, `lecteur` = lecture). Fonctions `security definer` : `est_membre`, `peut_ecrire`, `creer_pharmacie(p_id, p_nom)` (refuse une pharmacie d'un autre compte), `mes_pharmacies()`. Politiques : SELECT si membre, INSERT/UPDATE si écrivain, **aucune politique DELETE**. Chaque pharmacie ne voit que ses lignes.
- **Règles serveur (déclencheurs)** : `recu_le := clock_timestamp()` ; `pharmacie_id` immuable ; **la version la plus récente gagne** (UPDATE ignoré si `updated_at` plus ancien, seulement au niveau 1 de déclencheur) ; `lots.quantite_restante_unites` n'est **jamais** écrit par un appareil (0 à l'insertion, ancien reste à la mise à jour) ; chaque `mouvements_lots` reçu **s'ajoute** au reste du lot ; mouvements et clôtures figés (UPDATE ignoré). Temps réel : publication `supabase_realtime` sur ventes, journal_audit, clotures_caisse, lots, charges.
- **Schéma local v6** : table `mouvements_lots` (lot_id, delta, date) remplie par **déclencheurs SQLite** sur `lots` (insertion et changement du reste), sauf pendant l'application de données reçues (marqueur `reglages_appareil.sync.application` posé dans la transaction). Migration : le reste actuel de chaque lot devient son mouvement initial. Numéro de vente avec **code appareil** : `V20261205-K7Q2-0001` (`db.codeAppareil()`, 4 caractères) ; identifiant d'appareil `db.appareilId()`.
- **Moteur** (`MoteurSync`) : `synchroniser()` = réception puis envoi. **Envoi** : par table (ordre des dépendances, `tablesSynchronisees`), paquets de 100 lignes `synced = 0` ; une ligne n'est marquée `synced = 1` qu'après l'accusé **et** si `updated_at` n'a pas changé ; mouvements et clôtures en « insertion seule » (`ignoreDuplicates`) ⇒ un renvoi après coupure n'additionne jamais deux fois. **Réception** : curseur `(recu_le, id)` par table (`reglages_appareil sync.curseur.<table>`), page appliquée + curseur avancé dans la même transaction ; relecture de 10 s au début (transactions serveur lentes) ; lignes envoyées par l'appareil lui-même exclues (sauf `lots`) ; lot reçu : reste = reste serveur + mes mouvements pas encore envoyés (≥ 0) ; ligne locale non envoyée et plus récente : conservée ; contrainte locale violée : ligne ignorée et comptée (`conflits`). Écritures SQL brutes ⇒ `notifyUpdates` pour les flux Drift.
- **Contrôleur** (`SyncController`, `syncControllerProvider`) : synchronise au démarrage, au retour au premier plan, 5 s après une écriture locale (seulement s'il y a des lignes en attente), à chaque événement temps réel, puis toutes les 5 min (2 min en mode patron) ; hors ligne : nouvel essai 30 s → 10 min. **Indicateur** `IndicateurSync` (barre du haut du MainShell et du tableau patron) : « Hors ligne (· N en attente) », « Synchronisation… », « À jour (il y a X min / h / j) », « Synchronisation refusée » ; toucher = synchroniser. Masqué si l'appareil n'est pas lié.
- **Compte en ligne** (`CompteDistant` : `CompteSupabase` / `CompteIndisponible` sans configuration / `CompteMemoire` en test) : e-mail + mot de passe Supabase Auth, distinct des PIN du comptoir. **Liaison** : Paramètres › Synchronisation et sauvegarde (propriétaire) → se connecter / créer un compte → « Lier cette pharmacie et sauvegarder » (refusé si le compte a déjà une autre pharmacie) → tout l'historique part.
- **Sauvegarde / restauration** : appareil neuf → premier lancement → « Restaurer une sauvegarde » → compte → choix de la pharmacie → réception complète (comptes PIN compris) → connexion par PIN. Coupure pendant la restauration : un nouvel essai reprend (pas de refus « appareil non vide » pour la même pharmacie).
- **Patron à distance** : premier lancement → « Patron à distance » → même compte → réception complète, `sync.mode = patron`, **lecture seule** (le moteur n'envoie rien ; `EtatAuth.modePatron` ⇒ seule la route `/patron`, sans PIN). Tableau (`PatronService`) : ventes du jour (nombre, CA USD ≈ CDF, annulées), encaissements par mode (ventes + remboursements, crédit à part), bénéfice brut du jour et du mois, gain net du mois, stock bas, péremptions, 15 dernières actions du journal. **Notifications dans l'application** (7 derniers jours, depuis le journal d'audit reçu) : vente annulée (numéro + motif), écart de caisse (clôture avec écart ≠ 0), prix modifié (catalogue ou en caisse) ; compteur « N nouvelles alertes », bandeau à l'arrivée, « Marquer comme lu » (`reglages_appareil patron.vu`).
- **Mise en service** : (1) projet Supabase → éditeur SQL → exécuter `supabase/migrations/20261205000000_pharmagest_sync.sql` (rejouable) ; (2) lancer l'app avec `--dart-define=SUPABASE_URL=… --dart-define=SUPABASE_PUBLISHABLE_KEY=…` ; (3) si la confirmation d'e-mail est active dans Supabase Auth, le propriétaire clique le lien avant de se connecter. **Le SQL n'a pas pu être exécuté ici** : à valider sur un vrai projet.
- Tests : `test/sync/sync_test.dart` (**20 ventes hors ligne → retour d'internet → 20 ventes, 20 lignes, 21 mouvements, aucun doublon, 2e synchro n'envoie rien** ; coupure au milieu d'un envoi ; restauration + PIN ; deux appareils vendent le même lot hors ligne → 85 ; dernière modification gagne ; patron n'envoie rien), `serveur_memoire.dart` (mêmes règles que les déclencheurs SQL), `sync_service_test.dart` (liaison, refus, restauration coupée/reprise, mode patron, tableau + notifications, libellés de l'indicateur), `sync_ecrans_test.dart` (parcours patron complet avec notification en temps réel ; liaison depuis les Paramètres puis hors ligne), `schema_supabase_test.dart`, migration v5 → v6. **Total : 224 tests verts**, `flutter analyze` : 0 problème.

## 5 undecies. Ce qui est fait (étape 11 : licence, accueil, paramètres, langues, optimisation, livraison)

Code : `lib/core/licence/jeton_licence.dart`, `lib/features/licence/`, `lib/features/dashboard/`, `lib/features/settings/` (data + pages), `supabase/functions/activer-licence/index.ts`, `tool/licence_cles.dart`, `tool/construire.ps1`, `windows/installer/pharmagest.iss`, `docs/GUIDE_UTILISATION.md`.

- **Licence** (Paramètres › Licence, propriétaire, route `/settings/licence`) : saisie `PHG-XXXX-XXXX-XXXX` (alphabet sans 0/O/1/I, saisie normalisée). **Vérification en ligne une seule fois** : fonction Supabase `activer-licence` (table `public.licences` : cle, active, expire_le, pharmacie_id, appareil_id, activee_le, note ; RLS sans politique = invisible aux clients) qui lie la clé à la pharmacie (atomique, première pharmacie gagnante) et renvoie un **jeton signé Ed25519** = base64url(JSON {v, cle, pharmacie, emise, expire}) « . » base64url(signature). L'app vérifie le jeton **hors ligne** avec la clé publique (`--dart-define=LICENCE_CLE_PUBLIQUE`, base64 32 octets) : signature, pharmacie (`parametres.id`), échéance. Jeton stocké dans `parametres.licence_cle` (+ `licence_active`) ⇒ synchronisé et restauré avec la pharmacie ; **modifier la base à la main ne suffit pas** (le quota de `VentesDao` passe par `db.licenceEstValide()` → crochet `controleLicence` posé par `appDatabaseProvider` ; null dans les tests ⇒ le drapeau seul compte). Clé privée : secret Supabase `LICENCE_CLE_PRIVEE_JWK`, jamais dans l'app. Audit `activation_licence` (clé + échéance, pas le jeton). Erreurs traduites (`LibellesLicence.erreurLicence`).
- **Compteur de la version gratuite** (`CompteurVentesGratuites`) : « 12 / 30 ventes ce mois » + barre (orange ≤ 5 restantes, rouge à 0), sur l'accueil et en pastille dans l'en-tête de la caisse ; masqué si licence active ; touché par le propriétaire → page Licence. `etatLicenceProvider` invalidé par `rafraichirVentes`. Le dialogue « Licence requise » propose « Activer la licence » au propriétaire.
- **Accueil** (`DashboardPage`) : grand bouton **Nouvelle vente**, compteur gratuit, ventes du jour (CA USD ≈ CDF, nombre, annulées) et bénéfice brut (permission `finances`, `TableauBordService` → `FinanceService.rapport`), alertes péremption / stock bas, carte **synchronisation** (indicateur, en attente, erreur ; sinon « non liée » + bouton Activer, ou « version sans serveur »). Recalculé à chaque réception de données (`revision` du `SyncController`). Le vendeur arrive directement à la caisse.
- **Paramètres** : Pharmacie (`/settings/pharmacie` : nom, adresse, téléphone = en-tête du reçu ; `ParametresService`, audit `modification_parametres` avec ancienne/nouvelle valeur), Taux du jour (dialogue `saisirTaux` → `CaisseService.definirTauxDuJour`), Seuils d'alerte (`/settings/seuils` : péremption 1–12 mois, seuil de stock proposé aux **nouveaux** produits), Imprimante, Langue, Employés, Journal, Sauvegarde manuelle (`/settings/sauvegarde`, propriétaire), Synchronisation, Licence.
- **Schéma local v7** : `parametres.mois_alerte_peremption` et `parametres.seuil_stock_defaut` (défaut 3). `moisAlertePeremption` (`regles_alertes.dart`) est désormais une **variable** réglée par `appliquerSeuilPeremption` au chargement (`AuthController._charger`) et à l'enregistrement des seuils (une valeur reçue par la synchro s'applique au prochain démarrage). Textes « ≤ {mois} mois » (`tableauPeremption`, `inspectionBientot`).
- **Sauvegarde manuelle** (`SauvegardeService`) : **export** = `VACUUM INTO` (copie cohérente, compacte, même en cours d'utilisation) → fichier `pharmagest_AAAA-MM-JJ.pgsauv` via `enregistrerFichierProvider` ; audit `sauvegarde`. **Restauration** : en-tête SQLite + `user_version` vérifiés sans ouvrir (refus si version plus récente), copie déposée en `pharmagest.sqlite.restauration`, ouverte et **migrée**, contrôle d'une pharmacie, réglages de **cet appareil** recopiés (imprimante, langue, `appareil.id/code` ⇒ numéros de vente inchangés ; curseurs de synchro remis à zéro ; liaison `sync.*` retirée si autre pharmacie), audit `restauration` ; la base ouverte n'est **pas** touchée : le remplacement se fait **au prochain démarrage** dans `databasePath` de `driftDatabase` (`appliquerRestaurationEnAttente`, ancienne base gardée en `.avant-restauration`). Restauration annulable avant redémarrage. Chemin de la base : `cheminBaseDonnees()` = Documents/pharmagest.sqlite (même emplacement qu'avant).
- **Langues** : `app_sw.arb` et `app_ln.arb` = copies du français (à traduire), réglage d'appareil `langue` (`langueProvider`, Paramètres › Langue). Lingala : textes système Material/Widgets/Cupertino **repris du français** (`_RepliFrancais` dans `app.dart`, paquet `cupertino_ui` déclaré). Un test vérifie que sw/ln ont exactement les clés du français.
- **Appareils modestes** : catalogue **paginé par 50** (`taillePageListe`, page suivante chargée en fin de liste, ancienne liste gardée à l'écran pendant le chargement ; requête `LIMIT n+1`) ; inventaire physique limité à 200 lignes (recherche) ; journal d'audit déjà limité. **Aucune image** n'est chargée par l'app (rien à compresser). Démarrage : aucun appel réseau bloquant (Supabase n'est qu'initialisé), base ouverte paresseusement, pas d'animation de page. APK par processeur (`--split-per-abi`) et R8 (défaut Flutter).
- **Livraison** : `tool/construire.ps1 [-Cible apk|windows|tout]` (config publique `config/production.json`, cf. `config/production.exemple.json`) ; signature Android via `android/key.properties` (modèle `key.properties.exemple`, sinon clé de débogage) ; installateur **Inno Setup 6** `windows/installer/pharmagest.iss` (par utilisateur, sans droits admin, raccourci bureau, données conservées). **Builds non produits sur cette machine** : pas d'Android SDK utilisable (licences à accepter par le développeur), Visual Studio sans « Développement Desktop en C++ », Mode développeur Windows inactif (symlinks), Inno Setup absent.
- **Guide** : `docs/GUIDE_UTILISATION.md` (installation, premier lancement, première vente, achat, clôture, sauvegarde, problèmes courants).
- **Mise en service licence** : (1) `dart run tool/licence_cles.dart paire` → clé publique dans `config/production.json`, JWK privée → `supabase secrets set LICENCE_CLE_PRIVEE_JWK='…'` ; (2) appliquer la migration SQL régénérée (table `licences`) ; (3) `supabase functions deploy activer-licence --no-verify-jwt` ; (4) `dart run tool/licence_cles.dart cles 10` → exécuter l'INSERT. **Non testé sur un vrai projet Supabase.**
- Tests : `test/licence/licence_test.dart` (15 : normalisation, jeton accepté/refusé [autre pharmacie, échu, falsifié, autre signataire, sans clé publique], activation une fois puis hors ligne + audit, refus [rôle, format, inconnue, déjà utilisée, hors ligne, indisponible, jeton d'une autre clé], drapeau modifié à la main refusé par le quota, ventes au-delà du quota, licence échue), `test/settings/sauvegarde_test.dart` (10 : export → vente → restauration au redémarrage avec réglages conservés, annulation, fichiers refusés, gérant refusé, en-tête du reçu + audit, seuils appliqués, caissier refusé), `test/settings/parametres_ecrans_test.dart` (10 : accueil, vendeur, pages Pharmacie / Seuils / Langue / Licence / Sauvegarde, gérant, pagination 60 produits, clés des traductions), migration v6 → v7. **Total : 255 tests verts**, `flutter analyze` : 0 problème.

**Écrans métier restants** : stock initial à la mise en service.

## 6. Décisions et pièges techniques

- **Flutter 3.50** : le gabarit utilise `package:material_ui/material_ui.dart`. `package:flutter/material.dart` est **déprécié** → importer `material_ui`. Pour les localisations Material, utiliser `GlobalMaterialLocalizations.delegates` de `material_ui` (celui de `flutter_localizations` est déprécié et provoque un conflit de noms).
- **l10n** : `l10n.yaml` avec `nullable-getter: false` → `AppLocalizations.of(context).xxx` sans `!`. Langues : `app_fr.arb` (modèle), `app_sw.arb`, `app_ln.arb` ; **toute nouvelle clé doit être ajoutée aux trois fichiers** (test dans `parametres_ecrans_test.dart`). Flutter ne fournit pas les textes système en lingala : repli français (`delegatesPharmaGest`, `app.dart`).
- **Thème** : `base.textTheme` n'a pas de tailles à ce stade ; toujours définir des `fontSize` explicites avant d'appeler `.apply(fontSizeFactor: …)`.
- **Licence** : jeton Ed25519 vérifié hors ligne (`VerificateurLicence`) ; ne jamais tester `parametres.licence_active` seul, passer par `db.licenceEstValide()` / `LicenceService.etat()`. Clé privée uniquement dans le secret Supabase `LICENCE_CLE_PRIVEE_JWK`.
- **Supabase** : configuré uniquement par `--dart-define=SUPABASE_URL=… --dart-define=SUPABASE_PUBLISHABLE_KEY=…` (`anonKey` est déprécié). Sans ces valeurs, l'app est 100 % locale. Ne **jamais** embarquer la clé `service_role`.
- **SQLite** : `drift_flutter` (`driftDatabase(name: 'pharmagest')`, chemin explicite `cheminBaseDonnees()` = Documents/pharmagest.sqlite ; une restauration manuelle en attente y est appliquée avant l'ouverture). `sqlite3_flutter_libs` est en fin de vie, retiré. Pour le **web**, il faudra ajouter `sqlite3.wasm` et `drift_worker.js` dans `web/` (étape ultérieure).
- **Android** : permission `INTERNET` ajoutée au manifeste principal (nécessaire en release pour la sync).
- **Montants** : entiers en **centimes** (USD et CDF ×100), jamais de `double`. Seul `taux_change.usd_vers_cdf` / `ventes.taux_du_jour` est un REAL (CDF pour 1 USD).
- **Quantités** : toujours en **unités de base** (comprimé, flacon…). `unites_par_boite` = total d'unités dans une boîte (10 × 3 = 30).
- **Ventes** : `LigneVenteSaisie.quantite` est en boîtes (mode boîte), en plaquettes (mode plaquette) ou en unités (mode détail) ; `prix_unitaire` = prix d'une boîte, d'une plaquette ou d'une unité selon le mode. Les prix sont fournis dans la devise de la vente (la conversion est à faire par l'appelant).
- **Seuil d'alerte** : exprimé dans l'unité de vente du produit (3 boîtes si `unite_vente = boite`, 3 plaquettes si `plaquette`, 3 unités si `detail`). Alerte si stock ≤ seuil (`seuilEnUnites` / `estStockBas`, `stock_dao.dart`).
- **Péremption** : seuil réglable (défaut 3 mois) = variable `moisAlertePeremption` (`regles_alertes.dart`, `appliquerSeuilPeremption`) ; ne jamais recoder ce calcul ailleurs. Un test qui change le seuil le remet à `moisAlertePeremptionDefaut` dans son `tearDown`.
- **Enums** : stockés en code texte stable (`orange_money`, `en_cours`…) via `CodeEnumConverter` (`enums.dart`). Ne jamais renommer un code sans migration.
- **Écarts au cahier des charges (étape 2)** : ajout de `produits.devise` (défaut USD), `lignes_vente.total_ligne`, `dettes.devise` ; `clotures_caisse.ecart` remplacé par `ecart_usd` + `ecart_cdf` ; colonne `table` du journal nommée `nom_table` (mot réservé SQL) ; `paiements_dette` = dette_id, montant, date, mode_paiement, reference_paiement, utilisateur_id. Statuts : vente `validee`/`annulee`, dette `en_cours`/`payee`/`annulee`.
- **Dates** : stockées en secondes Unix (mode par défaut de Drift). `updated_at` a donc une précision à la seconde.
- **Numéro de vente** : `V20261205-K7Q2-0001` (date, code de l'appareil, séquence locale à l'appareil) : deux appareils ne produisent jamais le même numéro.
- **Synchronisation — règles à respecter dans tout nouveau code** : toute écriture passe par Drift/DAO (`synced = 0` et `updated_at` à jour ; `db.modifier`, `supprimerLogiquement`) ; ne **jamais** supprimer physiquement une ligne synchronisée ; ne jamais écrire `lots.quantite_restante_unites` en dehors d'un UPDATE SQLite normal (les déclencheurs en tirent les mouvements) ; nouvelle table ⇒ l'ajouter à `tablesSynchronisees` (ordre parent → enfant), incrémenter le schéma, puis régénérer et appliquer la migration Supabase.
- **Tests widget avec synchronisation** : surcharger `compteDistantProvider` avec `CompteMemoire` ; terminer par `tester.pumpWidget(const SizedBox.shrink())` pour libérer le contrôleur (timers annulés).
- **PIN** : PBKDF2-HMAC-SHA256, 10 000 itérations, sel aléatoire (`PinHasher`). 4 à 6 chiffres.
- **Clés étrangères** : activées (`PRAGMA foreign_keys = ON` dans `beforeOpen`).
- **v3** (étape 5) : `achats.total` + `achats.devise` remplacés par `total_usd` + `total_cdf` (table recréée par `alterTable`, clés étrangères désactivées pendant la migration) ; `lignes_achat.total_ligne` (montant exact) + `lignes_achat.devise` ; `lots.motif_retrait` + `lots.retire_le`. `lignes_achat.prix_achat` reste le prix d'une unité de base **arrondi** (calcul du bénéfice) ; le montant exact est `total_ligne`.
- **Retrait de lot** : seule méthode qui fixe une quantité (`LotsDao.retirerLot`, toujours vers 0, motif obligatoire, audit `retrait_lot`).
- **v4** (étape 6) : `ventes.nom_patient`, `ventes.nom_prescripteur`, `ventes.motif_annulation` ; nouvelle table `reglages_appareil` (clé/valeur, **sans** colonnes de synchro : réglages locaux comme l'imprimante ; `db.lireReglage` / `db.ecrireReglage`).
- **Caisse — règles** : `CaisseService` est le seul point d'entrée de l'écran (contrôles `VenteRefuseeException(MotifCaisse)` traduits par `LibellesVentes`). Le vendeur peut vendre (y compris à crédit) mais **pas modifier un prix** ; caissier/gérant/propriétaire peuvent, avec audit. Quota gratuit : `quotaVentesGratuitParMois = 30` (`exceptions.dart`). Le bénéfice se calcule avec `lignes_vente.prix_achat_unitaire` (devise du lot, à convertir au taux de la vente si différente).
- **Impression** : les transports natifs sont derrière un import conditionnel (`if (dart.library.ffi)`) pour que le web compile. USB direct sur Android **non fait** (Bluetooth seulement). Paquets étape 6 : `win32` 6.4, `ffi` 2.2, `print_bluetooth_thermal` 1.2.5.
- **Tests widget** : deux `tap` sans `pump` entre eux utilisent l'état d'avant le 1er tap ; dans les boîtes de dialogue, lire les contrôleurs au moment du clic (pas une valeur calculée dans `build`).
- **v5** (étape 8) : `clotures_caisse.debut` + `clotures_caisse.details` (JSON) et déclencheurs d'immuabilité (créés aussi dans `onCreate` après `createAll`). Les jeux de test de migration v1–v3 contiennent une table `clotures_caisse` v4 (`_tableCloturesV4`).
- **Clôture** : période semi-ouverte [début, fin) avec dates à la seconde → une vente faite dans la même seconde que la clôture passe dans la suivante (jamais perdue). Dans les tests, dater les ventes explicitement.
- **v6** (étape 10) : table `mouvements_lots` + déclencheurs `lots_mouvement_creation` / `lots_mouvement_maj` (créés aussi dans `onCreate`). Les jeux de test v3–v5 contiennent une table `lots` (`_tableLotsV5`) et, pour v5, `reglages_appareil`.
- **v7** (étape 11) : `parametres.mois_alerte_peremption` + `parametres.seuil_stock_defaut`. Les jeux de test v1–v6 contiennent une table `parametres` v6 (`_tableParametresV6`).
- **Migrations** : `schemaVersion = 7`. Toute modification de table ⇒ incrémenter et écrire l'étape dans `AppDatabase.migration` (+ un test dans `migration_test.dart`). **v2** (étape 4) : `produits.designation_normalisee` (+ index, remplie pour les lignes existantes), `nom_unite` (défaut « unité »), `unites_par_plaquette` (NULL = pas de plaquettes), `prix_vente_plaquette`.
- **Conditionnement** : `unites_par_boite` = total d'unités dans la boîte ; `unites_par_plaquette` facultatif (doit diviser la boîte). `unites_par_boite = 1` = produit vendu à l'unité (flacon). Vente `plaquette` sur un produit sans plaquettes → `ArgumentError`.
- **Prix** : un prix à 0 = « non renseigné » (affiché « — »).
- **Monnaie** (`core/utils/monnaie.dart`) : `formaterMontant` → « 3,50 $ », « 2 800 FC » (CDF sans décimales si entier) ; `parserMontant` accepte « 3,50 », « 3.5 », « 1 200,50 », « 1.200,50 », « 2800 FC ». Une seule virgule = décimale (« 1,200 » = 1,20).
- **Recherche** : toujours via `normaliserRecherche` (minuscules, sans accents, œ → oe, espaces réduits) sur `designation_normalisee`. `ProduitsDao.ajouter/modifier` la tiennent à jour : ne jamais écrire `designation` autrement.
- **Paquets étape 4** : `excel` 4.0.6 (`Excel.decodeBytes`, `CellValue` scellé : Int/Double/Text/Bool/Date…), `file_picker` 13.4.1 (API statique `FilePicker.pickFiles(...)`, lire `await fichier.readAsBytes()`). La lecture du fichier se fait dans un isolat (`compute`).
- **Tests widget de formulaires longs** : la fiche est un `ListView` paresseux (clé `fiche-liste`) → faire défiler (`defilerJusqua`) avant de toucher un champ du bas ; attendre les `FutureProvider` avec `attendre` (vraies attentes via `runAsync`).
- **Erreurs métier** : `ActionRefuseeException(MotifRefus)` sans texte ; l'interface traduit via `LibellesAuth` (`features/auth/presentation/libelles.dart`), qui traduit aussi rôles et actions d'audit.
- **Formulaires Flutter 3.50** : `DropdownButtonFormField(initialValue: …)` (`value` est déprécié).
- **Tests widget** : surcharger la base avec `appDatabaseProvider.overrideWithValue(ouvrirBaseDeTest())` (`test/database/outils_test_db.dart`). Éviter les `Stream` Drift dans les écrans testés (timers en attente) : préférer `FutureProvider` + `ref.invalidate`.
- **Lint `recursive_getters`** ignoré dans `tables.dart` (motif officiel Drift pour `check()`).
- **Tests widget — SnackBar** : les messages s'empilent et le temps simulé n'avance pas avec `pump()` : ne pas attendre le texte d'un 2e message, vérifier l'effet (ex. fichier capturé) puis `pump(Duration(seconds: 10))`. Une `TableRow` n'est pas un widget : mettre la clé sur une cellule (`KeyedSubtree`).
- **Encodage** : écrire les fichiers en **UTF-8 sans BOM** ; ne pas réécrire de fichiers accentués avec `Set-Content` de PowerShell 5.1 (corrompt les accents).

## 7. Environnement de développement (machine du développeur)

- Flutter SDK : `C:\src\flutter` (ajouter `C:\src\flutter\bin` au PATH).
- JDK 17 : `C:\src\jdk17\jdk-17.0.21.1+2` ; Android SDK : `C:\src\android-sdk` (déjà référencés via `flutter config`).
- **Reste à faire côté développeur (droits administrateur / acceptation de licences)** :
  1. Accepter les licences Android : `flutter doctor --android-licenses`, puis installer `platform-tools`, une plateforme Android et `build-tools` (`sdkmanager`).
  2. Windows : installer **Visual Studio 2022 Build Tools** avec la charge de travail « Développement Desktop en C++ » (MSVC, CMake, SDK Windows 10/11).
  3. Activer le **Mode développeur** Windows (`start ms-settings:developers`) : requis pour les symlinks des plugins (`flutter build windows` échoue sans).
  4. Pour tester sur Android : un téléphone en mode débogage USB (la virtualisation est inactive, pas d'émulateur).
  5. Installer **Inno Setup 6** pour produire l'installateur Windows (`tool\construire.ps1` le trouve tout seul).

## 8. Commandes utiles

```
flutter pub get
dart run build_runner build      # après modif des tables/DAO Drift (l'option --delete-conflicting-outputs n'existe plus)
flutter gen-l10n                                           # après modif des .arb
flutter analyze
flutter test
flutter run -d windows
flutter run -d <id_telephone>
flutter test test/sync/schema_supabase_test.dart --update-goldens   # après modif du schéma local
.\tool\construire.ps1 [-Cible apk|windows]                  # APK + installateur Windows
dart run tool/licence_cles.dart paire | cles 10            # paire de clés licence / clés à vendre
```

## 9. Étapes suivantes (provisoire)

Produire les builds (après installation SDK Android / Visual Studio C++ / Mode développeur / Inno Setup) et tester sur un téléphone modeste → valider sur un vrai projet Supabase : migration SQL, fonction `activer-licence`, sauvegarde en ligne → traduire `app_sw.arb` / `app_ln.arb` (avec un locuteur natif) → écran de stock initial à la mise en service (lots sans achat : `LotsDao.ajouterLot`) → journal d'audit : afficher les montants avec `formaterMontant` → API Mobile Money (implémenter `PasserellePaiement`) ; (option) notification système des alertes, impression A4/PDF de la réquisition, notifications push pour le patron, synchronisation en arrière-plan application fermée (`workmanager`).
