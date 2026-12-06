import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/sync/indicateur_sync.dart';
import 'package:pharmagest/core/sync/sync_controller.dart';
import 'package:pharmagest/core/sync/sync_service.dart';
import 'package:pharmagest/features/settings/presentation/settings_page.dart';
import 'package:pharmagest/features/sync/presentation/formulaire_compte.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

String _deux(int n) => n.toString().padLeft(2, '0');
String _dateHeure(DateTime d) =>
    '${_deux(d.day)}/${_deux(d.month)}/${d.year} '
    '${_deux(d.hour)}:${_deux(d.minute)}';

/// Paramètres › Synchronisation et sauvegarde (propriétaire).
class SynchronisationPage extends ConsumerStatefulWidget {
  const SynchronisationPage({super.key});

  @override
  ConsumerState<SynchronisationPage> createState() =>
      _SynchronisationPageState();
}

class _SynchronisationPageState extends ConsumerState<SynchronisationPage> {
  late Future<ConfigSync?> _config;
  bool _travail = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _config = ref.read(syncServiceProvider).config();
  }

  void _recharger() {
    if (!mounted) return;
    setState(() {
      _config = ref.read(syncServiceProvider).config();
    });
  }

  Future<void> _lier() async {
    setState(() {
      _travail = true;
      _erreur = null;
    });
    try {
      await ref.read(syncServiceProvider).lierCettePharmacie();
      ref.read(syncControllerProvider.notifier).reconfigurer();
      _recharger();
    } on Exception catch (e) {
      if (mounted) {
        setState(() => _erreur = AppLocalizations.of(context).erreurSync(e));
      }
    } finally {
      if (mounted) setState(() => _travail = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final compte = ref.watch(compteDistantProvider);
    final etat = ref.watch(syncControllerProvider);
    final email = compte.emailConnecte;

    return FutureBuilder<ConfigSync?>(
      future: _config,
      builder: (context, snap) {
        final config = snap.data;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const RetourParametres(),
            const SizedBox(height: 8),
            if (!compte.disponible)
              Text(t.synchroNonDisponible, key: const ValueKey('synchro-off'))
            else if (snap.connectionState != ConnectionState.done)
              const Center(child: CircularProgressIndicator())
            else ...[
              if (config == null) Text(t.synchroIntro),
              if (config != null) ...[
                Text(
                  t.synchroLiee,
                  style: theme.textTheme.titleMedium,
                  key: const ValueKey('synchro-liee'),
                ),
                const SizedBox(height: 8),
                const Align(
                  alignment: Alignment.centerLeft,
                  child: IndicateurSync(),
                ),
                if (etat.enAttente > 0)
                  Text(t.synchroEnAttente(etat.enAttente)),
                if (etat.derniere != null)
                  Text(t.synchroDerniere(_dateHeure(etat.derniere!))),
                if (etat.statut == StatutSync.erreur && etat.erreur != null)
                  Text(
                    etat.erreur!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                const SizedBox(height: 12),
                FilledButton.icon(
                  key: const ValueKey('synchro-maintenant'),
                  onPressed: etat.statut == StatutSync.enCours
                      ? null
                      : () => ref
                            .read(syncControllerProvider.notifier)
                            .synchroniser(),
                  icon: const Icon(Icons.sync),
                  label: Text(t.synchroMaintenant),
                ),
                const SizedBox(height: 16),
                Text(t.synchroPatronAide),
              ],
              const SizedBox(height: 16),
              if (email == null)
                FormulaireCompte(creation: true, onConnecte: _recharger)
              else ...[
                Text(
                  t.synchroCompte(email),
                  key: const ValueKey('synchro-email'),
                ),
                const SizedBox(height: 12),
                if (config == null)
                  FilledButton.icon(
                    key: const ValueKey('synchro-lier'),
                    onPressed: _travail ? null : _lier,
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: Text(t.synchroLier),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  key: const ValueKey('synchro-deconnecter'),
                  onPressed: _travail
                      ? null
                      : () async {
                          await compte.deconnecter();
                          _recharger();
                        },
                  icon: const Icon(Icons.logout),
                  label: Text(t.synchroDeconnecter),
                ),
              ],
              if (_erreur != null) ...[
                const SizedBox(height: 12),
                Text(
                  _erreur!,
                  key: const ValueKey('erreur-synchro'),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              ],
            ],
          ],
        );
      },
    );
  }
}
