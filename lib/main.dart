import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pharmagest/app.dart';
import 'package:pharmagest/core/sync/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('fr');
  // Ne bloque jamais le démarrage : l'app doit s'ouvrir sans internet.
  await initSupabaseIfConfigured();
  runApp(const ProviderScope(child: PharmaGestApp()));
}
