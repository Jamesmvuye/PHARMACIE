import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/sync/serveur_sync.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/licence/data/licence_service.dart';
import 'package:pharmagest/features/licence/presentation/compteur_ventes.dart';
import 'package:pharmagest/features/licence/presentation/providers.dart';
import 'package:pharmagest/features/settings/presentation/settings_page.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

String _deux(int n) => n.toString().padLeft(2, '0');
String _date(DateTime d) => '${_deux(d.day)}/${_deux(d.month)}/${d.year}';

extension LibellesLicence on AppLocalizations {
  String erreurLicence(Object e) => switch (e) {
    LicenceRefuseeException(:final motif) => switch (motif) {
      MotifLicence.interdite => licenceErreurInterdite,
      MotifLicence.formatInvalide => licenceErreurFormat,
      MotifLicence.inconnue => licenceErreurInconnue,
      MotifLicence.dejaUtilisee => licenceErreurDejaUtilisee,
      MotifLicence.desactivee => licenceErreurDesactivee,
      MotifLicence.expiree => licenceErreurExpiree,
      MotifLicence.reponseInvalide => licenceErreurReponse,
      MotifLicence.indisponible => licenceErreurIndisponible,
    },
    ServeurInjoignable() => licenceErreurHorsLigne,
    ServeurRefus(:final message) => erreurServeurRefus(message),
    _ => erreur(e),
  };
}

/// Paramètres › Licence (propriétaire) : activation par clé.
class LicencePage extends ConsumerStatefulWidget {
  const LicencePage({super.key});

  @override
  ConsumerState<LicencePage> createState() => _LicencePageState();
}

class _LicencePageState extends ConsumerState<LicencePage> {
  final _cle = TextEditingController();
  bool _envoi = false;
  String? _erreur;

  @override
  void dispose() {
    _cle.dispose();
    super.dispose();
  }

  Future<void> _activer() async {
    final acteur = ref.read(authControllerProvider).utilisateur;
    if (acteur == null || _envoi) return;
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    try {
      await ref.read(licenceServiceProvider).activer(_cle.text, acteur: acteur);
      ref.invalidate(etatLicenceProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).licenceActivee)),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        setState(() => _erreur = AppLocalizations.of(context).erreurLicence(e));
      }
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final etat = ref.watch(etatLicenceProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const RetourParametres(),
        const SizedBox(height: 8),
        ...switch (etat) {
          AsyncValue(:final value?) when value.active => [
            Card(
              key: const ValueKey('licence-active'),
              child: ListTile(
                leading: Icon(
                  Icons.verified,
                  size: 40,
                  color: theme.colorScheme.primary,
                ),
                title: Text(t.licenceActiveTitre),
                subtitle: Text(
                  [
                    t.licenceCleAffichee(value.cle ?? ''),
                    value.expireLe == null
                        ? t.licenceSansEcheance
                        : t.licenceEcheance(_date(value.expireLe!)),
                    t.licenceHorsLigne,
                  ].join('\n'),
                ),
              ),
            ),
          ],
          AsyncValue(hasValue: true) => [
            const CompteurVentesGratuites(),
            const SizedBox(height: 16),
            Text(t.licenceIntro),
            const SizedBox(height: 16),
            TextField(
              key: const ValueKey('champ-cle-licence'),
              controller: _cle,
              textCapitalization: TextCapitalization.characters,
              style: const TextStyle(fontSize: 20, letterSpacing: 1.5),
              decoration: InputDecoration(
                labelText: t.licenceChampCle,
                hintText: 'PHG-XXXX-XXXX-XXXX',
              ),
              onSubmitted: (_) => _activer(),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: 12),
              Text(
                _erreur!,
                key: const ValueKey('erreur-licence'),
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('bouton-activer-licence'),
              onPressed: _envoi ? null : _activer,
              icon: _envoi
                  ? const SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.key),
              label: Text(t.licenceActiver),
            ),
            const SizedBox(height: 8),
            Text(t.licenceUneSeuleFois, style: theme.textTheme.bodySmall),
          ],
          AsyncValue(:final error?) => [Text(t.erreur(error))],
          _ => [const Center(child: CircularProgressIndicator())],
        },
      ],
    );
  }
}
