// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'achats_dao.dart';

// ignore_for_file: type=lint
mixin _$AchatsDaoMixin on DatabaseAccessor<AppDatabase> {
  $FournisseursTable get fournisseurs => attachedDatabase.fournisseurs;
  $UtilisateursTable get utilisateurs => attachedDatabase.utilisateurs;
  $AchatsTable get achats => attachedDatabase.achats;
  $CategoriesTable get categories => attachedDatabase.categories;
  $ProduitsTable get produits => attachedDatabase.produits;
  $LotsTable get lots => attachedDatabase.lots;
  $LignesAchatTable get lignesAchat => attachedDatabase.lignesAchat;
  AchatsDaoManager get managers => AchatsDaoManager(this);
}

class AchatsDaoManager {
  final _$AchatsDaoMixin _db;
  AchatsDaoManager(this._db);
  $$FournisseursTableTableManager get fournisseurs =>
      $$FournisseursTableTableManager(_db.attachedDatabase, _db.fournisseurs);
  $$UtilisateursTableTableManager get utilisateurs =>
      $$UtilisateursTableTableManager(_db.attachedDatabase, _db.utilisateurs);
  $$AchatsTableTableManager get achats =>
      $$AchatsTableTableManager(_db.attachedDatabase, _db.achats);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$ProduitsTableTableManager get produits =>
      $$ProduitsTableTableManager(_db.attachedDatabase, _db.produits);
  $$LotsTableTableManager get lots =>
      $$LotsTableTableManager(_db.attachedDatabase, _db.lots);
  $$LignesAchatTableTableManager get lignesAchat =>
      $$LignesAchatTableTableManager(_db.attachedDatabase, _db.lignesAchat);
}
