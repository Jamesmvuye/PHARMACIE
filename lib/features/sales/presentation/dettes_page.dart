import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/sales/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// « Ce qu'on nous doit » : un montant par devise, jamais additionnées.
String resteDu(Map<Devise, int> parDevise) => [
  for (final d in Devise.values)
    if ((parDevise[d] ?? 0) > 0) formaterMontant(parDevise[d]!, d),
].join(' + ');

/// Module Dettes : liste des clients débiteurs.
class DettesPage extends ConsumerWidget {
  const DettesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final debiteurs = ref.watch(clientsDebiteursProvider);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => context.go('/sales'),
            icon: const Icon(Icons.arrow_back),
            label: Text(t.retourCaisse),
          ),
        ),
        Text(t.dettesTitre, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        ...debiteurs.when(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (e, _) => [Text(t.erreur(e))],
          data: (liste) {
            if (liste.isEmpty) return [Text(t.dettesAucune)];
            final total = <Devise, int>{};
            for (final d in liste) {
              d.resteParDevise.forEach(
                (k, v) => total[k] = (total[k] ?? 0) + v,
              );
            }
            return [
              Text(
                t.dettesTotal(liste.length, resteDu(total)),
                key: const ValueKey('dettes-total'),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final d in liste)
                Card(
                  child: ListTile(
                    key: ValueKey('debiteur-${d.client.id}'),
                    onTap: () => context.go('/sales/dettes/${d.client.id}'),
                    leading: const Icon(Icons.person_outline),
                    title: Text(
                      d.client.nom,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      [
                        ?d.client.telephone,
                        t.dettesNombre(d.nombreDettes),
                        t.dettesDepuis(formaterDate(d.plusAncienne)),
                      ].join(' · '),
                    ),
                    trailing: Text(
                      resteDu(d.resteParDevise),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                ),
            ];
          },
        ),
      ],
    );
  }
}
