import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/sales/data/transports_stub.dart'
    if (dart.library.ffi) 'package:pharmagest/features/sales/data/transports_natifs.dart'
    as natifs;
import 'package:pharmagest/features/sales/domain/escpos.dart';
import 'package:pharmagest/features/sales/domain/recu.dart';

/// Comment l'imprimante est reliée.
enum TypeImprimante {
  aucune('aucune'),

  /// Android (ou Windows) : imprimante appairée en Bluetooth.
  bluetooth('bluetooth'),

  /// Windows : imprimante installée (USB), données brutes ESC/POS.
  windows('windows');

  const TypeImprimante(this.code);
  final String code;
}

/// Une imprimante trouvée (appairée ou installée).
class ImprimanteTrouvee {
  const ImprimanteTrouvee({required this.nom, required this.adresse});
  final String nom;

  /// Adresse MAC (Bluetooth) ou nom Windows de l'imprimante.
  final String adresse;
}

/// Réglages d'impression de CET appareil (table `reglages_appareil`).
class ConfigImprimante {
  const ConfigImprimante({
    this.type = TypeImprimante.aucune,
    this.adresse,
    this.nom,
    this.largeur = LargeurTicket.mm58,
    this.accents = false,
    this.impressionAuto = true,
  });

  final TypeImprimante type;
  final String? adresse;
  final String? nom;
  final LargeurTicket largeur;

  /// Page de code PC850 (accents) ; sinon accents retirés (plus sûr).
  final bool accents;

  /// Imprimer le reçu dès la validation de la vente.
  final bool impressionAuto;

  bool get configuree => type != TypeImprimante.aucune && adresse != null;

  ConfigImprimante copie({
    TypeImprimante? type,
    String? adresse,
    String? nom,
    LargeurTicket? largeur,
    bool? accents,
    bool? impressionAuto,
  }) => ConfigImprimante(
    type: type ?? this.type,
    adresse: adresse ?? this.adresse,
    nom: nom ?? this.nom,
    largeur: largeur ?? this.largeur,
    accents: accents ?? this.accents,
    impressionAuto: impressionAuto ?? this.impressionAuto,
  );
}

/// Envoie des octets ESC/POS à une imprimante.
abstract interface class TransportImprimante {
  Future<List<ImprimanteTrouvee>> lister();

  /// Lève [ImpressionException] en cas d'échec.
  Future<void> envoyer(String adresse, List<int> octets);
}

class ImpressionException implements Exception {
  const ImpressionException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Fabrique les transports réels ; remplaçable dans les tests.
typedef FabriqueTransport = TransportImprimante? Function(TypeImprimante);

TransportImprimante? transportParDefaut(TypeImprimante type) => switch (type) {
  TypeImprimante.aucune => null,
  TypeImprimante.bluetooth => natifs.transportBluetooth(),
  TypeImprimante.windows => natifs.transportWindows(),
};

/// Types proposés sur cette plateforme.
List<TypeImprimante> typesDisponibles() => [
  TypeImprimante.aucune,
  if (natifs.bluetoothDisponible) TypeImprimante.bluetooth,
  if (natifs.windowsDisponible) TypeImprimante.windows,
];

class ImpressionService {
  ImpressionService(this._db, {FabriqueTransport? fabrique})
    : _fabrique = fabrique ?? transportParDefaut;

  final AppDatabase _db;
  final FabriqueTransport _fabrique;

  static const _prefixe = 'imprimante.';

  Future<ConfigImprimante> config() async {
    Future<String?> lire(String c) => _db.lireReglage('$_prefixe$c');
    final type = await lire('type');
    final largeur = await lire('largeur');
    return ConfigImprimante(
      type: TypeImprimante.values.firstWhere(
        (t) => t.code == type,
        orElse: () => TypeImprimante.aucune,
      ),
      adresse: await lire('adresse'),
      nom: await lire('nom'),
      largeur: largeur == '80' ? LargeurTicket.mm80 : LargeurTicket.mm58,
      accents: await lire('accents') == '1',
      impressionAuto: await lire('auto') != '0',
    );
  }

  Future<void> enregistrer(ConfigImprimante c) async {
    Future<void> ecrire(String cle, String? v) =>
        _db.ecrireReglage('$_prefixe$cle', v);
    await ecrire('type', c.type.code);
    await ecrire('adresse', c.adresse);
    await ecrire('nom', c.nom);
    await ecrire('largeur', c.largeur == LargeurTicket.mm80 ? '80' : '58');
    await ecrire('accents', c.accents ? '1' : '0');
    await ecrire('auto', c.impressionAuto ? '1' : '0');
  }

  Future<List<ImprimanteTrouvee>> rechercher(TypeImprimante type) async =>
      await _fabrique(type)?.lister() ?? const [];

  /// Imprime des lignes déjà mises en page. Lève [ImpressionException].
  Future<void> imprimer(
    List<LigneTicket> lignes, {
    ConfigImprimante? avec,
  }) async {
    final c = avec ?? await config();
    final transport = _fabrique(c.type);
    if (!c.configuree || transport == null) {
      throw const ImpressionException('Aucune imprimante configurée.');
    }
    await transport.envoyer(
      c.adresse!,
      genererEscPos(lignes, largeur: c.largeur, accents: c.accents),
    );
  }
}
