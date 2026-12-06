import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/router/redirection.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/sales/presentation/providers.dart';
import 'package:pharmagest/features/sales/presentation/taux_dialog.dart';
import 'package:pharmagest/features/settings/data/ouvrir_copie.dart'
    if (dart.library.ffi) 'package:pharmagest/features/settings/data/ouvrir_copie_native.dart';
import 'package:pharmagest/features/settings/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Nom de chaque langue dans cette langue.
const nomsLangues = {'fr': 'Français', 'sw': 'Kiswahili', 'ln': 'Lingála'};

/// Paramètres : chaque entrée n'apparaît que si le rôle y a droit.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _changerTaux(BuildContext context, WidgetRef ref) async {
    final caisse = ref.read(caisseServiceProvider);
    final dernier = await caisse.dernierTaux();
    if (!context.mounted) return;
    final taux = await saisirTaux(
      context,
      initial: dernier,
      premiereVente: false,
    );
    if (taux == null) return;
    await caisse.definirTauxDuJour(taux);
    ref.invalidate(tauxDuJourProvider);
  }

  Future<void> _changerLangue(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final actuelle = ref.read(langueProvider).languageCode;
    final code = await showDialog<String>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text(t.parametresLangue),
        children: [
          for (final l in languesDisponibles)
            ListTile(
              key: ValueKey('langue-$l'),
              leading: Icon(
                l == actuelle
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
              ),
              title: Text(nomsLangues[l] ?? l),
              onTap: () => Navigator.of(ctx).pop(l),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
            child: Text(
              t.langueTraductionEnCours,
              style: Theme.of(ctx).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
    if (code != null) await ref.read(langueProvider.notifier).choisir(code);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final taux = ref.watch(tauxDuJourProvider).value;
    final pharmacie = ref.watch(parametresPharmacieProvider).value;

    Widget entree({
      required Key key,
      required IconData icone,
      required String titre,
      required String description,
      required VoidCallback onTap,
    }) => Card(
      child: ListTile(
        key: key,
        leading: Icon(icone, size: 32),
        title: Text(titre),
        subtitle: Text(description),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (auth.peut(Permission.parametres))
          entree(
            key: const ValueKey('parametres-pharmacie'),
            icone: Icons.storefront_outlined,
            titre: t.parametresPharmacie,
            description:
                pharmacie?.nomPharmacie ?? t.parametresPharmacieDescription,
            onTap: () => context.go(Chemins.pharmacie),
          ),
        if (auth.peut(Permission.parametres))
          entree(
            key: const ValueKey('parametres-taux'),
            icone: Icons.currency_exchange,
            titre: t.parametresTaux,
            description: taux == null
                ? t.parametresTauxAucun
                : formaterTaux(taux),
            onTap: () => _changerTaux(context, ref),
          ),
        if (auth.peut(Permission.parametres))
          entree(
            key: const ValueKey('parametres-seuils'),
            icone: Icons.tune,
            titre: t.parametresSeuils,
            description: pharmacie == null
                ? t.parametresSeuilsDescription
                : t.parametresSeuilsResume(
                    pharmacie.moisAlertePeremption,
                    pharmacie.seuilStockDefaut,
                  ),
            onTap: () => context.go(Chemins.seuils),
          ),
        entree(
          key: const ValueKey('parametres-imprimante'),
          icone: Icons.print_outlined,
          titre: t.parametresImprimante,
          description: t.parametresImprimanteDescription,
          onTap: () => context.go(Chemins.imprimante),
        ),
        entree(
          key: const ValueKey('parametres-langue'),
          icone: Icons.translate,
          titre: t.parametresLangue,
          description:
              nomsLangues[ref.watch(langueProvider).languageCode] ?? '',
          onTap: () => _changerLangue(context, ref),
        ),
        if (auth.peut(Permission.gererEmployes))
          entree(
            key: const ValueKey('parametres-employes'),
            icone: Icons.people_outline,
            titre: t.parametresEmployes,
            description: t.parametresEmployesDescription,
            onTap: () => context.go(Chemins.employes),
          ),
        if (auth.peut(Permission.consulterAudit))
          entree(
            key: const ValueKey('parametres-journal'),
            icone: Icons.history,
            titre: t.parametresJournal,
            description: t.parametresJournalDescription,
            onTap: () => context.go(Chemins.journal),
          ),
        // Sauvegarde par fichier : Android et Windows (pas dans le navigateur).
        if (sauvegardeFichierDisponible && auth.peut(Permission.gererLicence))
          entree(
            key: const ValueKey('parametres-sauvegarde'),
            icone: Icons.save_alt,
            titre: t.parametresSauvegarde,
            description: t.parametresSauvegardeDescription,
            onTap: () => context.go(Chemins.sauvegarde),
          ),
        if (auth.peut(Permission.gererLicence))
          entree(
            key: const ValueKey('parametres-synchronisation'),
            icone: Icons.cloud_sync_outlined,
            titre: t.parametresSynchro,
            description: t.parametresSynchroDescription,
            onTap: () => context.go(Chemins.synchronisation),
          ),
        if (auth.peut(Permission.gererLicence))
          entree(
            key: const ValueKey('parametres-licence'),
            icone: Icons.verified_outlined,
            titre: t.parametresLicence,
            description: t.parametresLicenceDescription,
            onTap: () => context.go(Chemins.licence),
          ),
      ],
    );
  }
}

/// Bouton « ← Paramètres » en haut des sous-pages.
class RetourParametres extends StatelessWidget {
  const RetourParametres({super.key});

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton.icon(
      onPressed: () => context.go('/settings'),
      icon: const Icon(Icons.arrow_back),
      label: Text(AppLocalizations.of(context).retourParametres),
    ),
  );
}
