import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/purchases/presentation/libelles_achats.dart';
import 'package:pharmagest/features/sales/data/dettes_service.dart';
import 'package:pharmagest/features/sales/domain/paiement_mobile.dart';
import 'package:pharmagest/features/sales/presentation/dettes_page.dart';
import 'package:pharmagest/features/sales/presentation/libelles_ventes.dart';
import 'package:pharmagest/features/sales/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Historique d'un client : dettes, remboursements (partiels permis).
class DetteClientPage extends ConsumerWidget {
  const DetteClientPage({super.key, required this.clientId});

  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final historique = ref.watch(historiqueClientProvider(clientId));
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          key: const ValueKey('dette-client-liste'),
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.go('/sales/dettes'),
                icon: const Icon(Icons.arrow_back),
                label: Text(t.dettesTitre),
              ),
            ),
            ...historique.when(
              loading: () => [const Center(child: CircularProgressIndicator())],
              error: (e, _) => [Text(t.erreur(e))],
              data: (h) => h == null
                  ? [Text(t.clientIntrouvable)]
                  : _contenu(context, ref, h),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _contenu(
    BuildContext context,
    WidgetRef ref,
    HistoriqueClient h,
  ) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reste = h.resteParDevise;
    final doit = reste.values.any((v) => v > 0);
    return [
      Text(h.client.nom, style: theme.textTheme.headlineSmall),
      if (h.client.telephone != null) Text(h.client.telephone!),
      const SizedBox(height: 12),
      Text(
        doit ? t.detteResteDu(resteDu(reste)) : t.detteRienDu,
        key: const ValueKey('dette-reste'),
        style: theme.textTheme.titleLarge?.copyWith(
          color: doit ? theme.colorScheme.error : null,
          fontWeight: FontWeight.w800,
        ),
      ),
      if (doit) ...[
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: FilledButton.icon(
            key: const ValueKey('bouton-rembourser'),
            onPressed: () => _rembourser(context, ref, reste),
            icon: const Icon(Icons.payments_outlined),
            label: Text(t.detteRembourser),
          ),
        ),
      ],
      const SizedBox(height: 24),
      Text(t.detteListe, style: theme.textTheme.titleMedium),
      for (final d in h.dettes)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(
            '${d.vente?.numero ?? '—'} — '
            '${formaterMontant(d.dette.montant, d.dette.devise)}',
          ),
          subtitle: Text(
            [
              formaterDateHeure(d.dette.createdAt),
              t.detteStatut(d.dette.statut.code),
              if (d.dette.montantPaye > 0)
                t.dettePaye(
                  formaterMontant(d.dette.montantPaye, d.dette.devise),
                ),
            ].join(' · '),
          ),
          trailing: d.dette.statut == StatutDette.enCours
              ? Text(
                  formaterMontant(d.reste, d.dette.devise),
                  style: TextStyle(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w700,
                  ),
                )
              : null,
          onTap: d.vente == null
              ? null
              : () => context.go('/sales/ventes/${d.vente!.id}'),
        ),
      const SizedBox(height: 24),
      Text(t.detteRemboursements, style: theme.textTheme.titleMedium),
      if (h.paiements.isEmpty) Text(t.detteAucunRemboursement),
      for (final p in h.paiements)
        ListTile(
          key: ValueKey('remboursement-${p.paiement.id}'),
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.check_circle_outline),
          title: Text(formaterMontant(p.paiement.montant, p.devise)),
          subtitle: Text(
            [
              formaterDateHeure(p.paiement.date),
              t.modePaiement(p.paiement.modePaiement),
              ?p.paiement.referencePaiement,
              ?p.numeroVente,
              ?p.encaissePar,
            ].join(' · '),
          ),
        ),
    ];
  }

  Future<void> _rembourser(
    BuildContext context,
    WidgetRef ref,
    Map<Devise, int> reste,
  ) async {
    final t = AppLocalizations.of(context);
    final messager = ScaffoldMessenger.of(context);
    final saisie = await showDialog<_Remboursement>(
      context: context,
      builder: (_) => _DialogueRemboursement(reste: reste),
    );
    if (saisie == null) return;
    try {
      final restant = await ref
          .read(dettesServiceProvider)
          .rembourser(
            clientId: clientId,
            montant: saisie.montant,
            devise: saisie.devise,
            mode: saisie.mode,
            reference: saisie.reference,
          );
      rafraichirVentes(ref);
      messager.showSnackBar(
        SnackBar(
          content: Text(
            t.detteRemboursementOk(formaterMontant(restant, saisie.devise)),
          ),
        ),
      );
    } on RemboursementInvalideException catch (e) {
      messager.showSnackBar(
        SnackBar(
          content: Text(
            t.detteMontantTropEleve(formaterMontant(e.resteDu, saisie.devise)),
          ),
        ),
      );
    } catch (e) {
      messager.showSnackBar(SnackBar(content: Text(t.erreur(e))));
    }
  }
}

