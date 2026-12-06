import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/dates.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/inventory/data/inventaire_service.dart';
import 'package:pharmagest/features/inventory/presentation/providers.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/sales/presentation/libelles_ventes.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

const double _largeurTableau = 900;

String _heure(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

/// Inventaire journalier : tout ce qui a été vendu le jour choisi, avec la
/// DÉSIGNATION (jamais le code ni la référence), et les totaux par mode de
/// paiement et par monnaie.
class InventaireJournalierVue extends ConsumerStatefulWidget {
  const InventaireJournalierVue({super.key});

  @override
  ConsumerState<InventaireJournalierVue> createState() =>
      _InventaireJournalierVueState();
}

class _InventaireJournalierVueState
    extends ConsumerState<InventaireJournalierVue> {
  DateTime _jour = debutDuJour(DateTime.now());

  void _decaler(int jours) => setState(
    () => _jour = DateTime(_jour.year, _jour.month, _jour.day + jours),
  );

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final aujourdhui = debutDuJour(DateTime.now());
    final donnees = ref.watch(inventaireJournalierProvider(_jour));

    final selecteur = Wrap(
      spacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        IconButton(
          key: const ValueKey('journalier-precedent'),
          tooltip: t.jourPrecedent,
          onPressed: () => _decaler(-1),
          icon: const Icon(Icons.chevron_left, size: 32),
        ),
        OutlinedButton.icon(
          key: const ValueKey('journalier-date'),
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _jour,
              firstDate: DateTime(2020),
              lastDate: aujourdhui,
            );
            if (d != null) setState(() => _jour = debutDuJour(d));
          },
          icon: const Icon(Icons.calendar_today),
          label: Text(formaterDate(_jour)),
        ),
        IconButton(
          key: const ValueKey('journalier-suivant'),
          tooltip: t.jourSuivant,
          onPressed: _jour.isBefore(aujourdhui) ? () => _decaler(1) : null,
          icon: const Icon(Icons.chevron_right, size: 32),
        ),
        if (_jour != aujourdhui)
          TextButton(
            onPressed: () => setState(() => _jour = aujourdhui),
            child: Text(t.aujourdhui),
          ),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        final large = c.maxWidth >= _largeurTableau;
        return ListView(
          key: const ValueKey('journalier-liste'),
          padding: const EdgeInsets.all(16),
          children: [
            selecteur,
            const SizedBox(height: 8),
            ...donnees.when(
              loading: () => [const Center(child: CircularProgressIndicator())],
              error: (e, _) => [Text(t.erreur(e))],
              data: (inv) => [
                _Totaux(inventaire: inv),
                const SizedBox(height: 16),
                Text(
                  t.journalierDetail(inv.lignes.length),
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (inv.lignes.isEmpty)
                  Text(t.journalierAucuneVente)
                else if (large) ...[
                  const _Entete(),
                  for (var i = 0; i < inv.lignes.length; i++)
                    _LigneTableau(index: i, ligne: inv.lignes[i]),
                ] else
                  for (var i = 0; i < inv.lignes.length; i++)
                    _Carte(index: i, ligne: inv.lignes[i]),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _Totaux extends StatelessWidget {
  const _Totaux({required this.inventaire});
  final InventaireJournalier inventaire;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final parMode = inventaire.totauxParMode;
    final parDevise = inventaire.totauxParDevise;
    TextStyle gras = const TextStyle(fontWeight: FontWeight.w800);

    Widget cellule(String texte, {Key? key, bool fort = false}) => Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      child: Text(texte, key: key, style: fort ? gras : null),
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.journalierResume(
                inventaire.nombreVentes,
                inventaire.nombreAnnulees,
              ),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Table(
              defaultColumnWidth: const IntrinsicColumnWidth(),
              border: TableBorder.all(color: const Color(0xFFBDBDBD)),
              children: [
                TableRow(
                  decoration: const BoxDecoration(color: Color(0xFFF3F6F4)),
                  children: [
                    cellule(t.colModePaiement, fort: true),
                    for (final d in Devise.values)
                      cellule(d == Devise.usd ? 'USD' : 'CDF', fort: true),
                  ],
                ),
                for (final m in ModePaiement.values)
                  TableRow(
                    children: [
                      cellule(t.modePaiement(m)),
                      for (final d in Devise.values)
                        cellule(
                          formaterMontant(parMode[m]?[d] ?? 0, d),
                          key: ValueKey('journalier-total-${m.code}-${d.code}'),
                        ),
                    ],
                  ),
                TableRow(
                  decoration: const BoxDecoration(color: Color(0xFFF3F6F4)),
                  children: [
                    cellule(t.journalierTotal, fort: true),
                    for (final d in Devise.values)
                      cellule(
                        formaterMontant(parDevise[d] ?? 0, d),
                        key: ValueKey('journalier-total-${d.code}'),
                        fort: true,
                      ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(t.journalierNoteMonnaies),
          ],
        ),
      ),
    );
  }
}

const _flex = [2, 6, 3, 3, 3, 3, 3];

class _Entete extends StatelessWidget {
  const _Entete();

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final titres = [
      t.colHeure,
      t.colDesignation,
      t.colQuantite,
      t.colPrixUnitaire,
      t.colTotal,
      t.colVendeur,
      t.colModePaiement,
    ];
    return Container(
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

TextStyle? _styleAnnulee(LigneVendue l) => l.annulee
    ? const TextStyle(
        decoration: TextDecoration.lineThrough,
        color: Colors.black54,
      )
    : null;

String _quantite(AppLocalizations t, LigneVendue l) =>
    '${l.quantite} ${t.uniteRecu(l.mode, l.produit, l.quantite)}';

class _LigneTableau extends StatelessWidget {
  const _LigneTableau({required this.index, required this.ligne});
  final int index;
  final LigneVendue ligne;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final l = ligne;
    final style = _styleAnnulee(l);
    final cellules = [
      Text(_heure(l.vente.date), style: style),
      Text(
        l.annulee
            ? '${l.produit.designation} — ${t.venteAnnulee}'
            : l.produit.designation,
        style: (style ?? const TextStyle()).copyWith(
          fontWeight: FontWeight.w700,
        ),
      ),
      Text(_quantite(t, l), style: style),
      Text(formaterMontant(l.prixUnitaire, l.vente.devise), style: style),
      Text(formaterMontant(l.total, l.vente.devise), style: style),
      Text(l.vendeur ?? '—', style: style),
      Text(t.modePaiement(l.vente.modePaiement), style: style),
    ];
    return InkWell(
      key: ValueKey('journalier-ligne-$index'),
      onTap: () => context.go('/sales/ventes/${l.vente.id}'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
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

class _Carte extends StatelessWidget {
  const _Carte({required this.index, required this.ligne});
  final int index;
  final LigneVendue ligne;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final l = ligne;
    final style = _styleAnnulee(l);
    return Card(
      child: ListTile(
        key: ValueKey('journalier-ligne-$index'),
        onTap: () => context.go('/sales/ventes/${l.vente.id}'),
        title: Text(
          l.produit.designation,
          style: (style ?? const TextStyle()).copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          [
            '${_quantite(t, l)} × ${formaterMontant(l.prixUnitaire, l.vente.devise)}',
            _heure(l.vente.date),
            ?l.vendeur,
            t.modePaiement(l.vente.modePaiement),
            if (l.annulee) t.venteAnnulee,
          ].join(' · '),
          style: style,
        ),
        trailing: Text(
          formaterMontant(l.total, l.vente.devise),
          style: (style ?? const TextStyle()).copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
