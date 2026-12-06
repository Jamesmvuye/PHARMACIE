// Transports d'impression natifs (Android, Windows).
import 'dart:ffi';
import 'dart:io';

import 'package:ffi/ffi.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:pharmagest/features/sales/data/impression.dart';
import 'package:win32/win32.dart';

bool get bluetoothDisponible => Platform.isAndroid;
bool get windowsDisponible => Platform.isWindows;

TransportImprimante? transportBluetooth() =>
    bluetoothDisponible ? const _Bluetooth() : null;
TransportImprimante? transportWindows() =>
    windowsDisponible ? const _ImprimanteWindows() : null;

/// Imprimante thermique appairée en Bluetooth (Android).
class _Bluetooth implements TransportImprimante {
  const _Bluetooth();

  @override
  Future<List<ImprimanteTrouvee>> lister() async {
    if (!await PrintBluetoothThermal.bluetoothEnabled) {
      throw const ImpressionException('Le Bluetooth est désactivé.');
    }
    return [
      for (final b in await PrintBluetoothThermal.pairedBluetooths)
        ImprimanteTrouvee(nom: b.name, adresse: b.macAdress),
    ];
  }

  @override
  Future<void> envoyer(String adresse, List<int> octets) async {
    if (!await PrintBluetoothThermal.connectionStatus) {
      final ok = await PrintBluetoothThermal.connect(
        macPrinterAddress: adresse,
      );
      if (!ok) {
        throw const ImpressionException(
          'Connexion à l\'imprimante Bluetooth impossible (allumée ? appairée ?).',
        );
      }
    }
    if (!await PrintBluetoothThermal.writeBytes(octets)) {
      throw const ImpressionException('L\'imprimante n\'a pas reçu le ticket.');
    }
  }
}

/// Imprimante installée dans Windows (USB) : envoi des octets ESC/POS
/// « bruts » (type RAW) par le spouleur, sans pilote graphique.
class _ImprimanteWindows implements TransportImprimante {
  const _ImprimanteWindows();

  @override
  Future<List<ImprimanteTrouvee>> lister() async => using((arena) {
    const flags = PRINTER_ENUM_LOCAL | PRINTER_ENUM_CONNECTIONS;
    final besoin = arena<Uint32>();
    final nombre = arena<Uint32>();
    EnumPrinters(flags, null, 4, null, 0, besoin, nombre);
    if (besoin.value == 0) return <ImprimanteTrouvee>[];
    final tampon = arena<Uint8>(besoin.value);
    final r = EnumPrinters(
      flags,
      null,
      4,
      tampon,
      besoin.value,
      besoin,
      nombre,
    );
    if (!r.value) {
      throw ImpressionException(
        'Liste des imprimantes impossible (${r.error}).',
      );
    }
    final infos = tampon.cast<PRINTER_INFO_4>();
    return [
      for (var i = 0; i < nombre.value; i++)
        () {
          final nom = (infos + i).ref.pPrinterName.toDartString();
          return ImprimanteTrouvee(nom: nom, adresse: nom);
        }(),
    ];
  });

  @override
  Future<void> envoyer(String adresse, List<int> octets) async {
    using((arena) {
      final pHandle = arena<Pointer>();
      if (!OpenPrinter(arena.pcwstr(adresse), pHandle, null).value) {
        throw ImpressionException('Imprimante « $adresse » introuvable.');
      }
      final handle = PRINTER_HANDLE(pHandle.value);
      try {
        final doc = arena<DOC_INFO_1>();
        doc.ref
          ..pDocName = arena.pwstr('Reçu PharmaGest')
          ..pOutputFile = PWSTR(nullptr)
          ..pDatatype = arena.pwstr('RAW');
        if (StartDocPrinter(handle, 1, doc) == 0) {
          throw const ImpressionException('Impression refusée par Windows.');
        }
        try {
          StartPagePrinter(handle);
          final tampon = arena<Uint8>(octets.length);
          tampon.asTypedList(octets.length).setAll(0, octets);
          final ecrits = arena<Uint32>();
          final ok = WritePrinter(handle, tampon, octets.length, ecrits);
          EndPagePrinter(handle);
          if (!ok || ecrits.value != octets.length) {
            throw const ImpressionException('Envoi incomplet à l\'imprimante.');
          }
        } finally {
          EndDocPrinter(handle);
        }
      } finally {
        ClosePrinter(handle);
      }
    });
  }
}
