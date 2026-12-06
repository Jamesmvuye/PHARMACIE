import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/router/redirection.dart';
import 'package:pharmagest/core/sync/indicateur_sync.dart';
import 'package:pharmagest/core/sync/sync_controller.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/alerts/presentation/marquage.dart';
import 'package:pharmagest/features/alerts/presentation/providers.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/dashboard/data/tableau_bord_service.dart';
import 'package:pharmagest/features/licence/presentation/compteur_ventes.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Recalculé à chaque ouverture de l'accueil et à chaque réception de
/// données d'un autre appareil.
final resumeJourProvider = FutureProvider.autoDispose<ResumeJour>((ref) {
  ref.watch(syncControllerProvider.select((e) => e.revision));
  return TableauBordService(ref.watch(appDatabaseProvider)).resumeDuJour();
});

/// Accueil : raccourci « Nouvelle vente », ventes du jour, alertes, état
/// de la synchronisation, compteur de la version gratuite.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final auth = ref.watch(authControllerProvider);
    final alertes = auth.peut(Permission.alertes)
        ? ref.watch(alertesProvider).value
        : null;
    final resume = auth.peut(Permission.finances)
        ? ref.watch(resumeJourProvider).value
        : null;
    final sync = ref.watch(syncControllerProvider);

    Widget carte({
      required Key key,
      required IconData icone,
      required String titre,
      required String valeur,
      String? detail,
      Color? couleur,
      String? chemin,
    }) => SizedBox(
      width: 300,
      child: Card(
        shape: couleur == null
            ? null
            : RoundedRectangleBorder(
                side: BorderSide(color: couleur, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
        child: InkWell(
          key: key,
          onTap: chemin == null ? null : () => context.go(chemin),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(icone, size: 40, color: couleur),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        valeur,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: couleur,
                        ),
                      ),
                      Text(titre, style: theme.textTheme.titleMedium),
                      if (detail != null) Text(detail),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    String usdCdf(int centimes) {
      final cdf = resume?.rapport.enCdf(centimes);
      final usd = formaterMontant(centimes, Devise.usd);
      return cdf == null ? usd : '$usd ≈ ${formaterMontant(cdf, Devise.cdf)}';
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (auth.peut(Permission.ventes))
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const ValueKey('raccourci-nouvelle-vente'),
              style: FilledButton.styleFrom(
                minimumSize: const Size(280, 72),
                textStyle: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onPressed: () => context.go('/sales'),
              icon: const Icon(Icons.point_of_sale, size: 32),
              label: Text(t.tableauNouvelleVente),
            ),
          ),
        const SizedBox(height: 16),
        const CompteurVentesGratuites(),
        if (resume != null) ...[
          const SizedBox(height: 8),
          Text(t.tableauVentesJour, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              carte(
                key: const ValueKey('tableau-ventes-jour'),
                icone: Icons.receipt_long,
                titre: t.patronNombreVentes(resume.rapport.nombreVentes),
                valeur: usdCdf(resume.rapport.chiffreAffaires),
                detail: resume.nombreAnnulees > 0
                    ? t.patronAnnulees(resume.nombreAnnulees)
                    : null,
                chemin: '/sales/ventes',
              ),
              carte(
                key: const ValueKey('tableau-benefice-jour'),
                icone: Icons.trending_up,
                titre: t.patronBeneficeJour,
                valeur: usdCdf(resume.rapport.beneficeBrut),
                chemin: '/finance',
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        if (alertes != null) ...[
          Text(t.menuAlerts, style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              carte(
                key: const ValueKey('tableau-peremption'),
                icone: Icons.event_busy,
                couleur: alertes.peremption.isEmpty ? null : rougeAlerte,
                valeur: '${alertes.peremption.length}',
                titre: t.tableauPeremption(moisAlertePeremption),
                detail: alertes.nombrePerimes > 0
                    ? t.tableauDontPerimes(alertes.nombrePerimes)
                    : null,
                chemin: '/alerts',
              ),
              carte(
                key: const ValueKey('tableau-stock-bas'),
                icone: Icons.trending_down,
                couleur: alertes.stockBas.isEmpty ? null : orangeStockBas,
                valeur: '${alertes.stockBas.length}',
                titre: t.tableauStockBas,
                chemin: '/alerts?onglet=stock',
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        Text(t.tableauSynchronisation, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Card(
          key: const ValueKey('tableau-synchronisation'),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: sync.statut == StatutSync.inactif
                ? Row(
                    children: [
                      const Icon(Icons.cloud_off_outlined, size: 32),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          ref.watch(compteDistantProvider).disponible
                              ? t.tableauSyncNonLiee
                              : t.tableauSyncLocale,
                        ),
                      ),
                      if (auth.peut(Permission.gererLicence) &&
                          ref.watch(compteDistantProvider).disponible)
                        TextButton(
                          onPressed: () => context.go(Chemins.synchronisation),
                          child: Text(t.tableauSyncActiver),
                        ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const IndicateurSync(),
                      if (sync.enAttente > 0)
                        Text(t.synchroEnAttente(sync.enAttente)),
                      if (sync.statut == StatutSync.erreur &&
                          sync.erreur != null)
                        Text(
                          sync.erreur!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}
