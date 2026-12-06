import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/settings/data/parametres_service.dart';
import 'package:pharmagest/features/settings/data/sauvegarde_service.dart';

final parametresServiceProvider = Provider<ParametresService>(
  (ref) => ParametresService(ref.watch(appDatabaseProvider)),
);

final sauvegardeServiceProvider = Provider<SauvegardeService>(
  (ref) => SauvegardeService(ref.watch(appDatabaseProvider)),
);

final parametresPharmacieProvider =
    FutureProvider.autoDispose<ParametresPharmacie?>(
      (ref) => ref.watch(parametresServiceProvider).lire(),
    );

/// Fichier de la base, pour déposer une restauration. Remplaçable dans les
/// tests (dossier temporaire).
final cheminBaseProvider = Provider<Future<String> Function()>(
  (ref) => cheminBaseDonnees,
);

/// Fichier de sauvegarde choisi par l'utilisateur : (nom, octets), ou null
/// s'il annule. Remplacé dans les tests.
typedef ChoisirSauvegarde = Future<(String, Uint8List)?> Function();

final choisirSauvegardeProvider = Provider<ChoisirSauvegarde>(
  (ref) => () async {
    final fichiers = await FilePicker.pickFiles();
    if (fichiers.isEmpty) return null;
    final f = fichiers.first;
    return (f.name, await f.readAsBytes());
  },
);

/// Réglage de l'appareil (non synchronisé) : chaque poste choisit sa langue.
const cleLangue = 'langue';

/// Langues proposées. Swahili et lingala : fichiers prêts, textes encore en
/// français (à traduire dans lib/l10n/app_sw.arb et app_ln.arb).
const languesDisponibles = ['fr', 'sw', 'ln'];

class LangueController extends Notifier<Locale> {
  @override
  Locale build() {
    _charger();
    return const Locale('fr');
  }

  Future<void> _charger() async {
    final code = await ref.read(appDatabaseProvider).lireReglage(cleLangue);
    if (!ref.mounted) return;
    if (code != null && languesDisponibles.contains(code)) {
      state = Locale(code);
    }
  }

  Future<void> choisir(String code) async {
    if (!languesDisponibles.contains(code)) return;
    await ref.read(appDatabaseProvider).ecrireReglage(cleLangue, code);
    state = Locale(code);
  }
}

final langueProvider = NotifierProvider<LangueController, Locale>(
  LangueController.new,
);
