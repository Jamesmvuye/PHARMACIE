import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';

part 'parametres_dao.g.dart';

/// Paramètres de LA pharmacie (une seule ligne : une pharmacie par compte).
@DriftAccessor(tables: [Parametres])
class ParametresDao extends DatabaseAccessor<AppDatabase>
    with _$ParametresDaoMixin {
  ParametresDao(super.attachedDatabase);

  Future<ParametresPharmacie?> obtenir() =>
      (select(parametres)
            ..where((p) => p.deleted.equals(false))
            ..orderBy([(p) => OrderingTerm.asc(p.createdAt)])
            ..limit(1))
          .getSingleOrNull();

  /// Crée ou met à jour les informations de la pharmacie.
  Future<void> enregistrer({
    required String nomPharmacie,
    String? adresse,
    String? telephone,
  }) {
    return transaction(() async {
      final existant = await obtenir();
      if (existant == null) {
        await into(parametres).insert(
          ParametresCompanion.insert(
            nomPharmacie: nomPharmacie,
            adresse: Value(adresse),
            telephone: Value(telephone),
          ),
        );
      } else {
        await attachedDatabase.modifier(
          parametres,
          existant.id,
          ParametresCompanion(
            nomPharmacie: Value(nomPharmacie),
            adresse: Value(adresse),
            telephone: Value(telephone),
          ),
        );
      }
    });
  }

  /// Seuils d'alerte de la pharmacie (synchronisés comme le reste).
  Future<void> definirSeuils({
    required int moisAlertePeremption,
    required int seuilStockDefaut,
  }) {
    if (moisAlertePeremption < 1 ||
        moisAlertePeremption > 24 ||
        seuilStockDefaut < 0) {
      throw ArgumentError('Seuil invalide.');
    }
    return transaction(() async {
      final existant = await obtenir();
      if (existant == null) {
        throw StateError(
          'Enregistrez d\'abord les informations de la pharmacie.',
        );
      }
      await attachedDatabase.modifier(
        parametres,
        existant.id,
        ParametresCompanion(
          moisAlertePeremption: Value(moisAlertePeremption),
          seuilStockDefaut: Value(seuilStockDefaut),
        ),
      );
    });
  }

  /// Enregistre la licence : [cle] = jeton signé par le serveur
  /// (`LicenceService.activer` le vérifie avant).
  Future<void> definirLicence({required String cle, required bool active}) {
    return transaction(() async {
      final existant = await obtenir();
      if (existant == null) {
        throw StateError(
          'Enregistrez d\'abord les informations de la pharmacie.',
        );
      }
      await attachedDatabase.modifier(
        parametres,
        existant.id,
        ParametresCompanion(
          licenceCle: Value(cle),
          licenceActive: Value(active),
        ),
      );
    });
  }
}
