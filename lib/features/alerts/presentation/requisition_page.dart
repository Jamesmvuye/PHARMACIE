import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/alerts/domain/requisition.dart';
import 'package:pharmagest/features/alerts/presentation/libelles_alertes.dart';
import 'package:pharmagest/features/alerts/presentation/marquage.dart';
import 'package:pharmagest/features/alerts/presentation/providers.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/sales/data/impression.dart';
import 'package:pharmagest/features/sales/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Liste de réquisition : produits en stock bas, quantités ajustables,
/// puis partage WhatsApp, copie ou impression (imprimante de reçus).
class RequisitionPage extends ConsumerWidget {
  const RequisitionPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final lignes = ref.watch(requisitionProvider);
    return lignes.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(t.erreur(e))),
      data: (l) => _Editeur(initiales: l),
    );
  }
}

class _Editeur extends ConsumerStatefulWidget {
  const _Editeur({required this.initiales});
  final List<LigneRequisition> initiales;

  @override
  ConsumerState<_Editeur> createState() => _EditeurState();
}

class _EditeurState extends ConsumerState<_Editeur> {
  late List<LigneRequisition> _lignes = List.of(widget.initiales);
  String _pharmacie = 'PharmaGest';
  final DateTime _date = DateTime.now();

  @override
  void initState() {
    super.initState();
    ref.read(appDatabaseProvider).parametresDao.obtenir().then((p) {
      if (mounted && p != null) setState(() => _pharmacie = p.nomPharmacie);
    });
  }

  @override
  void didUpdateWidget(_Editeur ancien) {
    super.didUpdateWidget(ancien);
    if (ancien.initiales != widget.initiales) {
      _lignes = List.of(widget.initiales);
    }
  }

  void _modifier(int i, LigneRequisition l) => setState(() => _lignes[i] = l);

  String _texte(AppLocalizations t) => texteRequisition(
    pharmacie: _pharmacie,
    date: _date,
    lignes: _lignes,
    libelles: t.libellesRequisition,
  );

  void _message(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _whatsapp() async {
    final t = AppLocalizations.of(context);
    final ok = await ref.read(ouvrirLienProvider)(lienWhatsApp(_texte(t)));
    if (!ok && mounted) _message(t.requisitionWhatsappEchec);
  }

  Future<void> _copier() async {
    final t = AppLocalizations.of(context);
    await Clipboard.setData(ClipboardData(text: _texte(t)));
    if (mounted) _message(t.requisitionCopiee);
  }

  Future<void> _imprimer() async {
    final t = AppLocalizations.of(context);
    final service = ref.read(impressionServiceProvider);
    try {
      final config = await service.config();
      if (!config.configuree) {
        _message(t.requisitionPasImprimante);
        return;
      }
      await service.imprimer(
        ticketRequisition(
          pharmacie: _pharmacie,
          date: _date,
          lignes: _lignes,
          libelles: t.libellesRequisition,
          largeur: config.largeur,
        ),
        avec: config,
      );
      if (mounted) _message(t.recuImprime);
    } on ImpressionException catch (e) {
      if (mounted) _message(t.recuEchec('$e'));
    } catch (e) {
      if (mounted) _message(t.recuEchec('$e'));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final nombre = _lignes.where((l) => l.incluse).length;
    final actions = Wrap(
      spacing: 12,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          key: const ValueKey('requisition-whatsapp'),
          onPressed: nombre == 0 ? null : _whatsapp,
          icon: const Icon(Icons.share),
          label: Text(t.requisitionWhatsapp),
        ),
        OutlinedButton.icon(
          key: const ValueKey('requisition-imprimer'),
          onPressed: nombre == 0 ? null : _imprimer,
          icon: const Icon(Icons.print),
          label: Text(t.requisitionImprimer),
        ),
        OutlinedButton.icon(
          key: const ValueKey('requisition-copier'),
          onPressed: nombre == 0 ? null : _copier,
          icon: const Icon(Icons.copy),
          label: Text(t.requisitionCopier),
        ),
      ],
    );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 860),
        child: ListView(
          key: const ValueKey('requisition-liste'),
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.go('/alerts?onglet=stock'),
                icon: const Icon(Icons.arrow_back),
                label: Text(t.menuAlerts),
              ),
            ),
            Text(t.requisitionTitre, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(t.requisitionAide),
            const SizedBox(height: 12),
            if (_lignes.isEmpty)
              Text(t.requisitionVide, key: const ValueKey('requisition-vide'))
            else ...[
              for (var i = 0; i < _lignes.length; i++)
                _Ligne(ligne: _lignes[i], onChange: (l) => _modifier(i, l)),
              const SizedBox(height: 16),
              Text(
                t.requisitionTotal(nombre),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              actions,
              const SizedBox(height: 24),
              Text(t.requisitionApercu, style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F6F4),
                  border: Border.all(color: const Color(0xFFBDBDBD)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SelectableText(
                  _texte(t),
                  key: const ValueKey('requisition-texte'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _Ligne extends StatelessWidget {
  const _Ligne({required this.ligne, required this.onChange});
  final LigneRequisition ligne;
  final ValueChanged<LigneRequisition> onChange;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = ligne.produit;
    final id = p.id;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 8, 4),
        child: Row(
          children: [
            Checkbox(
              key: ValueKey('requisition-inclure-$id'),
              value: ligne.incluse,
              onChanged: (v) => onChange(ligne.copie(incluse: v ?? false)),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.designation,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    [
                      t.requisitionStock(t.quantite(ligne.stockUnites, p)),
                      if (ligne.fournisseur != null)
                        t.requisitionFournisseur(ligne.fournisseur!),
                    ].join(' · '),
                    style: TextStyle(
                      color: ligne.stockUnites <= 0 ? orangeStockBas : null,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              key: ValueKey('requisition-moins-$id'),
              onPressed: ligne.incluse && ligne.quantite > 1
                  ? () => onChange(ligne.copie(quantite: ligne.quantite - 1))
                  : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            SizedBox(
              width: 110,
              child: Text(
                t.quantiteCommande(ligne.quantite, p),
                key: ValueKey('requisition-quantite-$id'),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: ligne.incluse ? null : Colors.black54,
                ),
              ),
            ),
            IconButton(
              key: ValueKey('requisition-plus-$id'),
              onPressed: ligne.incluse
                  ? () => onChange(ligne.copie(quantite: ligne.quantite + 1))
                  : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
      ),
    );
  }
}
