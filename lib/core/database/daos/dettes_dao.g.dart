// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dettes_dao.dart';

// ignore_for_file: type=lint
mixin _$DettesDaoMixin on DatabaseAccessor<AppDatabase> {
  $ClientsTable get clients => attachedDatabase.clients;
  $UtilisateursTable get utilisateurs => attachedDatabase.utilisateurs;
  $VentesTable get ventes => attachedDatabase.ventes;
  $DettesTable get dettes => attachedDatabase.dettes;
  $PaiementsDetteTable get paiementsDette => attachedDatabase.paiementsDette;
  DettesDaoManager get managers => DettesDaoManager(this);
}

class DettesDaoManager {
  final _$DettesDaoMixin _db;
  DettesDaoManager(this._db);
  $$ClientsTableTableManager get clients =>
      $$ClientsTableTableManager(_db.attachedDatabase, _db.clients);
  $$UtilisateursTableTableManager get utilisateurs =>
      $$UtilisateursTableTableManager(_db.attachedDatabase, _db.utilisateurs);
  $$VentesTableTableManager get ventes =>
      $$VentesTableTableManager(_db.attachedDatabase, _db.ventes);
  $$DettesTableTableManager get dettes =>
      $$DettesTableTableManager(_db.attachedDatabase, _db.dettes);
  $$PaiementsDetteTableTableManager get paiementsDette =>
      $$PaiementsDetteTableTableManager(
        _db.attachedDatabase,
        _db.paiementsDette,
      );
}
