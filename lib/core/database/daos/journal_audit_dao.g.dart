// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_audit_dao.dart';

// ignore_for_file: type=lint
mixin _$JournalAuditDaoMixin on DatabaseAccessor<AppDatabase> {
  $UtilisateursTable get utilisateurs => attachedDatabase.utilisateurs;
  $JournalAuditTable get journalAudit => attachedDatabase.journalAudit;
  JournalAuditDaoManager get managers => JournalAuditDaoManager(this);
}

class JournalAuditDaoManager {
  final _$JournalAuditDaoMixin _db;
  JournalAuditDaoManager(this._db);
  $$UtilisateursTableTableManager get utilisateurs =>
      $$UtilisateursTableTableManager(_db.attachedDatabase, _db.utilisateurs);
  $$JournalAuditTableTableManager get journalAudit =>
      $$JournalAuditTableTableManager(_db.attachedDatabase, _db.journalAudit);
}
