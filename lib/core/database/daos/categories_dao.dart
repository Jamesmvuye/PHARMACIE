import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';

part 'categories_dao.g.dart';

@DriftAccessor(tables: [Categories])
class CategoriesDao extends DatabaseAccessor<AppDatabase>
    with _$CategoriesDaoMixin {
  CategoriesDao(super.attachedDatabase);

  Future<Categorie> ajouter(String nom) =>
      into(categories).insertReturning(CategoriesCompanion.insert(nom: nom));

  Future<void> renommer(String id, String nom) => attachedDatabase.modifier(
    categories,
    id,
    CategoriesCompanion(nom: Value(nom)),
  );

  Future<void> supprimer(String id) =>
      attachedDatabase.supprimerLogiquement(categories, id);

  Future<List<Categorie>> lister() =>
      (select(categories)
            ..where((c) => c.deleted.equals(false))
            ..orderBy([(c) => OrderingTerm.asc(c.nom)]))
          .get();
}
