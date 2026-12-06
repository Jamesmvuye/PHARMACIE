import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/core/utils/texte.dart';
import 'package:pharmagest/features/products/domain/conditionnement.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/purchases/domain/brouillon_achat.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Ouvre la saisie d'une ligne d'achat. [initiale] : ligne à modifier.
Future<LigneBrouillon?> saisirLigneAchat(
  BuildContext context, {
  LigneBrouillon? initiale,
  required Devise devise,
}) => showDialog<LigneBrouillon>(
  context: context,
  builder: (_) => _LigneAchatDialog(initiale: initiale, devise: devise),
);

class _LigneAchatDialog extends ConsumerStatefulWidget {
  const _LigneAchatDialog({this.initiale, required this.devise});

  final LigneBrouillon? initiale;
  final Devise devise;

  @override
  ConsumerState<_LigneAchatDialog> createState() => _LigneAchatDialogState();
}

class _LigneAchatDialogState extends ConsumerState<_LigneAchatDialog> {
  final _form = GlobalKey<FormState>();
  final _recherche = TextEditingController();
  final _quantite = TextEditingController();
  final _prix = TextEditingController();
  final _numeroLot = TextEditingController();
  final _expiration = TextEditingController();
  final _unitesParBoite = TextEditingController();
  Timer? _delai;

  Produit? _produit;
  String? _nouveau;
  List<Produit> _resultats = const [];
  bool _enBoites = true;
  late Devise _devise = widget.devise;

  bool get _choisi => _produit != null || _nouveau != null;

  int get _parBoite =>
      _produit?.unitesParBoite ??
      (int.tryParse(_unitesParBoite.text.trim()) ?? 1).clamp(1, 100000);

  @override
  void initState() {
    super.initState();
    final l = widget.initiale;
    if (l != null) {
      _produit = l.produit;
      _nouveau = l.nouveauProduit;
      _enBoites = l.enBoites;
      _devise = l.devise;
      _quantite.text = '${l.quantite}';
      _prix.text = montantPourSaisie(l.prixSaisi);
      _numeroLot.text = l.numeroLot ?? '';
      _expiration.text = formaterDate(l.dateExpiration);
      if (l.nouveauProduit != null && l.unitesParBoiteNouveau > 1) {
        _unitesParBoite.text = '${l.unitesParBoiteNouveau}';
      }
    }
  }

