import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/sync/indicateur_sync.dart';
import 'package:pharmagest/core/sync/sync_controller.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/finance/domain/rapport_financier.dart';
import 'package:pharmagest/features/patron/data/patron_service.dart';
import 'package:pharmagest/features/patron/domain/notifications_patron.dart';
import 'package:pharmagest/features/sales/presentation/libelles_ventes.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

final patronServiceProvider = Provider<PatronService>(
  (ref) => PatronService(ref.watch(appDatabaseProvider)),
);

/// Recalculé à chaque réception de données (temps réel).
final tableauPatronProvider = FutureProvider.autoDispose<TableauPatron>((ref) {
  ref.watch(syncControllerProvider.select((e) => e.revision));
  return ref.watch(patronServiceProvider).tableau();
});

String _deux(int n) => n.toString().padLeft(2, '0');
String _dateHeure(DateTime d) =>
    '${_deux(d.day)}/${_deux(d.month)} ${_deux(d.hour)}:${_deux(d.minute)}';

extension LibellesPatron on AppLocalizations {
  String typeNotification(TypeNotification type) => switch (type) {
    TypeNotification.venteAnnulee => notifVenteAnnulee,
    TypeNotification.ecartCaisse => notifEcartCaisse,
    TypeNotification.modificationPrix => notifModificationPrix,
  };
}

/// « Patron à distance » : le propriétaire suit sa pharmacie depuis son
/// téléphone, en LECTURE SEULE (aucun bouton ne modifie les données).
class PatronPage extends ConsumerWidget {
  const PatronPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    // Le contrôleur vit tant que cette page est affichée.
    ref.watch(syncControllerProvider.select((e) => e.statut));
    // Notification à l'arrivée d'une nouvelle alerte.
    ref.listen(tableauPatronProvider, (avant, apres) {
      final ancien = avant?.value?.nouvelles.length;
      final nouvelles = apres.value?.nouvelles ?? const [];
      if (ancien != null && nouvelles.length > ancien) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              t.patronNouvelleAlerte(t.typeNotification(nouvelles.first.type)),
            ),
          ),
        );
      }
    });
    final tableau = ref.watch(tableauPatronProvider);
    final nom = tableau.value?.nomPharmacie;

    return Scaffold(
      appBar: AppBar(
        title: Text(nom ?? t.patronTitre),
        actions: const [IndicateurSync(), SizedBox(width: 8)],
      ),
      body: RefreshIndicator(
        onRefresh: () =>
            ref.read(syncControllerProvider.notifier).synchroniser(),
        child: switch (tableau) {
          AsyncValue(:final value?) => _Contenu(tableau: value),
          AsyncValue(:final error?) => ListView(
            padding: const EdgeInsets.all(16),
            children: [Text(t.erreur(error))],
          ),
          _ => const Center(child: CircularProgressIndicator()),
        },
      ),
    );
  }
}

class _Contenu extends ConsumerWidget {
  const _Contenu({required this.tableau});
  final TableauPatron tableau;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final jour = tableau.jour;
    final mois = tableau.mois;

    String usd(RapportFinancier r, int centimes) {
      final cdf = r.enCdf(centimes);
      final texte = formaterMontant(centimes, Devise.usd);
      return cdf == null
          ? texte
          : '$texte  ≈ ${formaterMontant(cdf, Devise.cdf)}';
    }

