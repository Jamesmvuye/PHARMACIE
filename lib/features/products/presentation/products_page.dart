import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/features/alerts/presentation/marquage.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/products/data/catalogue_service.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/products/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Largeur de contenu à partir de laquelle on affiche un tableau.
const double _largeurTableau = 760;

/// Liste des produits : recherche rapide par désignation, filtre catégorie.
class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key});

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final _recherche = TextEditingController();
  Timer? _delai;
  String _texte = '';
  String? _categorieId;
  int _limite = taillePageListe;

  /// Dernière liste reçue : reste affichée pendant le chargement de la
  /// page suivante (pas de clignotement, la position est conservée).
  List<LigneCatalogue>? _derniere;

  void _filtrer(VoidCallback changement) => setState(() {
    changement();
    _limite = taillePageListe;
    _derniere = null;
  });

  bool _pageEnCours = false;

  /// Appelé quand la fin de la liste devient visible (une page à la fois).
  void _pageSuivante() {
    if (_pageEnCours) return;
    _pageEnCours = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _limite += taillePageListe);
    });
  }

  @override
  void dispose() {
    _delai?.cancel();
    _recherche.dispose();
    super.dispose();
  }

  void _surSaisie(String v) {
    _delai?.cancel();
    _delai = Timer(const Duration(milliseconds: 250), () {
      if (mounted) _filtrer(() => _texte = v);
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final filtre = (
      recherche: _texte,
      categorieId: _categorieId,
      limite: _limite,
    );
    var lignes = ref.watch(catalogueProvider(filtre));
    if (lignes.hasValue) {
      _derniere = lignes.value;
      _pageEnCours = false;
    } else if (lignes.isLoading && _derniere != null) {
      lignes = AsyncData(_derniere!);
    }
    final categories = ref.watch(categoriesProvider).value ?? const [];

    final champRecherche = TextField(
      key: const ValueKey('recherche-produit'),
      controller: _recherche,
      onChanged: _surSaisie,
      decoration: InputDecoration(
        hintText: t.produitsRecherche,
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _recherche.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _recherche.clear();
                  _delai?.cancel();
                  _filtrer(() => _texte = '');
                },
              ),
      ),
    );
    final filtreCategorie = DropdownButtonFormField<String?>(
      key: ValueKey('filtre-categorie-$_categorieId'),
      initialValue: _categorieId,
      isExpanded: true,
      decoration: InputDecoration(labelText: t.colCategorie),
      items: [
        DropdownMenuItem(value: null, child: Text(t.produitsToutesCategories)),
        for (final c in categories)
          DropdownMenuItem(value: c.id, child: Text(c.nom)),
      ],
      onChanged: (id) => _filtrer(() => _categorieId = id),
    );

    return LayoutBuilder(
      builder: (context, contraintes) {
        final large = contraintes.maxWidth >= _largeurTableau;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  FilledButton.icon(
                    key: const ValueKey('bouton-nouveau-produit'),
                    onPressed: () => context.go('/products/nouveau'),
                    icon: const Icon(Icons.add),
                    label: Text(t.produitsNouveau),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('bouton-categories'),
                    onPressed: () => context.go('/products/categories'),
                    icon: const Icon(Icons.category_outlined),
                    label: Text(t.produitsCategories),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('bouton-importer'),
                    onPressed: () => context.go('/products/import'),
                    icon: const Icon(Icons.upload_file),
                    label: Text(t.produitsImporter),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: large
                  ? Row(
                      children: [
                        Expanded(child: champRecherche),
                        const SizedBox(width: 12),
                        SizedBox(width: 280, child: filtreCategorie),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        champRecherche,
                        const SizedBox(height: 12),
                        filtreCategorie,
                      ],
                    ),
            ),
            Expanded(
              child: lignes.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text(t.erreur(e))),
                data: (tout) {
                  final plus = tout.length > _limite;
                  final liste = plus ? tout.sublist(0, _limite) : tout;
                  if (liste.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          _texte.isEmpty && _categorieId == null
                              ? t.produitsAucun
                              : t.produitsAucunResultat(_texte),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          plus
                              ? t.produitsNombrePlus(liste.length)
                              : t.produitsNombre(liste.length),
                        ),
                      ),
                      if (large) const _EnteteTableau(),
                      Expanded(
                        child: ListView.builder(
                          key: const ValueKey('liste-produits'),
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: liste.length + (plus ? 1 : 0),
                          itemBuilder: (context, i) {
                            if (i == liste.length) {
                              // Fin visible : on charge la page suivante.
                              _pageSuivante();
                              return const Padding(
                                key: ValueKey('chargement-page'),
                                padding: EdgeInsets.all(16),
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            }
                            return large
                                ? _LigneTableau(ligne: liste[i])
                                : _CarteProduit(ligne: liste[i]);
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

// Proportions des colonnes du tableau.
const _flex = [2, 4, 2, 3, 3, 2];

class _EnteteTableau extends StatelessWidget {
  const _EnteteTableau();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final titres = [
      t.colCategorie,
      t.colDesignation,
      t.colFormeDosage,
      t.colStock,
      t.colPrix,
      t.colExpiration,
    ];
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      color: Theme.of(context).colorScheme.primary,
      child: Row(
        children: [
          for (var i = 0; i < titres.length; i++)
            Expanded(
              flex: _flex[i],
              child: Text(
                titres[i],
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Ligne marquée : bordure rouge si un lot expire dans 3 mois ou moins
/// (ou est expiré), fond rouge s'il reste du stock périmé.
BoxDecoration? decorationAlerte(LigneCatalogue l) {
  if (!l.expireBientot && !l.aDesPerimes) return null;
  return BoxDecoration(
    color: l.aDesPerimes ? fondPerime : null,
    border: Border.all(color: rougeAlerte, width: 2),
    borderRadius: BorderRadius.circular(6),
  );
}

/// Couleur de la prochaine expiration : rouge si 3 mois ou moins.
Color? _couleurExpiration(LigneCatalogue l) =>
    l.expireBientot ? rougeAlerte : null;

/// Style de la colonne Stock : orange si stock ≤ seuil.
TextStyle? _styleStock(LigneCatalogue l) => l.stockBas
    ? const TextStyle(color: orangeStockBas, fontWeight: FontWeight.w800)
    : null;

String _formeDosage(LigneCatalogue l) =>
    [l.produit.forme, l.produit.dosage].whereType<String>().join(' ');

class _LigneTableau extends StatelessWidget {
  const _LigneTableau({required this.ligne});

  final LigneCatalogue ligne;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = ligne.produit;
    final cellules = <Widget>[
      Text(ligne.categorie ?? '—'),
      Text(p.designation, style: const TextStyle(fontWeight: FontWeight.w700)),
      Text(_formeDosage(ligne)),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            t.quantite(ligne.stockUnites, p),
            key: ValueKey('stock-${p.id}'),
            style: _styleStock(ligne),
          ),
          if (ligne.aDesPerimes)
            Text(
              t.produitPerimesBloques(t.quantite(ligne.unitesPerimees, p)),
              style: const TextStyle(
                color: rougeAlerte,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
      Text(t.prixDeVente(p).join('\n').ifEmpty('—')),
      Text(
        ligne.prochaineExpiration == null
            ? '—'
            : formaterDate(ligne.prochaineExpiration!),
        style: TextStyle(
          color: _couleurExpiration(ligne),
          fontWeight: ligne.expireBientot ? FontWeight.w700 : null,
        ),
      ),
    ];
    final alerte = decorationAlerte(ligne);
    return InkWell(
      key: ValueKey('produit-${p.id}'),
      onTap: () => context.go('/products/${p.id}'),
      child: Container(
        key: ValueKey('ligne-produit-${p.id}'),
        margin: alerte == null ? null : const EdgeInsets.symmetric(vertical: 2),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration:
            alerte ??
            const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFBDBDBD))),
            ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < cellules.length; i++)
              Expanded(
                flex: _flex[i],
                child: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: cellules[i],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CarteProduit extends StatelessWidget {
  const _CarteProduit({required this.ligne});

  final LigneCatalogue ligne;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final p = ligne.produit;
    final alerte = decorationAlerte(ligne);
    final sousTitre = [
      ligne.categorie,
      _formeDosage(ligne),
    ].where((s) => s != null && s.isNotEmpty).join(' · ');
    final prix = t.prixDeVente(p);

    return Card(
      key: ValueKey('produit-${p.id}'),
      color: ligne.aDesPerimes ? fondPerime : null,
      shape: alerte == null
          ? null
          : RoundedRectangleBorder(
              side: const BorderSide(color: rougeAlerte, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
      child: InkWell(
        onTap: () => context.go('/products/${p.id}'),
        child: Padding(
          key: ValueKey('ligne-produit-${p.id}'),
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // La DÉSIGNATION est toujours le titre (jamais la référence).
              Text(p.designation, style: theme.textTheme.titleMedium),
              if (sousTitre.isNotEmpty) Text(sousTitre),
              const SizedBox(height: 6),
              Text(
                '${t.colStock} : ${t.quantite(ligne.stockUnites, p)}',
                key: ValueKey('stock-${p.id}'),
                style:
                    _styleStock(ligne) ??
                    const TextStyle(fontWeight: FontWeight.w600),
              ),
              if (ligne.aDesPerimes)
                Text(
                  t.produitPerimesBloques(t.quantite(ligne.unitesPerimees, p)),
                  style: const TextStyle(
                    color: rougeAlerte,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              if (prix.isNotEmpty) Text('${t.colPrix} : ${prix.join(' · ')}'),
              if (ligne.prochaineExpiration != null)
                Text(
                  '${t.colExpiration} : '
                  '${formaterDate(ligne.prochaineExpiration!)}',
                  style: TextStyle(
                    color: _couleurExpiration(ligne),
                    fontWeight: ligne.expireBientot ? FontWeight.w700 : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

extension on String {
  String ifEmpty(String remplacement) => isEmpty ? remplacement : this;
}
