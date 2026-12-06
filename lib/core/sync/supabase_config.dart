import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Configuration Supabase, injectée à la compilation :
///
///   flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
///               --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_...
///
/// Sans ces valeurs, l'application fonctionne en 100 % local (aucune erreur).
/// Ne jamais mettre la clé « service_role » dans l'application.
class SupabaseConfig {
  const SupabaseConfig._();

  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}

/// Vrai une fois Supabase initialisé (sinon : 100 % local).
bool supabasePret = false;

/// Initialise Supabase si configuré. Ne doit JAMAIS bloquer ni faire planter
/// le démarrage : l'application doit s'ouvrir même sans internet (la
/// session du compte est relue depuis le stockage local).
Future<void> initSupabaseIfConfigured() async {
  if (!SupabaseConfig.isConfigured) return;
  try {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
    supabasePret = true;
  } catch (e, st) {
    debugPrint('Supabase indisponible, mode local uniquement : $e\n$st');
  }
}
