import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/ventes_dao.dart';

/// Base SQLite en mémoire, neuve pour chaque test.
AppDatabase ouvrirBaseDeTest() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  return AppDatabase(NativeDatabase.memory());
}

DateTime dansNJours(int n) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day + n);
}

/// Produit vendu en boîtes de 30 unités (10 comprimés × 3 plaquettes).
Future<Produit> creerParacetamol(AppDatabase db) => db.produitsDao.ajouter(
  ProduitsCompanion.insert(
    designation: 'Paracétamol 500 mg',
    unitesParBoite: const Value(30),
    prixVenteBoite: const Value(300),
    prixVenteUnite: const Value(15),
  ),
);

Future<Lot> creerLot(
  AppDatabase db,
  String produitId, {
  required int unites,
  required DateTime expiration,
  int prixAchat = 5,
}) => db.lotsDao.ajouterLot(
  produitId: produitId,
  dateExpiration: expiration,
  quantiteUnites: unites,
  prixAchatUnitaire: prixAchat,
  devise: Devise.usd,
);

Future<Vente> vendre(
  AppDatabase db,
  String produitId, {
  required int quantite,
  UniteVente mode = UniteVente.detail,
  int prix = 15,
  ModePaiement paiement = ModePaiement.especes,
  String? clientId,
}) => db.ventesDao.enregistrerVente(
  lignes: [
    LigneVenteSaisie(
      produitId: produitId,
      quantite: quantite,
      mode: mode,
      prixUnitaire: prix,
    ),
  ],
  devise: Devise.usd,
  tauxDuJour: 2800,
  modePaiement: paiement,
  clientId: clientId,
);
