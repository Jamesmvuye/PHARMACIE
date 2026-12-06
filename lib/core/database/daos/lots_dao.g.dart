// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'lots_dao.dart';

// ignore_for_file: type=lint
mixin _$LotsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $ProduitsTable get produits => attachedDatabase.produits;
  $LotsTable get lots => attachedDatabase.lots;
  LotsDaoManager get managers => LotsDaoManager(this);
}

class LotsDaoManager {
  final _$LotsDaoMixin _db;
  LotsDaoManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$ProduitsTableTableManager get produits =>
      $$ProduitsTableTableManager(_db.attachedDatabase, _db.produits);
  $$LotsTableTableManager get lots =>
      $$LotsTableTableManager(_db.attachedDatabase, _db.lots);
}
