import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/dates.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/finance/data/finance_service.dart';
import 'package:pharmagest/features/finance/domain/rapport_financier.dart';
import 'package:pharmagest/features/finance/presentation/exports_finance.dart';
import 'package:pharmagest/features/finance/presentation/graphique_finance.dart';
import 'package:pharmagest/features/finance/presentation/libelles_finance.dart';
import 'package:pharmagest/features/finance/presentation/providers.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

const _mimePdf = 'application/pdf';
const _mimeExcel =
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet';

String _iso(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Finances (propriétaire, gérant) : rapport du jour ou du mois, graphique,
/// charges, exports PDF/Excel pour le comptable et rapport de lots pour
/// l'inspection.
class FinancePage extends ConsumerStatefulWidget {
  const FinancePage({super.key});

  @override
  ConsumerState<FinancePage> createState() => _FinancePageState();
}

class _FinancePageState extends ConsumerState<FinancePage> {
  PeriodeRapport _periode = PeriodeRapport.jour;
  DateTime _date = debutDuJour(DateTime.now());
  bool _export = false;

  DemandeRapport get _demande => (periode: _periode, date: _date);

  void _decaler(int n) => setState(
    () => _date = _periode == PeriodeRapport.jour
        ? DateTime(_date.year, _date.month, _date.day + n)
        : DateTime(_date.year, _date.month + n),
  );

  bool get _enCours {
    final (_, fin) = bornesPeriode(_periode, _date);
    return fin.isAfter(DateTime.now());
  }

  void _message(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  void _rafraichir() {
    ref.invalidate(rapportFinancierProvider);
    ref.invalidate(chargesPeriodeProvider);
  }

  Future<String> _pharmacie() async =>
      (await ref.read(appDatabaseProvider).parametresDao.obtenir())
          ?.nomPharmacie ??
      'PharmaGest';

  Future<void> _exporter(
    String nom,
    String mime,
    Future<Uint8List> Function(AppLocalizations t, String pharmacie) creer,
  ) async {
    final t = AppLocalizations.of(context);
    setState(() => _export = true);
    try {
      final octets = await creer(t, await _pharmacie());
      final ok = await ref.read(enregistrerFichierProvider)(nom, octets, mime);
      if (mounted) {
        _message(ok ? t.financeExportOk(nom) : t.financeExportAnnule);
      }
    } catch (e) {
      if (mounted) _message(t.erreur(e));
    } finally {
      if (mounted) setState(() => _export = false);
    }
  }

  Future<(RapportFinancier, List<Charge>)> _donnees() async => (
    await ref.read(rapportFinancierProvider(_demande).future),
    await ref.read(chargesPeriodeProvider(_demande).future),
  );

  String get _suffixe => _periode == PeriodeRapport.jour
      ? _iso(_date)
      : _iso(_date).substring(0, 7);

  void _rapportPdf() =>
      _exporter('rapport_$_suffixe.pdf', _mimePdf, (t, pharmacie) async {
        final (r, c) = await _donnees();
        return rapportPdf(t: t, pharmacie: pharmacie, rapport: r, charges: c);
      });

  void _rapportExcel() =>
      _exporter('rapport_$_suffixe.xlsx', _mimeExcel, (t, pharmacie) async {
        final (r, c) = await _donnees();
        return rapportExcel(t: t, pharmacie: pharmacie, rapport: r, charges: c);
      });

  void _inventaire({required bool pdf}) {
    final nom =
        'inventaire_lots_${_iso(DateTime.now())}.${pdf ? 'pdf' : 'xlsx'}';
    _exporter(nom, pdf ? _mimePdf : _mimeExcel, (t, pharmacie) async {
      final lots = await ref.read(financeServiceProvider).lotsPourInspection();
      return pdf
          ? inventairePdf(t: t, pharmacie: pharmacie, lots: lots)
          : inventaireExcel(t: t, pharmacie: pharmacie, lots: lots);
    });
  }

  Future<void> _ajouterCharge() async {
    final t = AppLocalizations.of(context);
    final acteur = ref.read(authControllerProvider).utilisateur;
    if (acteur == null) return;
    final aujourdhui = debutDuJour(DateTime.now());
    final (debut, fin) = bornesPeriode(_periode, _date);
    final saisie = await showDialog<_SaisieCharge>(
      context: context,
      builder: (_) => _DialogueCharge(
        dateInitiale: !aujourdhui.isBefore(debut) && aujourdhui.isBefore(fin)
            ? aujourdhui
            : debut,
      ),
    );
    if (saisie == null) return;
    try {
      await ref
          .read(financeServiceProvider)
          .ajouterCharge(
            acteur: acteur,
            type: saisie.type,
            montant: saisie.montant,
            devise: saisie.devise,
            date: saisie.date,
            description: saisie.description,
          );
      _rafraichir();
      if (mounted) _message(t.chargeEnregistree);
    } on ChargeRefuseeException catch (e) {
      if (mounted) _message(t.motifCharge(e));
    }
  }

  Future<void> _supprimerCharge(Charge c) async {
    final t = AppLocalizations.of(context);
    final acteur = ref.read(authControllerProvider).utilisateur;
    if (acteur == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.chargeSupprimerTitre),
        content: Text(
          '${t.typeCharge(c.type)} · ${formaterMontant(c.montant, c.devise)} · '
          '${formaterDate(c.date)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.boutonAnnuler),
          ),
          FilledButton(
            key: const ValueKey('charge-supprimer-confirmer'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.boutonSupprimer),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref
        .read(financeServiceProvider)
        .supprimerCharge(acteur: acteur, id: c.id);
    _rafraichir();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final rapport = ref.watch(rapportFinancierProvider(_demande));
    final charges = ref.watch(chargesPeriodeProvider(_demande));

    final selecteur = Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        SegmentedButton<PeriodeRapport>(
          segments: [
            ButtonSegment(
              value: PeriodeRapport.jour,
              label: Text(
                t.financeJour,
                key: const ValueKey('finance-mode-jour'),
              ),
            ),
            ButtonSegment(
              value: PeriodeRapport.mois,
              label: Text(
                t.financeMois,
                key: const ValueKey('finance-mode-mois'),
              ),
            ),
          ],
          selected: {_periode},
          onSelectionChanged: (s) => setState(() => _periode = s.first),
        ),
        IconButton(
          key: const ValueKey('finance-precedent'),
          tooltip: t.financePrecedent,
          onPressed: () => _decaler(-1),
          icon: const Icon(Icons.chevron_left, size: 32),
        ),
        OutlinedButton.icon(
          key: const ValueKey('finance-date'),
          onPressed: () async {
            final d = await showDatePicker(
              context: context,
              initialDate: _date,
              firstDate: DateTime(2020),
              lastDate: DateTime.now(),
            );
            if (d != null) setState(() => _date = debutDuJour(d));
          },
          icon: const Icon(Icons.calendar_today),
          label: Text(t.libellePeriode(_periode, _date)),
        ),
        IconButton(
          key: const ValueKey('finance-suivant'),
          tooltip: t.financeSuivant,
          onPressed: _enCours ? null : () => _decaler(1),
          icon: const Icon(Icons.chevron_right, size: 32),
        ),
      ],
    );

    final exports = Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.tonalIcon(
          key: const ValueKey('finance-export-pdf'),
          onPressed: _export ? null : _rapportPdf,
          icon: const Icon(Icons.picture_as_pdf_outlined),
          label: Text(t.financeExportPdf),
        ),
        FilledButton.tonalIcon(
          key: const ValueKey('finance-export-excel'),
          onPressed: _export ? null : _rapportExcel,
          icon: const Icon(Icons.table_chart_outlined),
          label: Text(t.financeExportExcel),
        ),
        OutlinedButton.icon(
          key: const ValueKey('finance-inventaire-pdf'),
          onPressed: _export ? null : () => _inventaire(pdf: true),
          icon: const Icon(Icons.inventory_2_outlined),
          label: Text(t.inspectionPdf),
        ),
        OutlinedButton.icon(
          key: const ValueKey('finance-inventaire-excel'),
          onPressed: _export ? null : () => _inventaire(pdf: false),
          icon: const Icon(Icons.inventory_2_outlined),
          label: Text(t.inspectionExcel),
        ),
      ],
    );

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 960),
        child: ListView(
          key: const ValueKey('finance-liste'),
          padding: const EdgeInsets.all(16),
          children: [
            Text(t.menuFinance, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            selecteur,
            const SizedBox(height: 12),
            ...rapport.when(
              loading: () => [const Center(child: CircularProgressIndicator())],
              error: (e, _) => [Text(t.erreur(e))],
              data: (r) => [
                _Resultats(rapport: r),
                if (r.periode == PeriodeRapport.mois) ...[
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            t.financeGraphiqueTitre,
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 8),
                          GraphiqueFinance(jours: r.jours),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _TableauJours(jours: r.jours),
                ],
              ],
            ),
            const SizedBox(height: 16),
            exports,
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Text(
                    t.financeChargesPeriode,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
                FilledButton.icon(
                  key: const ValueKey('charge-ajouter'),
                  onPressed: _ajouterCharge,
                  icon: const Icon(Icons.add),
                  label: Text(t.chargeAjouter),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...charges.when(
              loading: () => [const LinearProgressIndicator()],
              error: (e, _) => [Text(t.erreur(e))],
              data: (liste) => liste.isEmpty
                  ? [Text(t.financeAucuneCharge)]
                  : [
                      for (final c in liste)
                        Card(
                          key: ValueKey('charge-${c.id}'),
                          child: ListTile(
                            title: Text(
                              '${t.typeCharge(c.type)} — '
                              '${formaterMontant(c.montant, c.devise)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              [
                                formaterDate(c.date),
                                if (c.description != null) c.description!,
                              ].join(' · '),
                            ),
                            trailing: IconButton(
                              key: ValueKey('charge-supprimer-${c.id}'),
                              tooltip: t.boutonSupprimer,
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _supprimerCharge(c),
                            ),
                          ),
                        ),
                    ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Les sept chiffres du rapport, en USD avec l'équivalent en CDF.
class _Resultats extends StatelessWidget {
  const _Resultats({required this.rapport});
  final RapportFinancier rapport;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final r = rapport;
    const rouge = Color(0xFFC62828);

    Widget ligne(
      String id,
      String libelle,
      int usd, {
      bool fort = false,
      bool signe = false,
      String? aide,
    }) {
      final cdf = r.enCdf(usd);
      final couleur = signe && usd < 0 ? rouge : null;
      return Padding(
        key: ValueKey('finance-ligne-$id'),
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    libelle,
                    style: TextStyle(
                      fontWeight: fort ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                  if (aide != null)
                    Text(aide, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  formaterMontant(usd, Devise.usd),
                  key: ValueKey('finance-usd-$id'),
                  style: TextStyle(
                    fontWeight: fort ? FontWeight.w800 : FontWeight.w600,
                    fontSize: fort ? 18 : 16,
                    color: couleur,
                  ),
                ),
                Text(
                  cdf == null ? '—' : '≈ ${formaterMontant(cdf, Devise.cdf)}',
                  key: ValueKey('finance-cdf-$id'),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              '${t.financeTitreRapport} — ${t.libellePeriode(r.periode, r.debut)}',
              style: theme.textTheme.titleMedium,
            ),
            Text(
              '${t.financeNombreVentes(r.nombreVentes)} · '
              '${r.taux == null ? t.financeSansTaux : formaterTaux(r.taux!)}',
              style: theme.textTheme.bodySmall,
            ),
            const Divider(),
            ligne('ca', t.financeChiffreAffaires, r.chiffreAffaires),
            ligne('cout', t.financeCoutAchat, r.coutAchat),
            ligne(
              'brut',
              t.financeBeneficeBrut,
              r.beneficeBrut,
              fort: true,
              signe: true,
            ),
            ligne(
              'charges',
              t.financeCharges,
              r.charges,
              aide: [
                for (final type in TypeCharge.values)
                  if ((r.chargesParType[type] ?? 0) != 0)
                    '${t.typeCharge(type)} : '
                        '${formaterMontant(r.chargesParType[type]!, Devise.usd)}',
              ].join(' · ').ifEmpty(null),
            ),
            ligne('net', t.financeGainNet, r.gainNet, fort: true, signe: true),
            const Divider(),
            ligne(
              'stock',
              t.financeValeurStock,
              r.valeurStock,
              aide: t.financeAujourdhui,
            ),
            if (r.valeurPerimee != 0)
              ligne(
                'perime',
                t.financeValeurPerimee,
                r.valeurPerimee,
                aide: t.financeAujourdhui,
              ),
            ligne(
              'dettes',
              t.financeDettes,
              r.dettesClients,
              aide: t.financeAujourdhui,
            ),
            for (final a in avertissements(t, r))
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Row(
                  children: [
                    const Icon(Icons.warning_amber, color: Color(0xFF9A4D00)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(a)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

extension on String {
  String? ifEmpty(String? autre) => isEmpty ? autre : this;
}

/// Vue texte du graphique : un jour par ligne (jours avec ventes).
class _TableauJours extends StatelessWidget {
  const _TableauJours({required this.jours});
  final List<JourFinancier> jours;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final avecVentes = jours.where((j) => j.nombreVentes > 0).toList();
    Widget cellule(String s, {bool fort = false, bool droite = true}) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Text(
            s,
            textAlign: droite ? TextAlign.right : TextAlign.left,
            style: fort ? const TextStyle(fontWeight: FontWeight.w800) : null,
          ),
        );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.financeParJour,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (avecVentes.isEmpty)
              Text(t.financeAucuneVente)
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Table(
                  defaultColumnWidth: const IntrinsicColumnWidth(),
                  children: [
                    TableRow(
                      children: [
                        cellule(t.colDate, fort: true, droite: false),
                        cellule(t.financeColVentes, fort: true),
                        cellule(t.financeCoutAchat, fort: true),
                        cellule(t.financeBeneficeBrut, fort: true),
                        cellule(t.financeColNombre, fort: true),
                      ],
                    ),
                    for (final j in avecVentes)
                      TableRow(
                        children: [
                          KeyedSubtree(
                            key: ValueKey('finance-jour-${j.jour.day}'),
                            child: cellule(formaterDate(j.jour), droite: false),
                          ),
                          cellule(formaterMontant(j.ventes, Devise.usd)),
                          cellule(formaterMontant(j.coutAchat, Devise.usd)),
                          cellule(formaterMontant(j.benefice, Devise.usd)),
                          cellule('${j.nombreVentes}'),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

typedef _SaisieCharge = ({
  TypeCharge type,
  int montant,
  Devise devise,
  DateTime date,
  String? description,
});

class _DialogueCharge extends StatefulWidget {
  const _DialogueCharge({required this.dateInitiale});
  final DateTime dateInitiale;

  @override
  State<_DialogueCharge> createState() => _DialogueChargeState();
}

class _DialogueChargeState extends State<_DialogueCharge> {
  TypeCharge _type = TypeCharge.loyer;
  Devise _devise = Devise.usd;
  late DateTime _date = widget.dateInitiale;
  final _montant = TextEditingController();
  final _description = TextEditingController();
  String? _erreur;

  @override
  void dispose() {
    _montant.dispose();
    _description.dispose();
    super.dispose();
  }

  void _valider() {
    final t = AppLocalizations.of(context);
    final montant = parserMontant(_montant.text);
    final description = _description.text.trim();
    if (montant == null || montant <= 0) {
      setState(() => _erreur = t.chargeMontantInvalide);
      return;
    }
    if (_type == TypeCharge.autre && description.isEmpty) {
      setState(() => _erreur = t.chargeDescriptionObligatoire);
      return;
    }
    Navigator.of(context).pop((
      type: _type,
      montant: montant,
      devise: _devise,
      date: _date,
      description: description.isEmpty ? null : description,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(t.chargeAjouter),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in TypeCharge.values)
                  ChoiceChip(
                    key: ValueKey('charge-type-${type.code}'),
                    label: Text(t.typeCharge(type)),
                    selected: _type == type,
                    onSelected: (_) => setState(() => _type = type),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const ValueKey('charge-montant'),
                    controller: _montant,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.,\s]')),
                    ],
                    decoration: InputDecoration(labelText: t.chargeMontant),
                  ),
                ),
                const SizedBox(width: 8),
                for (final d in Devise.values)
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: ChoiceChip(
                      key: ValueKey('charge-devise-${d.code}'),
                      label: Text(d == Devise.usd ? 'USD' : 'CDF'),
                      selected: _devise == d,
                      onSelected: (_) => setState(() => _devise = d),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const ValueKey('charge-date'),
              onPressed: () async {
                final d = await showDatePicker(
                  context: context,
                  initialDate: _date,
                  firstDate: DateTime(2020),
                  lastDate: DateTime.now().add(const Duration(days: 366)),
                );
                if (d != null) setState(() => _date = debutDuJour(d));
              },
              icon: const Icon(Icons.calendar_today),
              label: Text(t.chargeDate(formaterDate(_date))),
            ),
            const SizedBox(height: 12),
            TextField(
              key: const ValueKey('charge-description'),
              controller: _description,
              maxLines: 2,
              decoration: InputDecoration(
                labelText: _type == TypeCharge.autre
                    ? t.chargeDescriptionRequise
                    : t.chargeDescription,
              ),
            ),
            if (_erreur != null) ...[
              const SizedBox(height: 8),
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
          key: const ValueKey('charge-valider'),
          onPressed: _valider,
          child: Text(t.boutonEnregistrer),
        ),
      ],
    );
  }
}
