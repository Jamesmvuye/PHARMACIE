import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/widgets/champ_pin.dart';
import 'package:pharmagest/features/auth/data/gestion_employes.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/settings/presentation/settings_page.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

final employesProvider = FutureProvider.autoDispose<List<Utilisateur>>(
  (ref) => ref.watch(appDatabaseProvider).utilisateursDao.listerTous(),
);

/// Gestion des employés (propriétaire et gérant).
class EmployesPage extends ConsumerWidget {
  const EmployesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final acteur = ref.watch(authControllerProvider).utilisateur!;
    final employes = ref.watch(employesProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const RetourParametres(),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const ValueKey('bouton-ajouter-employe'),
          onPressed: () => showDialog<void>(
            context: context,
            builder: (_) => _DialogueAjout(acteur: acteur),
          ),
          icon: const Icon(Icons.person_add_alt_1),
          label: Text(t.employesAjouter),
        ),
        const SizedBox(height: 16),
        ...employes.when(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (e, _) => [Text(t.erreur(e))],
          data: (liste) => [
            for (final u in liste) _CarteEmploye(acteur: acteur, employe: u),
          ],
        ),
      ],
    );
  }
}

class _CarteEmploye extends ConsumerWidget {
  const _CarteEmploye({required this.acteur, required this.employe});

  final Utilisateur acteur;
  final Utilisateur employe;

  Future<void> _executer(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(GestionEmployes g) action,
  ) async {
    final t = AppLocalizations.of(context);
    try {
      await action(ref.read(gestionEmployesProvider));
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.erreur(e))));
      }
    }
    ref.invalidate(employesProvider);
  }

  Future<void> _changerRole(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final choix = await showDialog<RoleUtilisateur>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('${t.employesChangerRole} — ${employe.nom}'),
        children: [
          for (final r in rolesAttribuables(acteur.role))
            SimpleDialogOption(
              key: ValueKey('choix-role-${r.code}'),
              onPressed: () => Navigator.of(ctx).pop(r),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Row(
                children: [
                  Icon(
                    r == employe.role
                        ? Icons.radio_button_checked
                        : Icons.radio_button_unchecked,
                  ),
                  const SizedBox(width: 12),
                  Text(t.role(r), style: const TextStyle(fontSize: 18)),
                ],
              ),
            ),
        ],
      ),
    );
    if (choix == null || choix == employe.role || !context.mounted) return;
    await _executer(
      context,
      ref,
      (g) => g.changerRole(
        acteur: acteur,
        cibleId: employe.id,
        nouveauRole: choix,
      ),
    );
  }

  Future<void> _basculerActif(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    if (employe.actif) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (ctx) => AlertDialog(
          content: Text(t.employesConfirmerDesactivation(employe.nom)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(t.boutonAnnuler),
            ),
            FilledButton(
              key: const ValueKey('confirmer-desactivation'),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(t.employesDesactiver),
            ),
          ],
        ),
      );
      if (ok != true || !context.mounted) return;
    }
    await _executer(
      context,
      ref,
      (g) => g.definirActif(
        acteur: acteur,
        cibleId: employe.id,
        actif: !employe.actif,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final modifiable = GestionEmployes.peutModifier(acteur, employe);

    return Card(
      key: ValueKey('employe-${employe.nom}'),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  employe.actif ? Icons.person : Icons.person_off_outlined,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(employe.nom, style: theme.textTheme.titleMedium),
                      Text(
                        [
                          t.role(employe.role),
                          if (!employe.actif) t.employesInactif,
                          if (employe.id == acteur.id) t.employesVous,
                        ].join(' · '),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (modifiable) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  if (employe.actif)
                    OutlinedButton(
                      key: ValueKey('changer-role-${employe.nom}'),
                      onPressed: () => _changerRole(context, ref),
                      child: Text(t.employesChangerRole),
                    ),
                  OutlinedButton(
                    key: ValueKey('basculer-actif-${employe.nom}'),
                    onPressed: () => _basculerActif(context, ref),
                    child: Text(
                      employe.actif
                          ? t.employesDesactiver
                          : t.employesReactiver,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DialogueAjout extends ConsumerStatefulWidget {
  const _DialogueAjout({required this.acteur});

  final Utilisateur acteur;

  @override
  ConsumerState<_DialogueAjout> createState() => _DialogueAjoutState();
}

class _DialogueAjoutState extends ConsumerState<_DialogueAjout> {
  final _formulaire = GlobalKey<FormState>();
  final _nom = TextEditingController();
  final _pin = TextEditingController();
  final _confirmation = TextEditingController();
  late RoleUtilisateur _role;
  String? _erreur;
  bool _envoi = false;

  @override
  void initState() {
    super.initState();
    _role = RoleUtilisateur.vendeur;
  }

  @override
  void dispose() {
    for (final c in [_nom, _pin, _confirmation]) {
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
    final t = AppLocalizations.of(context);
    try {
      await ref
          .read(gestionEmployesProvider)
          .ajouter(
            acteur: widget.acteur,
            nom: _nom.text,
            pin: _pin.text,
            role: _role,
          );
      ref.invalidate(employesProvider);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        setState(() {
          _erreur = t.erreur(e);
          _envoi = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(t.employesAjouter),
      content: SizedBox(
        width: 420,
        child: Form(
          key: _formulaire,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  key: const ValueKey('ajout-nom'),
                  controller: _nom,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: InputDecoration(labelText: t.champNom),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? t.erreurChampObligatoire
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<RoleUtilisateur>(
                  key: const ValueKey('ajout-role'),
                  initialValue: _role,
                  decoration: InputDecoration(labelText: t.champRole),
                  items: [
                    for (final r in rolesAttribuables(widget.acteur.role))
                      DropdownMenuItem(value: r, child: Text(t.role(r))),
                  ],
                  onChanged: (r) => setState(() => _role = r ?? _role),
                ),
                const SizedBox(height: 16),
                ChampPin(
                  key: const ValueKey('ajout-pin'),
                  controller: _pin,
                  label: t.champPin,
                ),
                const SizedBox(height: 16),
                ChampPin(
                  key: const ValueKey('ajout-pin-confirmation'),
                  controller: _confirmation,
                  label: t.champPinConfirmation,
                  confirmeAvec: _pin,
                  onSubmitted: (_) => _valider(),
                ),
                if (_erreur != null) ...[
                  const SizedBox(height: 12),
                  Text(
                    _erreur!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.boutonAnnuler),
        ),
        FilledButton(
          key: const ValueKey('ajout-valider'),
          onPressed: _envoi ? null : _valider,
          child: Text(t.boutonEnregistrer),
        ),
      ],
    );
  }
}
