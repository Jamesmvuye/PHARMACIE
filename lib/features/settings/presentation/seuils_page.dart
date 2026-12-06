import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/features/alerts/presentation/providers.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/settings/presentation/providers.dart';
import 'package:pharmagest/features/settings/presentation/settings_page.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Paramètres › Seuils d'alerte : délai de péremption signalé et seuil de
/// stock bas proposé pour les nouveaux produits.
class SeuilsPage extends ConsumerStatefulWidget {
  const SeuilsPage({super.key});

  @override
  ConsumerState<SeuilsPage> createState() => _SeuilsPageState();
}

class _SeuilsPageState extends ConsumerState<SeuilsPage> {
  int? _mois;
  final _seuil = TextEditingController();
  bool _envoi = false;
  bool _essaye = false;

  @override
  void initState() {
    super.initState();
    ref.read(parametresServiceProvider).lire().then((p) {
      if (!mounted) return;
      setState(() {
        _mois = p?.moisAlertePeremption ?? 3;
        _seuil.text = '${p?.seuilStockDefaut ?? 3}';
      });
    });
  }

  @override
  void dispose() {
    _seuil.dispose();
    super.dispose();
  }

  int? get _seuilSaisi => int.tryParse(_seuil.text.trim());

  Future<void> _enregistrer() async {
    final t = AppLocalizations.of(context);
    final acteur = ref.read(authControllerProvider).utilisateur;
    final seuil = _seuilSaisi;
    if (acteur == null || _envoi || _mois == null) return;
    if (seuil == null || seuil < 0) {
      setState(() => _essaye = true);
      return;
    }
    final messager = ScaffoldMessenger.of(context);
    setState(() => _envoi = true);
    try {
      await ref
          .read(parametresServiceProvider)
          .enregistrerSeuils(
            moisPeremption: _mois!,
            seuilStock: seuil,
            acteur: acteur,
          );
      ref
        ..invalidate(parametresPharmacieProvider)
        ..invalidate(alertesProvider);
      messager.showSnackBar(SnackBar(content: Text(t.parametresEnregistres)));
    } on Exception catch (e) {
      messager.showSnackBar(SnackBar(content: Text(t.erreur(e))));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const RetourParametres(),
        Text(t.seuilsTitre, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 16),
        if (_mois == null)
          const Center(child: CircularProgressIndicator())
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(t.seuilsPeremption, style: theme.textTheme.titleMedium),
                Text(t.seuilsPeremptionAide),
                const SizedBox(height: 8),
                DropdownButtonFormField<int>(
                  key: const ValueKey('seuil-mois'),
                  initialValue: _mois,
                  items: [
                    for (final m in const [1, 2, 3, 4, 6, 9, 12])
                      DropdownMenuItem(value: m, child: Text(t.seuilsMois(m))),
                  ],
                  onChanged: (m) => setState(() => _mois = m),
                ),
                const SizedBox(height: 24),
                Text(t.seuilsStock, style: theme.textTheme.titleMedium),
                Text(t.seuilsStockAide),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('seuil-stock'),
                  controller: _seuil,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    errorText: _essaye && (_seuilSaisi ?? -1) < 0
                        ? t.seuilsStockInvalide
                        : null,
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  key: const ValueKey('seuils-enregistrer'),
                  onPressed: _envoi ? null : _enregistrer,
                  icon: const Icon(Icons.save_outlined),
                  label: Text(t.boutonEnregistrer),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
