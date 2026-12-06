import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/features/inventory/presentation/inventaire_journalier.dart';
import 'package:pharmagest/features/inventory/presentation/inventaire_physique.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Inventaire : journalier (ventes du jour) et physique (comptage).
class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key, this.physique = false});

  /// Ouvre directement l'onglet « Inventaire physique ».
  final bool physique;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      initialIndex: physique ? 1 : 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabBar(
            labelStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
            tabs: [
              Tab(
                key: const ValueKey('onglet-journalier'),
                text: t.inventaireJournalier,
              ),
              Tab(
                key: const ValueKey('onglet-physique'),
                text: t.inventairePhysique,
              ),
            ],
          ),
          const Expanded(
            child: TabBarView(
              children: [InventaireJournalierVue(), InventairePhysiqueVue()],
            ),
          ),
        ],
      ),
    );
  }
}
