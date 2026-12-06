import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/purchases/data/historique_service.dart';
import 'package:pharmagest/features/purchases/presentation/libelles_achats.dart';
import 'package:pharmagest/features/purchases/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Largeur de contenu à partir de laquelle on affiche un tableau.
const double _largeurTableau = 900;

const Color _bleuVente = Color(0xFF0D47A1);

/// Module Achats : historique des mouvements (achats / ventes) et accès à
/// la saisie d'un nouvel achat.
class PurchasesPage extends ConsumerStatefulWidget {
  const PurchasesPage({super.key});

  @override
  ConsumerState<PurchasesPage> createState() => _PurchasesPageState();
}

class _PurchasesPageState extends ConsumerState<PurchasesPage> {
  FiltreMouvements _filtre = FiltreMouvements.achats;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final mouvements = ref.watch(historiqueProvider(_filtre));

    return LayoutBuilder(
      builder: (context, contraintes) {
        final large = contraintes.maxWidth >= _largeurTableau;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Wrap(
                spacing: 16,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  FilledButton.icon(
                    key: const ValueKey('bouton-nouvel-achat'),
                    onPressed: () => context.go('/purchases/nouveau'),
                    icon: const Icon(Icons.add_shopping_cart),
                    label: Text(t.achatNouveau),
                  ),
                  // Filtre en haut : Achat / Vente / Tous.
                  SegmentedButton<FiltreMouvements>(
                    key: const ValueKey('filtre-mouvements'),
                    segments: [
                      ButtonSegment(
                        value: FiltreMouvements.achats,
                        label: Text(t.filtreAchat),
                      ),
                      ButtonSegment(
                        value: FiltreMouvements.ventes,
                        label: Text(t.filtreVente),
                      ),
                      ButtonSegment(
                        value: FiltreMouvements.tous,
                        label: Text(t.filtreTous),
                      ),
                    ],
                    selected: {_filtre},
                    onSelectionChanged: (s) =>
                        setState(() => _filtre = s.first),
                  ),
                ],
              ),
            ),
            Expanded(
              child: mouvements.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (e, _) => Center(child: Text(t.erreur(e))),
                data: (liste) {
                  if (liste.isEmpty) {
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          t.historiqueVide,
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
                        child: Text(t.historiqueNombre(liste.length)),
                      ),
                      if (large) const _EnteteTableau(),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemCount: liste.length,
                          itemBuilder: (context, i) => large
                              ? _LigneTableau(m: liste[i])
                              : _CarteMouvement(m: liste[i]),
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

// Catégorie, Vendeur, Fournisseur, Date, Désignation, Prix, Quantité totale,
// Commentaire, Date d'expiration.
const _flex = [2, 2, 2, 2, 4, 2, 3, 3, 2];

class _EnteteTableau extends StatelessWidget {
  const _EnteteTableau();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final titres = [
      t.colCategorie,
      t.colVendeur,
      t.colFournisseur,
      t.colDate,
      t.colDesignation,
      t.colPrixLigne,
      t.colQuantiteTotale,
      t.colCommentaire,
      t.colDateExpiration,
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

/// Pastille « Achat » (vert) / « Vente » (bleu) / « Vente annulée ».
class _Type extends StatelessWidget {
  const _Type({required this.m});
  final Mouvement m;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final achat = m.type == TypeMouvement.achat;
    final couleur = achat ? Theme.of(context).colorScheme.primary : _bleuVente;
    final texte = achat
        ? t.filtreAchat
        : (m.venteAnnulee ? t.venteAnnulee : t.filtreVente);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(color: couleur),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        texte,
        style: TextStyle(
          color: couleur,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          decoration: m.venteAnnulee ? TextDecoration.lineThrough : null,
        ),
      ),
    );
  }
}

String? _commentaire(AppLocalizations t, Mouvement m) =>
    m.type == TypeMouvement.vente
    ? [m.numeroVente, m.commentaire].whereType<String>().join(' · ')
    : m.commentaire;

class _LigneTableau extends StatelessWidget {
  const _LigneTableau({required this.m});
  final Mouvement m;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final cellules = <Widget>[
      Text(m.categorie ?? '—'),
      Text(m.utilisateur ?? '—'),
      Text(m.fournisseur ?? '—'),
      Text(formaterDateHeure(m.date)),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            m.produit.designation,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          _Type(m: m),
        ],
      ),
      Text(formaterMontant(m.montant, m.devise)),
      Text(t.quantite(m.quantiteUnites, m.produit)),
      Text(_commentaire(t, m) ?? '—'),
      Text(formaterDate(m.dateExpiration)),
    ];
    return InkWell(
      key: ValueKey('mouvement-${m.id}'),
      onTap: () => context.go('/purchases/lots/${m.lotId}'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: const BoxDecoration(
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

class _CarteMouvement extends StatelessWidget {
  const _CarteMouvement({required this.m});
  final Mouvement m;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lignes = [
      '${t.colQuantiteTotale} : ${t.quantite(m.quantiteUnites, m.produit)}',
      '${t.colPrixLigne} : ${formaterMontant(m.montant, m.devise)}',
      '${t.colDate} : ${formaterDateHeure(m.date)}',
      '${t.colDateExpiration} : ${formaterDate(m.dateExpiration)}',
      if (m.categorie != null) '${t.colCategorie} : ${m.categorie}',
      if (m.utilisateur != null) '${t.colVendeur} : ${m.utilisateur}',
      if (m.fournisseur != null) '${t.colFournisseur} : ${m.fournisseur}',
      if (_commentaire(t, m) case final c? when c.isNotEmpty)
        '${t.colCommentaire} : $c',
    ];
    return Card(
      key: ValueKey('mouvement-${m.id}'),
      child: InkWell(
        onTap: () => context.go('/purchases/lots/${m.lotId}'),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      m.produit.designation,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  _Type(m: m),
                ],
              ),
              const SizedBox(height: 6),
              for (final l in lignes) Text(l),
            ],
          ),
        ),
      ),
    );
  }
}
