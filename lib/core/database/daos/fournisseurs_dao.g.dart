// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fournisseurs_dao.dart';

// ignore_for_file: type=lint
mixin _$FournisseursDaoMixin on DatabaseAccessor<AppDatabase> {
  $FournisseursTable get fournisseurs => attachedDatabase.fournisseurs;
  FournisseursDaoManager get managers => FournisseursDaoManager(this);
}

class FournisseursDaoManager {
  final _$FournisseursDaoMixin _db;
  FournisseursDaoManager(this._db);
  $$FournisseursTableTableManager get fournisseurs =>
      $$FournisseursTableTableManager(_db.attachedDatabase, _db.fournisseurs);
}
