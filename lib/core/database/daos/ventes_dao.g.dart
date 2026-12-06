// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ventes_dao.dart';

// ignore_for_file: type=lint
mixin _$VentesDaoMixin on DatabaseAccessor<AppDatabase> {
  $UtilisateursTable get utilisateurs => attachedDatabase.utilisateurs;
  $ClientsTable get clients => attachedDatabase.clients;
  $VentesTable get ventes => attachedDatabase.ventes;
  $CategoriesTable get categories => attachedDatabase.categories;
  $ProduitsTable get produits => attachedDatabase.produits;
  $LotsTable get lots => attachedDatabase.lots;
  $LignesVenteTable get lignesVente => attachedDatabase.lignesVente;
  $DettesTable get dettes => attachedDatabase.dettes;
  VentesDaoManager get managers => VentesDaoManager(this);
}

class VentesDaoManager {
  final _$VentesDaoMixin _db;
  VentesDaoManager(this._db);
  $$UtilisateursTableTableManager get utilisateurs =>
      $$UtilisateursTableTableManager(_db.attachedDatabase, _db.utilisateurs);
  $$ClientsTableTableManager get clients =>
      $$ClientsTableTableManager(_db.attachedDatabase, _db.clients);
  $$VentesTableTableManager get ventes =>
      $$VentesTableTableManager(_db.attachedDatabase, _db.ventes);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$ProduitsTableTableManager get produits =>
      $$ProduitsTableTableManager(_db.attachedDatabase, _db.produits);
  $$LotsTableTableManager get lots =>
      $$LotsTableTableManager(_db.attachedDatabase, _db.lots);
  $$LignesVenteTableTableManager get lignesVente =>
      $$LignesVenteTableTableManager(_db.attachedDatabase, _db.lignesVente);
  $$DettesTableTableManager get dettes =>
      $$DettesTableTableManager(_db.attachedDatabase, _db.dettes);
}
