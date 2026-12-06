import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/settings/presentation/providers.dart';
import 'package:pharmagest/features/settings/presentation/settings_page.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Paramètres › Pharmacie : nom, adresse, téléphone (en-tête des reçus).
class PharmaciePage extends ConsumerStatefulWidget {
  const PharmaciePage({super.key});

  @override
  ConsumerState<PharmaciePage> createState() => _PharmaciePageState();
}

class _PharmaciePageState extends ConsumerState<PharmaciePage> {
  final _nom = TextEditingController();
  final _adresse = TextEditingController();
  final _telephone = TextEditingController();
  bool _charge = false;
  bool _envoi = false;
  bool _essaye = false;

  @override
  void initState() {
    super.initState();
    ref.read(parametresServiceProvider).lire().then((p) {
      if (!mounted) return;
      setState(() {
        _nom.text = p?.nomPharmacie ?? '';
        _adresse.text = p?.adresse ?? '';
        _telephone.text = p?.telephone ?? '';
        _charge = true;
      });
    });
  }

  @override
  void dispose() {
    _nom.dispose();
    _adresse.dispose();
    _telephone.dispose();
    super.dispose();
  }

  Future<void> _enregistrer() async {
    final t = AppLocalizations.of(context);
    final acteur = ref.read(authControllerProvider).utilisateur;
    if (acteur == null || _envoi) return;
    if (_nom.text.trim().isEmpty) {
      setState(() => _essaye = true);
      return;
    }
    final messager = ScaffoldMessenger.of(context);
    setState(() => _envoi = true);
    try {
      await ref
          .read(parametresServiceProvider)
          .enregistrerPharmacie(
            nom: _nom.text,
            adresse: _adresse.text,
            telephone: _telephone.text,
            acteur: acteur,
          );
      ref.invalidate(parametresPharmacieProvider);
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
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const RetourParametres(),
        Text(
          t.pharmacieTitre,
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 4),
        Text(t.pharmacieIntro),
        const SizedBox(height: 16),
        if (!_charge)
          const Center(child: CircularProgressIndicator())
        else
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  key: const ValueKey('pharmacie-nom'),
                  controller: _nom,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(
                    labelText: t.pharmacieNom,
                    errorText: _essaye && _nom.text.trim().isEmpty
                        ? t.pharmacieNomObligatoire
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('pharmacie-adresse'),
                  controller: _adresse,
                  maxLines: 2,
                  decoration: InputDecoration(labelText: t.pharmacieAdresse),
                ),
                const SizedBox(height: 12),
                TextField(
                  key: const ValueKey('pharmacie-telephone'),
                  controller: _telephone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(labelText: t.pharmacieTelephone),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  key: const ValueKey('pharmacie-enregistrer'),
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
