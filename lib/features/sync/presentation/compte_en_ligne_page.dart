import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/router/redirection.dart';
import 'package:pharmagest/core/sync/compte_distant.dart';
import 'package:pharmagest/core/sync/sync_controller.dart';
import 'package:pharmagest/core/sync/sync_service.dart';
import 'package:pharmagest/core/widgets/page_centree.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/sync/presentation/formulaire_compte.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Appareil NEUF : connexion au compte en ligne du propriétaire, puis
/// récupération complète de la pharmacie ([ModeSync.pharmacie] =
/// restauration) ou consultation à distance ([ModeSync.patron]).
class CompteEnLignePage extends ConsumerStatefulWidget {
  const CompteEnLignePage({super.key, required this.mode});
  final ModeSync mode;

  @override
  ConsumerState<CompteEnLignePage> createState() => _CompteEnLignePageState();
}

class _CompteEnLignePageState extends ConsumerState<CompteEnLignePage> {
  List<PharmacieDistante>? _pharmacies;
  PharmacieDistante? _choix;
  bool _travail = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    // Session déjà ouverte (application relancée) : on passe au choix.
    if (ref.read(compteDistantProvider).emailConnecte != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _chargerPharmacies());
    }
  }

  Future<void> _executer(Future<void> Function() f) async {
    setState(() {
      _travail = true;
      _erreur = null;
    });
    try {
      await f();
    } on Exception catch (e) {
      if (mounted) {
        setState(() => _erreur = AppLocalizations.of(context).erreurSync(e));
      }
    } finally {
      if (mounted) setState(() => _travail = false);
    }
  }

  Future<void> _chargerPharmacies() => _executer(() async {
    final liste = await ref.read(syncServiceProvider).sauvegardes();
    if (!mounted) return;
    setState(() {
      _pharmacies = liste;
      _choix = liste.first;
    });
  });

  Future<void> _recuperer() => _executer(() async {
    await ref.read(syncServiceProvider).restaurer(_choix!, mode: widget.mode);
    ref.read(syncControllerProvider.notifier).reconfigurer();
    // La redirection mène à la connexion par PIN ou au tableau du patron.
    await ref.read(authControllerProvider.notifier).recharger();
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final patron = widget.mode == ModeSync.patron;
    final pharmacies = _pharmacies;

    return PageCentree(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: _travail
                  ? null
                  : () => context.go(Chemins.premierLancement),
              icon: const Icon(Icons.arrow_back),
              label: Text(t.compteRetour),
            ),
          ),
          Icon(
            patron ? Icons.phone_android : Icons.cloud_download_outlined,
            size: 72,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: 12),
          Text(
            patron ? t.setupPatron : t.setupRestaurer,
            style: theme.textTheme.headlineMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            patron ? t.compteIntroPatron : t.compteIntroRestaurer,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          if (pharmacies == null && !_travail)
            FormulaireCompte(onConnecte: _chargerPharmacies),
          if (pharmacies != null) ...[
            if (pharmacies.length > 1) ...[
              Text(
                t.compteChoisirPharmacie,
                style: theme.textTheme.titleMedium,
              ),
              RadioGroup<PharmacieDistante>(
                groupValue: _choix,
                onChanged: (p) => setState(() => _choix = p),
                child: Column(
                  children: [
                    for (final p in pharmacies)
                      RadioListTile<PharmacieDistante>(
                        value: p,
                        title: Text(p.nom),
                      ),
                  ],
                ),
              ),
            ] else
              Text(
                pharmacies.single.nom,
                style: theme.textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('bouton-recuperer'),
              onPressed: _travail ? null : _recuperer,
              icon: const Icon(Icons.download),
              label: Text(t.compteRecuperer),
            ),
          ],
          if (_travail) ...[
            const SizedBox(height: 24),
            const Center(child: CircularProgressIndicator()),
            if (pharmacies != null) ...[
              const SizedBox(height: 12),
              Text(t.compteRestauration, textAlign: TextAlign.center),
            ],
          ],
          if (_erreur != null) ...[
            const SizedBox(height: 16),
            Text(
              _erreur!,
              key: const ValueKey('erreur-restauration'),
              style: TextStyle(color: theme.colorScheme.error),
            ),
          ],
        ],
      ),
    );
  }
}
