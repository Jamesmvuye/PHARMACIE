import 'package:drift/drift.dart';

/// Énumération stockée en base sous forme d'un code texte stable
/// (ex. `orange_money`), indépendant du nom Dart de la valeur.
/// Les codes sont ceux qui seront aussi utilisés côté Supabase : ne jamais
/// les renommer sans migration.
abstract interface class CodeEnum {
  String get code;
}

/// Convertisseur Drift : enum ⇄ code texte.
class CodeEnumConverter<T extends CodeEnum> extends TypeConverter<T, String> {
  const CodeEnumConverter(this.valeurs);

  final List<T> valeurs;

  @override
  T fromSql(String fromDb) => valeurs.firstWhere(
    (v) => v.code == fromDb,
    orElse: () => throw ArgumentError('Code inconnu « $fromDb » pour $T'),
  );

  @override
  String toSql(T value) => value.code;
}

enum Devise implements CodeEnum {
  usd('USD'),
  cdf('CDF');

  const Devise(this.code);
  @override
  final String code;
}

/// Unité dans laquelle un produit est vendu (ou une ligne de vente saisie).
enum UniteVente implements CodeEnum {
  boite('boite'),
  plaquette('plaquette'),
  detail('detail');

  const UniteVente(this.code);
  @override
  final String code;
}

enum TypeClient implements CodeEnum {
  particulier('particulier'),
  entreprise('entreprise'),
  mutuelle('mutuelle');

  const TypeClient(this.code);
  @override
  final String code;
}

enum ModePaiement implements CodeEnum {
  especes('especes'),
  mpesa('mpesa'),
  orangeMoney('orange_money'),
  airtelMoney('airtel_money'),
  credit('credit');

  const ModePaiement(this.code);
  @override
  final String code;
}

enum StatutVente implements CodeEnum {
  validee('validee'),
  annulee('annulee');

  const StatutVente(this.code);
  @override
  final String code;
}

enum StatutDette implements CodeEnum {
  enCours('en_cours'),
  payee('payee'),
  annulee('annulee');

  const StatutDette(this.code);
  @override
  final String code;
}

enum TypeCharge implements CodeEnum {
  loyer('loyer'),
  transport('transport'),
  salaires('salaires'),
  autre('autre');

  const TypeCharge(this.code);
  @override
  final String code;
}

enum RoleUtilisateur implements CodeEnum {
  proprietaire('proprietaire'),
  gerant('gerant'),
  caissier('caissier'),
  vendeur('vendeur');

  const RoleUtilisateur(this.code);
  @override
  final String code;
}
