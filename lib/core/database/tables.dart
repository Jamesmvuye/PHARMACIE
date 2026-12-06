// Schéma de la base locale PharmaGest (Drift / SQLite).
//
// CONVENTIONS (à respecter pour toute nouvelle table) :
// - Noms SQL en français snake_case (identiques côté Supabase).
// - Chaque table inclut [ColonnesSync] : id UUID texte, created_at,
//   updated_at, deleted (suppression logique), synced.
// - MONTANTS : entiers en CENTIMES (1 USD = 100 ; 1 CDF = 100) pour éviter
//   les erreurs d'arrondi des nombres à virgule. Seul le taux de change est
//   un REAL.
// - QUANTITÉS de stock : toujours en UNITÉS DE BASE (comprimé, flacon…).
// - Le STOCK n'est stocké nulle part : il se calcule à partir des lots
//   (voir StockDao).
//
// `recursive_getters` : motif officiel Drift pour les contraintes CHECK
// (ex. `integer().check(quantite.isBiggerThanValue(0))`). Ces getters sont
// lus par le générateur de code, jamais exécutés.
// ignore_for_file: recursive_getters

import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/enums.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

/// Nouvel identifiant UUID v7 (triable dans le temps, unique sans serveur).
String nouvelId() => _uuid.v7();

