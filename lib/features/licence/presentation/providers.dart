import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/licence/jeton_licence.dart';
import 'package:pharmagest/core/sync/supabase_config.dart';
import 'package:pharmagest/features/licence/data/licence_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show Supabase;

final verificateurLicenceProvider = Provider<VerificateurLicence>(
  (ref) => VerificateurLicence.depuisConfig(),
);

final serveurLicenceProvider = Provider<ServeurLicence?>(
  (ref) =>
      supabasePret ? ServeurLicenceSupabase(Supabase.instance.client) : null,
);

final licenceServiceProvider = Provider<LicenceService>(
  (ref) => LicenceService(
    ref.watch(appDatabaseProvider),
    verificateur: ref.watch(verificateurLicenceProvider),
    serveur: ref.watch(serveurLicenceProvider),
  ),
);

/// Licence et compteur de ventes du mois. Recalculé après chaque vente
/// (`rafraichirVentes`) et après une activation.
final etatLicenceProvider = FutureProvider.autoDispose<EtatLicence>(
  (ref) => ref.watch(licenceServiceProvider).etat(),
);
