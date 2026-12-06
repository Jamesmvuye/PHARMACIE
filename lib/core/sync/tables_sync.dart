import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';

/// Colonnes ajoutées sur le serveur (absentes de la base locale).
const colonnesServeur = {'pharmacie_id', 'recu_le', 'appareil_id'};

/// Tables synchronisées, dans l'ordre des dépendances (un parent avant ses
/// enfants : les clés étrangères locales sont actives). `reglages_appareil`
/// n'en fait jamais partie (réglages propres à l'appareil).
List<TableInfo<Table, dynamic>> tablesSynchronisees(AppDatabase db) => [
  db.utilisateurs,
  db.parametres,
  db.categories,
  db.fournisseurs,
  db.clients,
  db.produits,
  db.lots,
  db.mouvementsLots,
  db.achats,
  db.lignesAchat,
  db.ventes,
  db.lignesVente,
  db.dettes,
  db.paiementsDette,
  db.charges,
  db.tauxChange,
  db.cloturesCaisse,
  db.journalAudit,
];

/// Tables où une ligne ne change jamais après sa création : envoi en
/// « insertion seule » (un renvoi après coupure est ignoré, jamais
/// additionné deux fois).
const tablesInsertionSeule = {'mouvements_lots', 'clotures_caisse'};

DateTime _depuisSecondes(int s) =>
    DateTime.fromMillisecondsSinceEpoch(s * 1000, isUtc: true);

/// Ligne SQLite brute → JSON pour le serveur (dates ISO 8601 UTC,
/// booléens). La colonne locale `synced` n'est pas envoyée.
Map<String, Object?> versServeur(
  TableInfo<Table, dynamic> table,
  Map<String, Object?> brute,
) => {
  for (final col in table.$columns)
    if (col.name != 'synced')
      col.name: switch ((col.type, brute[col.name])) {
        (_, null) => null,
        (DriftSqlType.dateTime, final int s) => _depuisSecondes(
          s,
        ).toIso8601String(),
        (DriftSqlType.bool, final int b) => b != 0,
        (_, final v) => v,
      },
};

/// JSON du serveur → valeurs SQLite brutes (secondes, 0/1), sans les
/// colonnes propres au serveur.
Map<String, Object?> versLocal(
  TableInfo<Table, dynamic> table,
  Map<String, Object?> json,
) => {
  for (final col in table.$columns)
    if (col.name != 'synced')
      col.name: switch ((col.type, json[col.name])) {
        (_, null) => null,
        (DriftSqlType.dateTime, final String iso) =>
          DateTime.parse(iso).millisecondsSinceEpoch ~/ 1000,
        (DriftSqlType.bool, final bool b) => b ? 1 : 0,
        (DriftSqlType.double, final num n) => n.toDouble(),
        (DriftSqlType.int, final num n) => n.toInt(),
        (_, final v) => v,
      },
};

/// Secondes Unix → ISO (horodatage `updated_at` comparé côté serveur).
String isoDepuisSecondes(int s) => _depuisSecondes(s).toIso8601String();