typedef _Remboursement = ({
  int montant,
  Devise devise,
  ModePaiement mode,
  String? reference,
});

class _DialogueRemboursement extends StatefulWidget {
  const _DialogueRemboursement({required this.reste});
  final Map<Devise, int> reste;

  @override
  State<_DialogueRemboursement> createState() => _DialogueRemboursementState();
}

class _DialogueRemboursementState extends State<_DialogueRemboursement> {
  late Devise _devise = Devise.values.firstWhere(
    (d) => (widget.reste[d] ?? 0) > 0,
    orElse: () => Devise.usd,
  );
  ModePaiement _mode = ModePaiement.especes;
  final _montant = TextEditingController();
  final _reference = TextEditingController();
  String? _erreur;

  @override
  void dispose() {
    _montant.dispose();
    _reference.dispose();
    super.dispose();
  }

  int get _du => widget.reste[_devise] ?? 0;

  void _valider() {
    final t = AppLocalizations.of(context);
    final m = parserMontant(_montant.text);
    if (m == null || m <= 0) {
      setState(() => _erreur = t.detteMontantInvalide);
      return;
    }
    if (m > _du) {
      setState(
        () => _erreur = t.detteMontantTropEleve(formaterMontant(_du, _devise)),
      );
      return;
    }
    if (modesMobileMoney.contains(_mode) && _reference.text.trim().isEmpty) {
      setState(() => _erreur = t.caisseErreurReference);
      return;
    }
    Navigator.of(context).pop((
      montant: m,
      devise: _devise,
      mode: _mode,
      reference: modesMobileMoney.contains(_mode) ? _reference.text : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final devises = [
      for (final d in Devise.values)
        if ((widget.reste[d] ?? 0) > 0) d,
    ];
    return AlertDialog(
      title: Text(t.detteRembourser),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (devises.length > 1)
              SegmentedButton<Devise>(
                key: const ValueKey('remboursement-devise'),
                segments: [
                  for (final d in devises)
                    ButtonSegment(value: d, label: Text(d.code.toUpperCase())),
                ],
                selected: {_devise},
                onSelectionChanged: (s) => setState(() => _devise = s.first),
              ),
            const SizedBox(height: 8),
            Text(t.detteResteDu(formaterMontant(_du, _devise))),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('remboursement-montant'),
              controller: _montant,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: t.detteMontant,
                suffixText: _devise == Devise.usd ? '\$' : 'FC',
              ),
              onSubmitted: (_) => _valider(),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in ModePaiement.values)
                  if (m != ModePaiement.credit)
                    ChoiceChip(
                      key: ValueKey('remboursement-mode-${m.code}'),
                      label: Text(t.modePaiement(m)),
                      selected: _mode == m,
                      onSelected: (_) => setState(() => _mode = m),
                    ),
              ],
            ),
            if (modesMobileMoney.contains(_mode)) ...[
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('remboursement-reference'),
                controller: _reference,
                decoration: InputDecoration(labelText: t.paiementReference),
              ),
            ],
            if (_erreur != null) ...[
              const SizedBox(height: 12),
              Text(
                _erreur!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.boutonAnnuler),
        ),
        FilledButton(
          key: const ValueKey('remboursement-valider'),
          onPressed: _valider,
          child: Text(t.boutonValider),
        ),
      ],
    );
  }
}
