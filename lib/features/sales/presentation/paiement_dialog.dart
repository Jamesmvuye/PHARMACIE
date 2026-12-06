import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/sales/data/caisse_service.dart';
import 'package:pharmagest/features/sales/domain/paiement_mobile.dart';
import 'package:pharmagest/features/sales/presentation/libelles_ventes.dart';
import 'package:pharmagest/features/sales/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Encaissement : devise, mode de paiement, référence Mobile Money,
/// client (crédit), monnaie à rendre, ordonnance.
Future<Encaissement?> demanderEncaissement(
  BuildContext context, {
  required ({int usd, int cdf}) totaux,
  required bool ordonnance,
}) => showDialog<Encaissement>(
  context: context,
  builder: (_) => _PaiementDialog(totaux: totaux, ordonnance: ordonnance),
);

class _PaiementDialog extends ConsumerStatefulWidget {
  const _PaiementDialog({required this.totaux, required this.ordonnance});
  final ({int usd, int cdf}) totaux;
  final bool ordonnance;

  @override
  ConsumerState<_PaiementDialog> createState() => _PaiementDialogState();
}

class _PaiementDialogState extends ConsumerState<_PaiementDialog> {
  Devise _devise = Devise.usd;
  ModePaiement _mode = ModePaiement.especes;
  String? _clientId; // null = nouveau client
  final _reference = TextEditingController();
  final _recu = TextEditingController();
  final _nomClient = TextEditingController();
  final _telClient = TextEditingController();
  final _patient = TextEditingController();
  final _prescripteur = TextEditingController();
  String? _erreur;