  @override
  void dispose() {
    _delai?.cancel();
    for (final c in [
      _recherche,
      _quantite,
      _prix,
      _numeroLot,
      _expiration,
      _unitesParBoite,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  void _surRecherche(String texte) {
    _delai?.cancel();
    _delai = Timer(const Duration(milliseconds: 200), () async {
      final r = texte.trim().isEmpty
          ? const <Produit>[]
          : await ref
                .read(appDatabaseProvider)
                .produitsDao
                .rechercher(texte, limite: 8);
      if (mounted) setState(() => _resultats = r);
    });
  }

  void _choisir(Produit p) => setState(() {
    _produit = p;
    _nouveau = null;
    _enBoites = p.unitesParBoite > 1;
  });

  Future<void> _calendrier() async {
    final maintenant = DateTime.now();
    final choisie = await showDatePicker(
      context: context,
      initialDate:
          lireDateExpiration(_expiration.text) ??
          DateTime(maintenant.year + 1, maintenant.month, maintenant.day),
      firstDate: DateTime(maintenant.year, maintenant.month, maintenant.day),
      lastDate: DateTime(maintenant.year + 15),
    );
    if (choisie != null) {
      setState(() => _expiration.text = formaterDate(choisie));
    }
  }

  void _valider() {
    if (!_form.currentState!.validate()) return;
    final quantite = int.parse(_quantite.text.trim());
    final prix = parserMontant(_prix.text)!;
    final date = lireDateExpiration(_expiration.text)!;
    final lot = _numeroLot.text.trim().isEmpty ? null : _numeroLot.text.trim();
    final enBoites = _enBoites && _parBoite > 1;
    Navigator.of(context).pop(
      _produit != null
          ? LigneBrouillon(
              produit: _produit,
              quantite: quantite,
              enBoites: enBoites,
              prixSaisi: prix,
              devise: _devise,
              dateExpiration: date,
              numeroLot: lot,
            )
          : LigneBrouillon.nouveauProduit(
              designation: _nouveau!.trim(),
              unitesParBoiteNouveau: _parBoite,
              quantite: quantite,
              enBoites: enBoites,
              prixSaisi: prix,
              devise: _devise,
              dateExpiration: date,
              numeroLot: lot,
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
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
              Text(
                widget.initiale == null ? t.ligneTitreAjout : t.ligneTitreModif,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Flexible(
                child: SingleChildScrollView(
                  child: _choisi ? _champs(t) : _choixProduit(t),
                ),
              ),
              const SizedBox(height: 16),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 12,
                runSpacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(t.boutonAnnuler),
                  ),
                  if (_choisi)
                    FilledButton(
                      key: const ValueKey('ligne-valider'),
                      onPressed: _valider,
                      child: Text(
                        widget.initiale == null
                            ? t.ligneAjouter
                            : t.boutonEnregistrer,
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Étape 1 : recherche du produit PAR SA DÉSIGNATION.
  Widget _choixProduit(AppLocalizations t) {
    final texte = _recherche.text.trim();
    final existeDeja = _resultats.any(
      (p) => p.designationNormalisee == normaliserRecherche(texte),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('ligne-recherche'),
          controller: _recherche,
          autofocus: true,
          onChanged: (v) {
            setState(() {});
            _surRecherche(v);
          },
          decoration: InputDecoration(
            labelText: t.ligneRechercheProduit,
            prefixIcon: const Icon(Icons.search),
          ),
        ),
        const SizedBox(height: 8),
        for (final p in _resultats)
          ListTile(
            key: ValueKey('ligne-produit-${p.id}'),
            title: Text(p.designation),
            subtitle: [p.forme, p.dosage].whereType<String>().isEmpty
                ? null
                : Text([p.forme, p.dosage].whereType<String>().join(' ')),
            onTap: () => _choisir(p),
          ),
        if (texte.isNotEmpty && !existeDeja)
          ListTile(
            key: const ValueKey('ligne-creer-produit'),
            leading: const Icon(Icons.add_circle_outline),
            title: Text(t.ligneCreerProduit(texte)),
            subtitle: Text(t.ligneCreerProduitAide),
            onTap: () => setState(() {
              _nouveau = texte;
              _enBoites = false;
            }),
          ),
      ],
    );
  }

  /// Étape 2 : quantité, prix, devise, lot, expiration.
  Widget _champs(AppLocalizations t) {
    final produit = _produit;
    final nomUnite = produit?.nomUnite ?? 'unité';
    final parBoite = _parBoite;
    final enBoites = _enBoites && parBoite > 1;
    const espace = SizedBox(height: 12);

    // Résumé « = 60 comprimés · total 7,00 $ »
    final quantite = int.tryParse(_quantite.text.trim()) ?? 0;
    final prix = parserMontant(_prix.text) ?? 0;
    final unites = enBoites ? quantite * parBoite : quantite;
    final resume = quantite > 0
        ? t.ligneResume(
            '$unites ${pluraliserUnite(nomUnite, unites)}',
            formaterMontant(quantite * prix, _devise),
          )
        : null;

    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  produit?.designation ?? _nouveau!,
                  key: const ValueKey('ligne-designation'),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(
                key: const ValueKey('ligne-changer-produit'),
                onPressed: () => setState(() {
                  _produit = null;
                  _nouveau = null;
                }),
                child: Text(t.ligneChangerProduit),
              ),
            ],
          ),
          if (_nouveau != null) ...[
            Text(t.ligneNouveauProduit),
            espace,
            TextFormField(
              key: const ValueKey('ligne-unites-par-boite'),
              controller: _unitesParBoite,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: t.ligneUnitesParBoite),
            ),
          ],
          espace,
          if (parBoite > 1) ...[
            SegmentedButton<bool>(
              key: const ValueKey('ligne-mode'),
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(t.ligneEnBoites(parBoite)),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(t.ligneEnUnites(nomUnite)),
                ),
              ],
              selected: {enBoites},
              onSelectionChanged: (s) => setState(() => _enBoites = s.first),
            ),
            espace,
          ],
          TextFormField(
            key: const ValueKey('ligne-quantite'),
            controller: _quantite,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: enBoites
                  ? t.ligneQuantiteBoites
                  : t.ligneQuantiteUnites(nomUnite),
            ),
            validator: (v) => (int.tryParse(v?.trim() ?? '') ?? 0) > 0
                ? null
                : t.erreurAchatQuantite,
          ),
          espace,
          SegmentedButton<Devise>(
            key: const ValueKey('ligne-devise'),
            segments: const [
              ButtonSegment(value: Devise.usd, label: Text('USD (\$)')),
              ButtonSegment(value: Devise.cdf, label: Text('CDF (FC)')),
            ],
            selected: {_devise},
            onSelectionChanged: (s) => setState(() => _devise = s.first),
          ),
          espace,
          TextFormField(
            key: const ValueKey('ligne-prix'),
            controller: _prix,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: enBoites
                  ? t.lignePrixBoite
                  : t.lignePrixUnite(nomUnite),
              suffixText: _devise == Devise.usd ? '\$' : 'FC',
            ),
            validator: (v) =>
                parserMontant(v ?? '') == null ? t.erreurAchatPrix : null,
          ),
          espace,
          TextFormField(
            key: const ValueKey('ligne-numero-lot'),
            controller: _numeroLot,
            decoration: InputDecoration(labelText: t.ligneNumeroLot),
          ),
          espace,
          TextFormField(
            key: const ValueKey('ligne-expiration'),
            controller: _expiration,
            keyboardType: TextInputType.datetime,
            decoration: InputDecoration(
              labelText: t.ligneExpiration,
              hintText: t.ligneExpirationAide,
              suffixIcon: IconButton(
                key: const ValueKey('ligne-calendrier'),
                tooltip: t.ligneCalendrier,
                icon: const Icon(Icons.calendar_month),
                onPressed: _calendrier,
              ),
            ),
            validator: (v) {
              final d = lireDateExpiration(v ?? '');
              if (d == null) return t.erreurDateExpiration;
              final n = DateTime.now();
              if (d.isBefore(DateTime(n.year, n.month, n.day))) {
                return t.erreurAchatPerime;
              }
              return null;
            },
          ),
          if (resume != null) ...[
            espace,
            Text(
              resume,
              key: const ValueKey('ligne-resume'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ],
      ),
    );
  }
}
