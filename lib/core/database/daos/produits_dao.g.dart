// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'produits_dao.dart';

// ignore_for_file: type=lint
mixin _$ProduitsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $ProduitsTable get produits => attachedDatabase.produits;
  ProduitsDaoManager get managers => ProduitsDaoManager(this);
}

class ProduitsDaoManager {
  final _$ProduitsDaoMixin _db;
  ProduitsDaoManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$ProduitsTableTableManager get produits =>
      $$ProduitsTableTableManager(_db.attachedDatabase, _db.produits);
}
