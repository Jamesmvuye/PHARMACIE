// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'utilisateurs_dao.dart';

// ignore_for_file: type=lint
mixin _$UtilisateursDaoMixin on DatabaseAccessor<AppDatabase> {
  $UtilisateursTable get utilisateurs => attachedDatabase.utilisateurs;
  UtilisateursDaoManager get managers => UtilisateursDaoManager(this);
}

class UtilisateursDaoManager {
  final _$UtilisateursDaoMixin _db;
  UtilisateursDaoManager(this._db);
  $$UtilisateursTableTableManager get utilisateurs =>
      $$UtilisateursTableTableManager(_db.attachedDatabase, _db.utilisateurs);
}
