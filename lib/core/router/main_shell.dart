import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/router/app_destinations.dart';
import 'package:pharmagest/core/sync/indicateur_sync.dart';
import 'package:pharmagest/core/sync/sync_controller.dart';
import 'package:pharmagest/features/alerts/presentation/providers.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Largeur à partir de laquelle le menu devient un panneau fixe (PC, tablette).
const double _wideBreakpoint = 840;

/// Coque de l'application : menu principal (filtré selon le rôle) + contenu.
///
/// - Grand écran (Windows, web, tablette) : menu fixe à gauche.
/// - Téléphone : menu dans un tiroir (icône ☰).
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.location, required this.child});

  /// Chemin courant (ex. `/sales`), utilisé pour surligner l'entrée active.
  final String location;
  final Widget child;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  /// Retour au premier plan (téléphone réveillé, fenêtre réaffichée) :
  /// les alertes sont recalculées (la date a pu changer).
  late final _cycleDeVie = AppLifecycleListener(
    onResume: () {
      ref.invalidate(alertesProvider);
      ref.read(syncControllerProvider.notifier).auPremierPlan();
    },
  );

  @override
  void initState() {
    super.initState();
    _cycleDeVie; // crée l'écouteur
  }

  @override
  void dispose() {
    _cycleDeVie.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final location = widget.location;
    final child = widget.child;
    final l10n = AppLocalizations.of(context);
    final utilisateur = ref.watch(authControllerProvider).utilisateur;
    // Données reçues d'un autre appareil : les alertes changent peut-être.
    ref.listen(
      syncControllerProvider.select((e) => e.revision),
      (_, _) => ref.invalidate(alertesProvider),
    );
    // Pendant la déconnexion, la redirection arrive juste après.
    if (utilisateur == null) return const SizedBox.shrink();

    final destinations = destinationsPour(utilisateur.role);
    final index = destinations.indexWhere(
      (d) => location == d.path || location.startsWith('${d.path}/'),
    );
    final selection = index < 0 ? 0 : index;
    final title = destinations[selection].label(l10n);
    final isWide = MediaQuery.sizeOf(context).width >= _wideBreakpoint;

    Widget menu({VoidCallback? onSelected}) => _MenuList(
      destinations: destinations,
      selectedIndex: selection,
      onSelected: onSelected,
    );

    final appBar = AppBar(
      title: Text(title),
      actions: const [IndicateurSync(), SizedBox(width: 8)],
    );

    if (isWide) {
      return Scaffold(
        appBar: appBar,
        body: Row(
          children: [
            SizedBox(
              width: 280,
              child: Material(color: const Color(0xFFF3F6F4), child: menu()),
            ),
            const VerticalDivider(width: 1, thickness: 1),
            Expanded(child: child),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: appBar,
      drawer: Drawer(
        child: SafeArea(
          child: menu(onSelected: () => Navigator.of(context).pop()),
        ),
      ),
      body: child,
    );
  }
}

class _MenuList extends ConsumerWidget {
  const _MenuList({
    required this.destinations,
    required this.selectedIndex,
    this.onSelected,
  });

  final List<AppDestination> destinations;
  final int selectedIndex;

  /// Appelé après un choix (sert à fermer le tiroir sur téléphone).
  final VoidCallback? onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final utilisateur = ref.watch(authControllerProvider).utilisateur;

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.all(12),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 16),
                child: Text(
                  l10n.appTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              for (var i = 0; i < destinations.length; i++)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: ListTile(
                    key: ValueKey('menu-${destinations[i].path}'),
                    leading: Icon(destinations[i].icon, size: 28),
                    title: Text(destinations[i].label(l10n)),
                    trailing: destinations[i].path == '/alerts'
                        ? const _BadgeAlertes()
                        : null,
                    selected: i == selectedIndex,
                    onTap: () {
                      onSelected?.call();
                      context.go(destinations[i].path);
                    },
                  ),
                ),
            ],
          ),
        ),
        if (utilisateur != null) ...[
          const Divider(height: 1),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20),
            leading: const Icon(Icons.account_circle_outlined, size: 32),
            title: Text(utilisateur.nom),
            subtitle: Text(l10n.role(utilisateur.role)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            child: OutlinedButton.icon(
              key: const ValueKey('bouton-deconnexion'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(56),
              ),
              onPressed: () {
                onSelected?.call();
                ref.read(authControllerProvider.notifier).deconnecter();
              },
              icon: const Icon(Icons.logout),
              label: Text(l10n.menuDeconnexion),
            ),
          ),
        ],
      ],
    );
  }
}

/// Nombre d'alertes (péremption + stock bas) sur l'entrée « Alertes ».
class _BadgeAlertes extends ConsumerWidget {
  const _BadgeAlertes();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(alertesProvider).value?.total ?? 0;
    if (total == 0) return const SizedBox.shrink();
    return Badge(
      key: const ValueKey('badge-alertes'),
      backgroundColor: Theme.of(context).colorScheme.error,
      largeSize: 24,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      label: Text(
        total > 999 ? '999+' : '$total',
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    );
  }
}
