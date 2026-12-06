// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'clotures_caisse_dao.dart';

// ignore_for_file: type=lint
mixin _$CloturesCaisseDaoMixin on DatabaseAccessor<AppDatabase> {
  $UtilisateursTable get utilisateurs => attachedDatabase.utilisateurs;
  $CloturesCaisseTable get cloturesCaisse => attachedDatabase.cloturesCaisse;
  CloturesCaisseDaoManager get managers => CloturesCaisseDaoManager(this);
}

class CloturesCaisseDaoManager {
  final _$CloturesCaisseDaoMixin _db;
  CloturesCaisseDaoManager(this._db);
  $$UtilisateursTableTableManager get utilisateurs =>
      $$UtilisateursTableTableManager(_db.attachedDatabase, _db.utilisateurs);
  $$CloturesCaisseTableTableManager get cloturesCaisse =>
      $$CloturesCaisseTableTableManager(
        _db.attachedDatabase,
        _db.cloturesCaisse,
      );
}
