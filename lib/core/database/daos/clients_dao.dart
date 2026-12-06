import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';

part 'clients_dao.g.dart';

@DriftAccessor(tables: [Clients])
class ClientsDao extends DatabaseAccessor<AppDatabase> with _$ClientsDaoMixin {
  ClientsDao(super.attachedDatabase);

  Future<Client> ajouter({
    required String nom,
    String? telephone,
    TypeClient type = TypeClient.particulier,
  }) => into(clients).insertReturning(
    ClientsCompanion.insert(
      nom: nom,
      telephone: Value(telephone),
      type: Value(type),
    ),
  );

  Future<void> modifier(String id, ClientsCompanion changements) =>
      attachedDatabase.modifier(clients, id, changements);

  Future<void> supprimer(String id) =>
      attachedDatabase.supprimerLogiquement(clients, id);

  Future<List<Client>> lister() =>
      (select(clients)
            ..where((c) => c.deleted.equals(false))
            ..orderBy([(c) => OrderingTerm.asc(c.nom)]))
          .get();
}