/// Colonnes communes indispensables à la synchronisation.
mixin ColonnesSync on Table {
  TextColumn get id => text().clientDefault(nouvelId)();
  DateTimeColumn get createdAt => dateTime().clientDefault(DateTime.now)();
  DateTimeColumn get updatedAt => dateTime().clientDefault(DateTime.now)();
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  BoolColumn get synced => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

// ───────────────────────────── Référentiels ─────────────────────────────

@DataClassName('Categorie')
class Categories extends Table with ColonnesSync {
  TextColumn get nom => text().withLength(min: 1, max: 100)();
}

@DataClassName('Produit')
@TableIndex(name: 'idx_produits_designation', columns: {#designation})
@TableIndex(name: 'idx_produits_code_barre', columns: {#codeBarre})
@TableIndex(
  name: 'idx_produits_designation_normalisee',
  columns: {#designationNormalisee},
)
class Produits extends Table with ColonnesSync {
  TextColumn get designation => text().withLength(min: 1, max: 200)();

  /// Désignation en minuscules sans accents, pour la recherche rapide
  /// (« paracetamol » trouve « Paracétamol »). Remplie par ProduitsDao.
  /// (v2)
  TextColumn get designationNormalisee =>
      text().withDefault(const Constant(''))();
  TextColumn get categorieId => text().nullable().references(Categories, #id)();
  TextColumn get reference => text().nullable()();
  TextColumn get codeBarre => text().nullable()();
  TextColumn get forme => text().nullable()();
  TextColumn get dosage => text().nullable()();
  BoolColumn get surOrdonnance =>
      boolean().withDefault(const Constant(false))();

  /// Unité de vente habituelle du produit.
  TextColumn get uniteVente => text()
      .withDefault(const Constant('boite'))
      .map(const CodeEnumConverter(UniteVente.values))();

  /// Nom de la plus petite unité : comprimé, gélule, flacon, ampoule… (v2)
  TextColumn get nomUnite => text().withDefault(const Constant('unité'))();

  /// Nombre total d'unités de base dans une boîte
  /// (ex. 10 comprimés × 3 plaquettes = 30).
  IntColumn get unitesParBoite => integer()
      .withDefault(const Constant(1))
      .check(unitesParBoite.isBiggerOrEqualValue(1))();

  /// Unités de base par plaquette (ex. 10), null si le produit n'a pas de
  /// plaquettes. `unites_par_boite` en est alors un multiple. (v2)
  IntColumn get unitesParPlaquette =>
      integer().nullable().check(unitesParPlaquette.isBiggerOrEqualValue(1))();

  /// Prix de vente d'une boîte, en centimes de [devise] (0 = non renseigné).
  IntColumn get prixVenteBoite => integer().withDefault(const Constant(0))();

  /// Prix de vente d'une plaquette, en centimes de [devise]
  /// (null si le produit ne se vend pas à la plaquette). (v2)
  IntColumn get prixVentePlaquette => integer().nullable()();

  /// Prix de vente d'une unité au détail, en centimes de [devise]
  /// (null si le produit ne se vend pas au détail).
  IntColumn get prixVenteUnite => integer().nullable()();

  /// Devise des prix de vente (ajout : nécessaire pour interpréter les prix).
  TextColumn get devise => text()
      .withDefault(const Constant('USD'))
      .map(const CodeEnumConverter(Devise.values))();

  /// Seuil d'alerte exprimé dans l'unité de vente du produit
  /// (boîtes, plaquettes ou unités selon [uniteVente]).
  IntColumn get seuilAlerteStock => integer().withDefault(const Constant(3))();
}

@DataClassName('Fournisseur')
class Fournisseurs extends Table with ColonnesSync {
  TextColumn get nom => text().withLength(min: 1, max: 150)();
  TextColumn get telephone => text().nullable()();
  TextColumn get adresse => text().nullable()();
}

@DataClassName('Client')
class Clients extends Table with ColonnesSync {
  TextColumn get nom => text().withLength(min: 1, max: 150)();
  TextColumn get telephone => text().nullable()();
  TextColumn get type => text()
      .withDefault(const Constant('particulier'))
      .map(const CodeEnumConverter(TypeClient.values))();
}

// ──────────────────────────────── Stock ────────────────────────────────

/// Un lot = une quantité d'un produit avec une date d'expiration.
/// C'est la SEULE source du stock.
@DataClassName('Lot')
@TableIndex(name: 'idx_lots_produit', columns: {#produitId, #dateExpiration})
class Lots extends Table with ColonnesSync {
  TextColumn get produitId => text().references(Produits, #id)();
  TextColumn get numeroLot => text().nullable()();
  DateTimeColumn get dateExpiration => dateTime()();
  IntColumn get quantiteInitialeUnites =>
      integer().check(quantiteInitialeUnites.isBiggerOrEqualValue(0))();
  IntColumn get quantiteRestanteUnites =>
      integer().check(quantiteRestanteUnites.isBiggerOrEqualValue(0))();

  /// Prix d'achat d'une unité de base, en centimes de [devise].
  IntColumn get prixAchatUnitaire => integer().withDefault(const Constant(0))();
  TextColumn get devise => text().map(const CodeEnumConverter(Devise.values))();

  /// Lot retiré de la vente (rappel, contrefaçon…) : motif obligatoire,
  /// quantité restante mise à 0. Null = lot normal. (v3)
  TextColumn get motifRetrait => text().nullable()();
  DateTimeColumn get retireLe => dateTime().nullable()();
}

/// Mouvements de stock d'un lot (v6) : +N à la création, −N à la vente,
/// +N à l'annulation, ±N à la correction d'inventaire, −reste au retrait.
/// Remplis AUTOMATIQUEMENT par des déclencheurs SQLite sur lots
/// (AppDatabase._creerDeclencheursMouvements) : aucun code métier ne les
/// écrit. Ils ne sont jamais modifiés : à la synchronisation ils
/// S'ADDITIONNENT sur le serveur (deux appareils qui vendent le même lot
/// hors ligne ne s'écrasent pas).
@DataClassName('MouvementLot')
@TableIndex(name: 'idx_mouvements_lots_lot', columns: {#lotId})
class MouvementsLots extends Table with ColonnesSync {
  TextColumn get lotId => text().references(Lots, #id)();
  IntColumn get delta => integer()();
  DateTimeColumn get date => dateTime().clientDefault(DateTime.now)();
}

// ──────────────────────────────── Achats ───────────────────────────────

@DataClassName('Achat')
class Achats extends Table with ColonnesSync {
  TextColumn get fournisseurId =>
      text().nullable().references(Fournisseurs, #id)();
  DateTimeColumn get date => dateTime().clientDefault(DateTime.now)();
  TextColumn get utilisateurId =>
      text().nullable().references(Utilisateurs, #id)();
  TextColumn get commentaire => text().nullable()();

  /// Totaux par devise, en centimes : une facture peut mélanger USD et CDF
  /// (v3 : remplacent `total` + `devise`).
  IntColumn get totalUsd => integer().withDefault(const Constant(0))();
  IntColumn get totalCdf => integer().withDefault(const Constant(0))();
}

@DataClassName('LigneAchat')
@TableIndex(name: 'idx_lignes_achat_achat', columns: {#achatId})
class LignesAchat extends Table with ColonnesSync {
  TextColumn get achatId => text().references(Achats, #id)();
  TextColumn get produitId => text().references(Produits, #id)();
  TextColumn get lotId => text().references(Lots, #id)();

  /// Quantité achetée, en unités de base.
  IntColumn get quantite => integer().check(quantite.isBiggerThanValue(0))();

  /// Prix d'achat d'une unité de base, en centimes (arrondi : sert au calcul
  /// du bénéfice).
  IntColumn get prixAchat => integer()();

  /// Montant exact de la ligne, en centimes de [devise] (v3).
  IntColumn get totalLigne => integer().withDefault(const Constant(0))();
  TextColumn get devise => text()
      .withDefault(const Constant('USD'))
      .map(const CodeEnumConverter(Devise.values))();
}

// ──────────────────────────────── Ventes ───────────────────────────────

@DataClassName('Vente')
@TableIndex(name: 'idx_ventes_date', columns: {#date})
class Ventes extends Table with ColonnesSync {
  TextColumn get numero => text().unique()();
  DateTimeColumn get date => dateTime().clientDefault(DateTime.now)();
  TextColumn get utilisateurId =>
      text().nullable().references(Utilisateurs, #id)();
  TextColumn get clientId => text().nullable().references(Clients, #id)();
  IntColumn get total => integer()();
  TextColumn get devise => text().map(const CodeEnumConverter(Devise.values))();

  /// Taux USD → CDF appliqué à cette vente (figé au moment de la vente).
  RealColumn get tauxDuJour => real()();
  TextColumn get modePaiement =>
      text().map(const CodeEnumConverter(ModePaiement.values))();
  TextColumn get referencePaiement => text().nullable()();
  TextColumn get statut => text()
      .withDefault(const Constant('validee'))
      .map(const CodeEnumConverter(StatutVente.values))();

  /// Vente de produits sur ordonnance : noms saisis à la caisse
  /// (facultatifs mais tracés). (v4)
  TextColumn get nomPatient => text().nullable()();
  TextColumn get nomPrescripteur => text().nullable()();

  /// Motif obligatoire d'une annulation. (v4)
  TextColumn get motifAnnulation => text().nullable()();
}

/// Une ligne par LOT consommé (une saisie peut donc donner plusieurs lignes).
@DataClassName('LigneVente')
@TableIndex(name: 'idx_lignes_vente_vente', columns: {#venteId})
class LignesVente extends Table with ColonnesSync {
  TextColumn get venteId => text().references(Ventes, #id)();
  TextColumn get produitId => text().references(Produits, #id)();
  TextColumn get lotId => text().references(Lots, #id)();

  /// Quantité sortie du lot, en unités de base.
  IntColumn get quantiteUnites =>
      integer().check(quantiteUnites.isBiggerThanValue(0))();
  TextColumn get mode =>
      text().map(const CodeEnumConverter(UniteVente.values))();

  /// Prix d'une boîte (mode boîte) ou d'une unité (mode détail),
  /// en centimes de la devise de la vente.
  IntColumn get prixUnitaire => integer()();

  /// Montant de la ligne en centimes (ajout : évite les arrondis quand une
  /// boîte est répartie sur plusieurs lots).
  IntColumn get totalLigne => integer()();

  /// Prix d'achat d'une unité de base, copié du lot (calcul du bénéfice).
  IntColumn get prixAchatUnitaire => integer()();
}

// ──────────────────────────────── Dettes ───────────────────────────────

@DataClassName('Dette')
class Dettes extends Table with ColonnesSync {
  TextColumn get clientId => text().references(Clients, #id)();
  TextColumn get venteId => text().nullable().references(Ventes, #id)();
  IntColumn get montant => integer()();
  IntColumn get montantPaye => integer().withDefault(const Constant(0))();
  TextColumn get devise => text().map(const CodeEnumConverter(Devise.values))();
  TextColumn get statut => text()
      .withDefault(const Constant('en_cours'))
      .map(const CodeEnumConverter(StatutDette.values))();
}

@DataClassName('PaiementDette')
class PaiementsDette extends Table with ColonnesSync {
  TextColumn get detteId => text().references(Dettes, #id)();
  IntColumn get montant => integer().check(montant.isBiggerThanValue(0))();
  DateTimeColumn get date => dateTime().clientDefault(DateTime.now)();
  TextColumn get modePaiement => text()
      .withDefault(const Constant('especes'))
      .map(const CodeEnumConverter(ModePaiement.values))();
  TextColumn get referencePaiement => text().nullable()();
  TextColumn get utilisateurId =>
      text().nullable().references(Utilisateurs, #id)();
}

// ─────────────────────────────── Finances ──────────────────────────────

@DataClassName('Charge')
class Charges extends Table with ColonnesSync {
  TextColumn get type =>
      text().map(const CodeEnumConverter(TypeCharge.values))();
  IntColumn get montant => integer().check(montant.isBiggerThanValue(0))();
  TextColumn get devise => text().map(const CodeEnumConverter(Devise.values))();
  DateTimeColumn get date => dateTime().clientDefault(DateTime.now)();
  TextColumn get description => text().nullable()();
}

@DataClassName('TauxDeChange')
@TableIndex(name: 'idx_taux_change_date', columns: {#date})
class TauxChange extends Table with ColonnesSync {
  DateTimeColumn get date => dateTime()();

  /// Combien de CDF pour 1 USD.
  RealColumn get usdVersCdf => real().check(usdVersCdf.isBiggerThanValue(0))();
}

@DataClassName('ClotureCaisse')
class CloturesCaisse extends Table with ColonnesSync {
  DateTimeColumn get date => dateTime().clientDefault(DateTime.now)();
  TextColumn get utilisateurId =>
      text().nullable().references(Utilisateurs, #id)();
  IntColumn get attenduUsd => integer()();
  IntColumn get attenduCdf => integer()();
  IntColumn get compteUsd => integer()();
  IntColumn get compteCdf => integer()();

  /// Écarts (compté − attendu) par devise : les billets USD et CDF sont
  /// comptés séparément, un écart unique les mélangerait.
  IntColumn get ecartUsd => integer()();
  IntColumn get ecartCdf => integer()();
  TextColumn get commentaire => text().nullable()();

  /// Début de la période couverte (fin de la clôture précédente). (v5)
  DateTimeColumn get debut => dateTime().nullable()();

  /// Détail figé au moment de la clôture (JSON : ventes espèces,
  /// remboursements, Mobile Money, crédit…) pour réimprimer le ticket à
  /// l'identique. (v5)
  TextColumn get details => text().nullable()();
}

/// Colonnes d'une clôture qui ne peuvent JAMAIS changer (déclencheurs
/// SQLite) : seuls `synced` et `updated_at` restent modifiables, pour la
/// synchronisation.
const colonnesClotureFigees = [
  'id',
  'created_at',
  'deleted',
  'date',
  'utilisateur_id',
  'attendu_usd',
  'attendu_cdf',
  'compte_usd',
  'compte_cdf',
  'ecart_usd',
  'ecart_cdf',
  'commentaire',
  'debut',
  'details',
];

// ───────────────────────── Utilisateurs, audit, paramètres ─────────────

@DataClassName('Utilisateur')
class Utilisateurs extends Table with ColonnesSync {
  TextColumn get nom => text().withLength(min: 1, max: 100)();

  /// Format : pbkdf2_sha256$itérations$sel$hash (voir PinHasher).
  TextColumn get codePinHache => text()();
  TextColumn get role =>
      text().map(const CodeEnumConverter(RoleUtilisateur.values))();
  BoolColumn get actif => boolean().withDefault(const Constant(true))();
}

@DataClassName('EntreeAudit')
@TableIndex(name: 'idx_journal_audit_date', columns: {#date})
class JournalAudit extends Table with ColonnesSync {
  TextColumn get utilisateurId =>
      text().nullable().references(Utilisateurs, #id)();
  TextColumn get action => text()();

  /// Table concernée (« table » est un mot réservé SQL → nom_table).
  TextColumn get nomTable => text()();
  TextColumn get enregistrementId => text().nullable()();

  /// Valeurs au format JSON.
  TextColumn get ancienneValeur => text().nullable()();
  TextColumn get nouvelleValeur => text().nullable()();
  DateTimeColumn get date => dateTime().clientDefault(DateTime.now)();
}

/// Réglages PROPRES À CET APPAREIL (imprimante…), clé → valeur.
/// Pas de ColonnesSync : cette table n'est JAMAIS synchronisée. (v4)
@DataClassName('ReglageAppareil')
class ReglagesAppareil extends Table {
  TextColumn get cle => text()();
  TextColumn get valeur => text()();

  @override
  Set<Column<Object>> get primaryKey => {cle};
}

/// Une seule ligne (une pharmacie par compte).
@DataClassName('ParametresPharmacie')
class Parametres extends Table with ColonnesSync {
  TextColumn get nomPharmacie => text()();
  TextColumn get adresse => text().nullable()();
  TextColumn get telephone => text().nullable()();

  /// Jeton de licence SIGNÉ par le serveur (pas seulement la clé saisie) :
  /// vérifié hors ligne par `VerificateurLicence`.
  TextColumn get licenceCle => text().nullable()();
  BoolColumn get licenceActive =>
      boolean().withDefault(const Constant(false))();

  /// Seuils d'alerte de la pharmacie (Paramètres) : un lot est signalé
  /// s'il expire dans ce nombre de mois ou moins…
  IntColumn get moisAlertePeremption =>
      integer().withDefault(const Constant(3))();

  /// … et seuil de stock proposé pour un nouveau produit (unité de vente).
  IntColumn get seuilStockDefaut => integer().withDefault(const Constant(3))();
}
