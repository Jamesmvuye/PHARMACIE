import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/products/data/catalogue_service.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/products/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

final _comptesProvider = FutureProvider.autoDispose<Map<String, int>>(
  (ref) => ref.watch(catalogueServiceProvider).nombreProduitsParCategorie(),
);

/// Gestion des catégories : ajouter, renommer, supprimer.
class CategoriesPage extends ConsumerWidget {
  const CategoriesPage({super.key});

  Future<void> _executer(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function(CatalogueService s) action,
  ) async {
    final t = AppLocalizations.of(context);
    try {
      await action(ref.read(catalogueServiceProvider));
    } on ProduitInvalideException catch (e) {
      if (context.mounted) _message(context, t.motifProduit(e.motif));
    } catch (e) {
      if (context.mounted) _message(context, t.erreur(e));
    }
    rafraichirCatalogue(ref);
    ref.invalidate(_comptesProvider);
  }

  static void _message(BuildContext context, String texte) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texte)));

  Future<String?> _demanderNom(
    BuildContext context, {
    required String titre,
    String initial = '',
  }) {
    final t = AppLocalizations.of(context);
    final controleur = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titre),
        content: TextField(
          key: const ValueKey('categorie-nom'),
          controller: controleur,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(labelText: t.categoriesNom),
          onSubmitted: (v) => Navigator.of(ctx).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.boutonAnnuler),
          ),
          FilledButton(
            key: const ValueKey('categorie-valider'),
            onPressed: () => Navigator.of(ctx).pop(controleur.text),
            child: Text(t.boutonEnregistrer),
          ),
        ],
      ),
    ).whenComplete(controleur.dispose);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final categories = ref.watch(categoriesProvider);
    final comptes = ref.watch(_comptesProvider).value ?? const {};
    final peutSupprimer = ref
        .watch(authControllerProvider)
        .peut(Permission.supprimer);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => context.go('/products'),
            icon: const Icon(Icons.arrow_back),
            label: Text(t.retourProduits),
          ),
        ),
        FilledButton.icon(
          key: const ValueKey('bouton-ajouter-categorie'),
          onPressed: () async {
            final nom = await _demanderNom(context, titre: t.categoriesAjouter);
            if (nom == null || !context.mounted) return;
            await _executer(context, ref, (s) => s.ajouterCategorie(nom));
          },
          icon: const Icon(Icons.add),
          label: Text(t.categoriesAjouter),
        ),
        const SizedBox(height: 16),
        ...categories.when(
          loading: () => [const Center(child: CircularProgressIndicator())],
          error: (e, _) => [Text(t.erreur(e))],
          data: (liste) => liste.isEmpty
              ? [Text(t.categoriesAucune)]
              : [
                  for (final c in liste)
                    _CarteCategorie(
                      categorie: c,
                      nombre: comptes[c.id] ?? 0,
                      onRenommer: () async {
                        final nom = await _demanderNom(
                          context,
                          titre: t.categoriesRenommer,
                          initial: c.nom,
                        );
                        if (nom == null || !context.mounted) return;
                        await _executer(
                          context,
                          ref,
                          (s) => s.renommerCategorie(c.id, nom),
                        );
                      },
                      onSupprimer: !peutSupprimer
                          ? null
                          : () async {
                              final ok = await showDialog<bool>(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  content: Text(
                                    t.categoriesConfirmerSuppression(c.nom),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.of(ctx).pop(false),
                                      child: Text(t.boutonAnnuler),
                                    ),
                                    FilledButton(
                                      onPressed: () =>
                                          Navigator.of(ctx).pop(true),
                                      child: Text(t.categoriesSupprimer),
                                    ),
                                  ],
                                ),
                              );
                              if (ok != true || !context.mounted) return;
                              await _executer(
                                context,
                                ref,
                                (s) => s.supprimerCategorie(c.id),
                              );
                            },
                    ),
                ],
        ),
      ],
    );
  }
}

class _CarteCategorie extends StatelessWidget {
  const _CarteCategorie({
    required this.categorie,
    required this.nombre,
    required this.onRenommer,
    required this.onSupprimer,
  });

  final Categorie categorie;
  final int nombre;
  final VoidCallback onRenommer;
  final VoidCallback? onSupprimer;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Card(
      key: ValueKey('categorie-${categorie.nom}'),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.folder_outlined, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    categorie.nom,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(t.produitsNombre(nombre)),
                ],
              ),
            ),
            Wrap(
              spacing: 8,
              children: [
                OutlinedButton(
                  onPressed: onRenommer,
                  child: Text(t.categoriesRenommer),
                ),
                if (onSupprimer != null)
                  OutlinedButton(
                    onPressed: onSupprimer,
                    child: Text(t.categoriesSupprimer),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
