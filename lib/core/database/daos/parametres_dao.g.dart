// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'parametres_dao.dart';

// ignore_for_file: type=lint
mixin _$ParametresDaoMixin on DatabaseAccessor<AppDatabase> {
  $ParametresTable get parametres => attachedDatabase.parametres;
  ParametresDaoManager get managers => ParametresDaoManager(this);
}

class ParametresDaoManager {
  final _$ParametresDaoMixin _db;
  ParametresDaoManager(this._db);
  $$ParametresTableTableManager get parametres =>
      $$ParametresTableTableManager(_db.attachedDatabase, _db.parametres);
}
