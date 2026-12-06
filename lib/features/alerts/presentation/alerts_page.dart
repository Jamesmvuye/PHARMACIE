import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/daos/stock_dao.dart';
import 'package:pharmagest/features/alerts/data/alertes_service.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/alerts/presentation/marquage.dart';
import 'package:pharmagest/features/alerts/presentation/providers.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Onglets de l'écran Alertes (`/alerts?onglet=stock`).
enum OngletAlertes { peremption, stock }

/// Alertes : Péremption et Stock bas, les plus urgentes en haut.
class AlertsPage extends ConsumerWidget {
  const AlertsPage({super.key, this.onglet = OngletAlertes.peremption});

  final OngletAlertes onglet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final alertes = ref.watch(alertesProvider);
    final a = alertes.value ?? const Alertes.vides();

    return DefaultTabController(
      length: 2,
      initialIndex: onglet.index,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Wrap(
              spacing: 12,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton.icon(
                  key: const ValueKey('bouton-requisition'),
                  onPressed: () => context.go('/alerts/requisition'),
                  icon: const Icon(Icons.playlist_add_check),
                  label: Text(t.requisitionBouton),
                ),
                Text(t.alertesCalculLocal),
              ],
            ),
          ),
          TabBar(
            labelStyle: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
            tabs: [
              Tab(
                key: const ValueKey('onglet-peremption'),
                text: t.alertesOngletPeremption(a.peremption.length),
              ),
              Tab(
                key: const ValueKey('onglet-stock'),
                text: t.alertesOngletStock(a.stockBas.length),
              ),
            ],
          ),
          Expanded(
            child: alertes.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text(t.erreur(e))),
              data: (a) => TabBarView(
                children: [
                  _ListePeremption(alertes: a.peremption),
                  _ListeStock(alertes: a.stockBas),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Vide extends StatelessWidget {
  const _Vide(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.check_circle_outline, size: 48),
          const SizedBox(height: 12),
          Text(texte, textAlign: TextAlign.center),
        ],
      ),
    ),
  );
}

class _ListePeremption extends StatelessWidget {
  const _ListePeremption({required this.alertes});
  final List<AlertePeremption> alertes;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (alertes.isEmpty) return _Vide(t.alertesAucunePeremption);
    return ListView.builder(
      key: const ValueKey('liste-peremption'),
      padding: const EdgeInsets.all(16),
      itemCount: alertes.length,
      itemBuilder: (context, i) {
        final a = alertes[i];
        final perime = a.etat == EtatPeremption.perime;
        final date = formaterDate(a.lot.dateExpiration);
        return LotAlerte(
          key: ValueKey('alerte-lot-${a.lot.id}'),
          etat: a.etat,
          child: ListTile(
            onTap: () => context.go('/purchases/lots/${a.lot.id}'),
            leading: Icon(
              perime ? Icons.block : Icons.event_busy,
              color: rougeAlerte,
              size: 32,
            ),
            title: Text(
              a.produit.designation,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              [
                perime
                    ? t.alertePerimeDepuis(date, -a.jours)
                    : t.alerteExpireDans(date, a.jours),
                if (a.lot.numeroLot != null) t.alerteLot(a.lot.numeroLot!),
                t.quantite(a.lot.quantiteRestanteUnites, a.produit),
                if (perime) t.lotPerimeBloque,
              ].join(' · '),
              style: perime
                  ? const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w600,
                    )
                  : null,
            ),
            trailing: const Icon(Icons.chevron_right),
          ),
        );
      },
    );
  }
}

class _ListeStock extends StatelessWidget {
  const _ListeStock({required this.alertes});
  final List<AlerteStock> alertes;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    if (alertes.isEmpty) return _Vide(t.alertesAucunStockBas);
    return ListView.builder(
      key: const ValueKey('liste-stock-bas'),
      padding: const EdgeInsets.all(16),
      itemCount: alertes.length,
      itemBuilder: (context, i) {
        final a = alertes[i];
        final p = a.produit;
        return Card(
          child: ListTile(
            key: ValueKey('alerte-stock-${p.id}'),
            onTap: () => context.go('/products/${p.id}'),
            leading: Icon(
              a.rupture ? Icons.remove_shopping_cart : Icons.trending_down,
              color: orangeStockBas,
              size: 32,
            ),
            title: Text(
              p.designation,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              t.alerteSeuil(
                seuilEnUnites(p) == 0 ? '0' : t.quantite(seuilEnUnites(p), p),
              ),
            ),
            trailing: Text(
              t.quantite(a.stockUnites, p),
              style: const TextStyle(
                color: orangeStockBas,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
        );
      },
    );
  }
}