  @override
  void dispose() {
    for (final c in [
      _reference,
      _recu,
      _nomClient,
      _telClient,
      _patient,
      _prescripteur,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int get _aPayer =>
      _devise == Devise.usd ? widget.totaux.usd : widget.totaux.cdf;

  void _valider(List<Client> clients) {
    final t = AppLocalizations.of(context);
    ClientCredit? client;
    if (_mode == ModePaiement.credit) {
      if (_clientId != null) {
        client = ClientExistant(clients.firstWhere((c) => c.id == _clientId));
      } else if (_nomClient.text.trim().isNotEmpty) {
        client = NouveauClient(
          nom: _nomClient.text.trim(),
          telephone: _telClient.text.trim(),
        );
      } else {
        setState(() => _erreur = t.caisseErreurClient);
        return;
      }
    }
    if (modesMobileMoney.contains(_mode) && _reference.text.trim().isEmpty) {
      setState(() => _erreur = t.caisseErreurReference);
      return;
    }
    Navigator.of(context).pop(
      Encaissement(
        mode: _mode,
        devise: _devise,
        reference: modesMobileMoney.contains(_mode) ? _reference.text : null,
        client: client,
        nomPatient: widget.ordonnance ? _patient.text : null,
        nomPrescripteur: widget.ordonnance ? _prescripteur.text : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final clients = ref.watch(clientsProvider).value ?? const <Client>[];
    final recu = parserMontant(_recu.text);
    final rendu = recu == null ? null : recu - _aPayer;
    const espace = SizedBox(height: 12);

    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.paiementTitre, style: theme.textTheme.titleLarge),
              espace,
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Montant à payer dans la devise choisie.
                      SegmentedButton<Devise>(
                        key: const ValueKey('paiement-devise'),
                        segments: [
                          ButtonSegment(
                            value: Devise.usd,
                            label: Text(
                              t.paiementEnUsd(
                                formaterMontant(widget.totaux.usd, Devise.usd),
                              ),
                            ),
                          ),
                          ButtonSegment(
                            value: Devise.cdf,
                            label: Text(
                              t.paiementEnCdf(
                                formaterMontant(widget.totaux.cdf, Devise.cdf),
                              ),
                            ),
                          ),
                        ],
                        selected: {_devise},
                        onSelectionChanged: (s) =>
                            setState(() => _devise = s.first),
                      ),
                      espace,
                      Text(
                        t.paiementAPayer(formaterMontant(_aPayer, _devise)),
                        key: const ValueKey('paiement-a-payer'),
                        style: theme.textTheme.headlineSmall,
                      ),
                      espace,
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final m in ModePaiement.values)
                            ChoiceChip(
                              key: ValueKey('paiement-mode-${m.code}'),
                              label: Text(t.modePaiement(m)),
                              selected: _mode == m,
                              onSelected: (_) => setState(() {
                                _mode = m;
                                _erreur = null;
                              }),
                            ),
                        ],
                      ),
                      espace,
                      if (_mode == ModePaiement.especes)
                        TextField(
                          key: const ValueKey('paiement-recu'),
                          controller: _recu,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: t.paiementMontantRecu,
                            suffixText: _devise == Devise.usd ? '\$' : 'FC',
                            helperText: rendu == null
                                ? null
                                : rendu >= 0
                                ? t.paiementARendre(
                                    formaterMontant(rendu, _devise),
                                  )
                                : t.paiementManque(
                                    formaterMontant(-rendu, _devise),
                                  ),
                          ),
                        ),
                      if (modesMobileMoney.contains(_mode))
                        TextField(
                          key: const ValueKey('paiement-reference'),
                          controller: _reference,
                          decoration: InputDecoration(
                            labelText: t.paiementReference,
                            helperText: t.paiementReferenceAide,
                          ),
                        ),
                      if (_mode == ModePaiement.credit) ...[
                        DropdownButtonFormField<String?>(
                          key: ValueKey('paiement-client-$_clientId'),
                          initialValue: _clientId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: t.paiementClient,
                          ),
                          items: [
                            DropdownMenuItem(
                              value: null,
                              child: Text(t.paiementNouveauClient),
                            ),
                            for (final c in clients)
                              DropdownMenuItem(value: c.id, child: Text(c.nom)),
                          ],
                          onChanged: (id) => setState(() => _clientId = id),
                        ),
                        if (_clientId == null) ...[
                          espace,
                          TextField(
                            key: const ValueKey('paiement-client-nom'),
                            controller: _nomClient,
                            decoration: InputDecoration(
                              labelText: t.paiementClientNom,
                            ),
                          ),
                          espace,
                          TextField(
                            key: const ValueKey('paiement-client-telephone'),
                            controller: _telClient,
                            keyboardType: TextInputType.phone,
                            decoration: InputDecoration(
                              labelText: t.fournisseurTelephone,
                            ),
                          ),
                        ],
                        espace,
                        Text(t.paiementCreditAide),
                      ],
                      if (widget.ordonnance) ...[
                        const SizedBox(height: 20),
                        AvertissementOrdonnance(texte: t.ordonnanceVerifier),
                        espace,
                        TextField(
                          key: const ValueKey('paiement-patient'),
                          controller: _patient,
                          decoration: InputDecoration(
                            labelText: t.ordonnancePatient,
                          ),
                        ),
                        espace,
                        TextField(
                          key: const ValueKey('paiement-prescripteur'),
                          controller: _prescripteur,
                          decoration: InputDecoration(
                            labelText: t.ordonnancePrescripteur,
                          ),
                        ),
                      ],
                      if (_erreur != null) ...[
                        espace,
                        Text(
                          _erreur!,
                          style: TextStyle(color: theme.colorScheme.error),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(t.boutonAnnuler),
                  ),
                  FilledButton.icon(
                    key: const ValueKey('paiement-valider'),
                    onPressed: () => _valider(clients),
                    icon: const Icon(Icons.check),
                    label: Text(t.paiementValider),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bandeau orange réutilisé dans la caisse et le paiement.
class AvertissementOrdonnance extends StatelessWidget {
  const AvertissementOrdonnance({super.key, required this.texte});
  final String texte;

  static const couleur = Color(0xFF9A4D00);

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      border: Border.all(color: couleur, width: 2),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      children: [
        const Icon(Icons.warning_amber_rounded, color: couleur),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texte,
            style: const TextStyle(color: couleur, fontWeight: FontWeight.w700),
          ),
        ),
      ],
    ),
  );
}
