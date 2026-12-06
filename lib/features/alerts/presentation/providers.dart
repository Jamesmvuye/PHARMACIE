import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/alerts/data/alertes_service.dart';
import 'package:pharmagest/features/alerts/domain/requisition.dart';
import 'package:url_launcher/url_launcher.dart';

final alertesServiceProvider = Provider<AlertesService>(
  (ref) => AlertesService(ref.watch(appDatabaseProvider)),
);

/// Alertes calculées en local. Recalculées à l'ouverture de l'application,
/// à son retour au premier plan (`MainShell`) et après chaque achat, vente,
/// annulation, retrait de lot ou modification de produit (via
/// `rafraichirCatalogue`).
final alertesProvider = FutureProvider<Alertes>(
  (ref) => ref.watch(alertesServiceProvider).calculer(),
);

final requisitionProvider = FutureProvider.autoDispose<List<LigneRequisition>>(
  (ref) => ref.watch(alertesServiceProvider).requisition(),
);

/// Ouvre un lien externe (WhatsApp). Remplaçable dans les tests.
final ouvrirLienProvider = Provider<Future<bool> Function(Uri)>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);

/// Lien de partage WhatsApp (l'utilisateur choisit le destinataire).
Uri lienWhatsApp(String texte) =>
    Uri.parse('https://wa.me/?text=${Uri.encodeComponent(texte)}');
