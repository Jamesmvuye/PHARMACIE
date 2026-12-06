import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/router/redirection.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/licence/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Version gratuite : « 12 / 30 ventes ce mois » avec une barre. Rien
/// quand la licence est active. Touché (propriétaire) : page Licence.
class CompteurVentesGratuites extends ConsumerWidget {
  const CompteurVentesGratuites({super.key, this.compact = false});

  /// Pastille d'une ligne (en-tête de la caisse).
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final etat = ref.watch(etatLicenceProvider).value;
    if (etat == null || etat.active) return const SizedBox.shrink();
    final couleurs = Theme.of(context).colorScheme;
    final epuise = etat.restantes == 0;
    final couleur = epuise
        ? couleurs.error
        : etat.restantes <= 5
        ? const Color(0xFFB45309) // orange foncé lisible sur blanc
        : couleurs.primary;
    final texte = t.licenceCompteur(etat.ventesDuMois, etat.quota);
    final proprietaire = ref
        .watch(authControllerProvider)
        .peut(Permission.gererLicence);
    void ouvrir() => context.go(Chemins.licence);

    if (compact) {
      return ActionChip(
        key: const ValueKey('compteur-ventes-gratuites'),
        avatar: Icon(Icons.lock_clock_outlined, color: couleur, size: 20),
        label: Text(texte, style: TextStyle(color: couleur)),
        onPressed: proprietaire ? ouvrir : null,
      );
    }
    return Card(
      key: const ValueKey('compteur-ventes-gratuites'),
      child: InkWell(
        onTap: proprietaire ? ouvrir : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t.licenceVersionGratuite,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                texte,
                style: TextStyle(color: couleur, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 8),
              LinearProgressIndicator(
                value: etat.ventesDuMois / etat.quota,
                color: couleur,
                minHeight: 8,
              ),
              const SizedBox(height: 8),
              Text(
                epuise
                    ? t.licenceQuotaAtteint
                    : t.licenceRestantes(etat.restantes),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
