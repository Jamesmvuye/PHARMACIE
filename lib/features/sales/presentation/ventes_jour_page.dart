import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/dates.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/purchases/presentation/libelles_achats.dart';
import 'package:pharmagest/features/sales/presentation/libelles_ventes.dart';
import 'package:pharmagest/features/sales/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Ventes d'une journée (aujourd'hui par défaut), annulées comprises.
class VentesJourPage extends ConsumerStatefulWidget {
  const VentesJourPage({super.key});

  @override
  ConsumerState<VentesJourPage> createState() => _VentesJourPageState();
}

class _VentesJourPageState extends ConsumerState<VentesJourPage> {
  DateTime _jour = debutDuJour(DateTime.now());

  void _decaler(int jours) => setState(
    () => _jour = DateTime(_jour.year, _jour.month, _jour.day + jours),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ventes = ref.watch(ventesDuJourProvider(_jour));
    final aujourdhui = debutDuJour(DateTime.now());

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
        Wrap(
          spacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(t.ventesDuJour, style: theme.textTheme.headlineSmall),
            IconButton(
              key: const ValueKey('ventes-jour-precedent'),
              onPressed: () => _decaler(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            TextButton(
              key: const ValueKey('ventes-jour-date'),
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _jour,
                  firstDate: DateTime(2020),
                  lastDate: aujourdhui,
                );
                if (d != null) setState(() => _jour = debutDuJour(d));
              },
              child: Text(formaterDate(_jour)),
            ),
            IconButton(
              key: const ValueKey('ventes-jour-suivant'),
              onPressed: _jour.isBefore(aujourdhui) ? () => _decaler(1) : null,
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...ventes.when(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (e, _) => [Text(t.erreur(e))],
          data: (liste) {
            if (liste.isEmpty) return [Text(t.ventesAucune)];
            final validees = liste
                .where((r) => r.vente.statut == StatutVente.validee)
                .map((r) => r.vente);
            final totaux = {
              for (final d in Devise.values)
                d: validees
                    .where((v) => v.devise == d)
                    .fold(0, (s, v) => s + v.total),
            };
            final montants = [
              for (final e in totaux.entries)
                if (e.value > 0) formaterMontant(e.value, e.key),
            ];
            return [
              Text(
                t.ventesTotalJour(
                  validees.length,
                  montants.isEmpty ? '0' : montants.join(' + '),
                ),
                key: const ValueKey('ventes-jour-total'),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final r in liste)
                Card(
                  child: ListTile(
                    key: ValueKey('vente-${r.vente.id}'),
                    onTap: () => context.go('/sales/ventes/${r.vente.id}'),
                    title: Text(
                      '${r.vente.numero} — '
                      '${formaterMontant(r.vente.total, r.vente.devise)}',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        decoration: r.vente.statut == StatutVente.annulee
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Text(
                      [
                        formaterDateHeure(r.vente.date),
                        t.modePaiement(r.vente.modePaiement),
                        t.ventesArticles(r.nombreArticles),
                        ?r.vendeur,
                        ?r.client,
                        if (r.vente.statut == StatutVente.annulee)
                          t.venteAnnulee,
                      ].join(' · '),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                  ),
                ),
            ];
          },
        ),
      ],
    );
  }
}
