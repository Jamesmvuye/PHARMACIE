import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';

part 'fournisseurs_dao.g.dart';

@DriftAccessor(tables: [Fournisseurs])
class FournisseursDao extends DatabaseAccessor<AppDatabase>
    with _$FournisseursDaoMixin {
  FournisseursDao(super.attachedDatabase);

  Future<Fournisseur> ajouter({
    required String nom,
    String? telephone,
    String? adresse,
  }) => into(fournisseurs).insertReturning(
    FournisseursCompanion.insert(
      nom: nom,
      telephone: Value(telephone),
      adresse: Value(adresse),
    ),
  );

  Future<void> modifier(String id, FournisseursCompanion changements) =>
      attachedDatabase.modifier(fournisseurs, id, changements);

  Future<void> supprimer(String id) =>
      attachedDatabase.supprimerLogiquement(fournisseurs, id);

  Future<List<Fournisseur>> lister() =>
      (select(fournisseurs)
            ..where((f) => f.deleted.equals(false))
            ..orderBy([(f) => OrderingTerm.asc(f.nom)]))
          .get();
}
