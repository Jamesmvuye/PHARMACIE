import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/router/redirection.dart';
import 'package:pharmagest/core/sync/sync_controller.dart';
import 'package:pharmagest/core/sync/sync_service.dart';
import 'package:pharmagest/core/widgets/champ_pin.dart';
import 'package:pharmagest/core/widgets/page_centree.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Premier lancement : création de la pharmacie et du compte propriétaire.
class PremierLancementPage extends ConsumerStatefulWidget {
  const PremierLancementPage({super.key});

  @override
  ConsumerState<PremierLancementPage> createState() =>
      _PremierLancementPageState();
}

class _PremierLancementPageState extends ConsumerState<PremierLancementPage> {
  final _formulaire = GlobalKey<FormState>();
  final _nomPharmacie = TextEditingController();
  final _nom = TextEditingController();
  final _pin = TextEditingController();
  final _confirmation = TextEditingController();
  bool _envoi = false;
  String? _erreur;

  @override
  void dispose() {
    for (final c in [_nomPharmacie, _nom, _pin, _confirmation]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _valider() async {
    if (_envoi || !_formulaire.currentState!.validate()) return;
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      await ref
          .read(authControllerProvider.notifier)
          .creerProprietaire(
            nomPharmacie: _nomPharmacie.text,
            nom: _nom.text,
            pin: _pin.text,
          );
    } catch (e) {
      if (mounted) {
        setState(() => _erreur = AppLocalizations.of(context).erreur(e));
      }
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    String? obligatoire(String? v) =>
        (v == null || v.trim().isEmpty) ? t.erreurChampObligatoire : null;

    return PageCentree(
      child: Form(
        key: _formulaire,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              Icons.local_pharmacy_outlined,
              size: 72,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              t.setupTitre,
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(t.setupIntro, textAlign: TextAlign.center),
            const SizedBox(height: 24),
            TextFormField(
              key: const ValueKey('champ-nom-pharmacie'),
              controller: _nomPharmacie,
              decoration: InputDecoration(labelText: t.champNomPharmacie),
              textCapitalization: TextCapitalization.words,
              validator: obligatoire,
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const ValueKey('champ-nom'),
              controller: _nom,
              decoration: InputDecoration(labelText: t.champVotreNom),
              textCapitalization: TextCapitalization.words,
              validator: obligatoire,
            ),
            const SizedBox(height: 16),
            ChampPin(
              key: const ValueKey('champ-pin'),
              controller: _pin,
              label: t.champPin,
            ),
            const SizedBox(height: 16),
            ChampPin(
              key: const ValueKey('champ-pin-confirmation'),
              controller: _confirmation,
              label: t.champPinConfirmation,
              confirmeAvec: _pin,
              onSubmitted: (_) => _valider(),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: 16),
              Text(
                _erreur!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 24),
            FilledButton(
              key: const ValueKey('bouton-creer-compte'),
              onPressed: _envoi ? null : _valider,
              child: Text(t.setupBouton),
            ),
            if (ref.watch(compteDistantProvider).disponible) ...[
              const SizedBox(height: 32),
              Text(t.setupDejaClient, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const ValueKey('bouton-restaurer'),
                onPressed: _envoi
                    ? null
                    : () => context.go(
                        '${Chemins.compteEnLigne}?mode=${ModeSync.pharmacie.name}',
                      ),
                icon: const Icon(Icons.cloud_download_outlined),
                label: Text(t.setupRestaurer),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const ValueKey('bouton-patron'),
                onPressed: _envoi
                    ? null
                    : () => context.go(
                        '${Chemins.compteEnLigne}?mode=${ModeSync.patron.name}',
                      ),
                icon: const Icon(Icons.phone_android),
                label: Text(t.setupPatron),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