    Widget section(String titre, Key key, List<Widget> enfants) => Card(
      key: key,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(titre, style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            ...enfants,
          ],
        ),
      ),
    );

    Widget ligne(String libelle, String valeur, {bool fort = false}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(libelle)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              valeur,
              textAlign: TextAlign.end,
              style: fort ? const TextStyle(fontWeight: FontWeight.w700) : null,
            ),
          ),
        ],
      ),
    );

    final nouvelles = tableau.nouvelles;
    final notifications = tableau.notifications.take(10).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(t.patronLectureSeule, style: theme.textTheme.bodySmall),
        const SizedBox(height: 8),
        section(t.patronNotifications, const ValueKey('patron-notifications'), [
          if (nouvelles.isNotEmpty)
            Text(
              t.patronNouvelles(nouvelles.length),
              style: TextStyle(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          if (notifications.isEmpty) Text(t.patronAucuneNotification),
          for (final n in notifications)
            _CarteNotification(
              notification: n,
              nouvelle: nouvelles.contains(n),
              auteur: tableau.noms[n.entree.utilisateurId],
            ),
          if (nouvelles.isNotEmpty)
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const ValueKey('patron-marquer-lu'),
                onPressed: () async {
                  await ref
                      .read(patronServiceProvider)
                      .marquerVu(nouvelles.first.date);
                  ref.invalidate(tableauPatronProvider);
                },
                child: Text(t.patronMarquerLu),
              ),
            ),
        ]),
        section(t.patronVentesJour, const ValueKey('patron-ventes-jour'), [
          ligne(
            t.patronNombreVentes(tableau.nombreVentesJour),
            usd(jour, jour.chiffreAffaires),
            fort: true,
          ),
          if (tableau.nombreAnnuleesJour > 0)
            Text(
              t.patronAnnulees(tableau.nombreAnnuleesJour),
              style: TextStyle(color: theme.colorScheme.error),
            ),
        ]),
        section(t.patronEncaissements, const ValueKey('patron-encaissements'), [
          if (tableau.encaissements.isEmpty) Text(t.patronAucunEncaissement),
          for (final mode in ModePaiement.values)
            if (tableau.encaissements[mode] case final parDevise?)
              ligne(
                t.modePaiement(mode),
                [
                  for (final d in Devise.values)
                    if ((parDevise[d] ?? 0) != 0)
                      formaterMontant(parDevise[d]!, d),
                ].join(' + '),
              ),
        ]),
        section(t.patronBenefice, const ValueKey('patron-benefice'), [
          ligne(t.patronBeneficeJour, usd(jour, jour.beneficeBrut), fort: true),
          ligne(t.patronBeneficeMois, usd(mois, mois.beneficeBrut), fort: true),
          ligne(t.patronGainNetMois, usd(mois, mois.gainNet)),
        ]),
        section(
          t.patronStockBas(tableau.alertes.stockBas.length),
          const ValueKey('patron-stock-bas'),
          [
            for (final a in tableau.alertes.stockBas.take(8))
              Text('• ${a.produit.designation}'),
          ],
        ),
        section(
          t.patronPeremptions(tableau.alertes.peremption.length),
          const ValueKey('patron-peremptions'),
          [
            for (final a in tableau.alertes.peremption.take(8))
              Text(
                '• ${a.produit.designation} — '
                '${a.jours < 0 ? t.patronPerime : t.patronDansJours(a.jours)}',
              ),
          ],
        ),
        section(t.patronDernieresActions, const ValueKey('patron-journal'), [
          for (final e in tableau.dernieresActions)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Text(
                '${_dateHeure(e.date)} · ${t.actionAudit(e.action)} · '
                '${tableau.noms[e.utilisateurId] ?? t.journalSysteme}',
              ),
            ),
        ]),
      ],
    );
  }
}

class _CarteNotification extends StatelessWidget {
  const _CarteNotification({
    required this.notification,
    required this.nouvelle,
    this.auteur,
  });

  final NotificationPatron notification;
  final bool nouvelle;
  final String? auteur;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final n = notification;
    final details = [
      ?n.sujet,
      if (n.type == TypeNotification.ecartCaisse) ...[
        if (n.ecartUsd != 0) formaterEcart(n.ecartUsd, Devise.usd),
        if (n.ecartCdf != 0) formaterEcart(n.ecartCdf, Devise.cdf),
      ],
      if (n.motif != null && n.motif!.isNotEmpty) t.notifMotif(n.motif!),
    ];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(switch (n.type) {
        TypeNotification.venteAnnulee => Icons.cancel_outlined,
        TypeNotification.ecartCaisse => Icons.point_of_sale,
        TypeNotification.modificationPrix => Icons.sell_outlined,
      }, color: nouvelle ? Theme.of(context).colorScheme.error : null),
      title: Text(
        t.typeNotification(n.type),
        style: nouvelle ? const TextStyle(fontWeight: FontWeight.w700) : null,
      ),
      subtitle: Text(
        [
          ...details,
          '${_dateHeure(n.date)} · ${auteur ?? t.journalSysteme}',
        ].join('\n'),
      ),
    );
  }
}
