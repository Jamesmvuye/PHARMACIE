import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/alerts/presentation/marquage.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/inventory/presentation/providers.dart';
import 'package:pharmagest/features/products/data/catalogue_service.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/products/presentation/providers.dart';
import 'package:pharmagest/features/purchases/domain/brouillon_achat.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Couleur des écarts : manquant en rouge, excédent en orange.
Color? _couleurEcart(int ecart) =>
    ecart < 0 ? rougeAlerte : (ecart > 0 ? orangeStockBas : null);

/// Écart signé, en unités du produit : « −3 comprimés », « +1 boîte ».
String _ecart(AppLocalizations t, int ecart, Produit p) => ecart == 0
    ? t.inventaireSansEcart
    : '${ecart > 0 ? '+' : '−'}${t.quantite(ecart.abs(), p)}';

/// Inventaire physique : compter le stock réel produit par produit,
/// voir l'écart avec le stock théorique, corriger (propriétaire ou gérant,
/// motif obligatoire, journal d'audit).
class InventairePhysiqueVue extends ConsumerStatefulWidget {
  const InventairePhysiqueVue({super.key});

  @override
  ConsumerState<InventairePhysiqueVue> createState() =>
      _InventairePhysiqueVueState();
}

class _InventairePhysiqueVueState extends ConsumerState<InventairePhysiqueVue> {
  final _recherche = TextEditingController();
  Timer? _delai;
  String _texte = '';

  /// Quantités comptées (unités) pendant cette séance, par produit.
  final Map<String, int> _comptes = {};

  @override
  void dispose() {
    _delai?.cancel();
    _recherche.dispose();
    super.dispose();
  }

  void _message(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _compter(LigneCatalogue l) async {
    final compte = await showDialog<int>(
      context: context,
      builder: (_) => _DialogueComptage(
        produit: l.produit,
        theorique: l.stockUnites,
        initial: _comptes[l.produit.id],
      ),
    );
    if (compte != null) setState(() => _comptes[l.produit.id] = compte);
  }

  Future<void> _corriger(LigneCatalogue l, int compte) async {
    final t = AppLocalizations.of(context);
    final acteur = ref.read(authControllerProvider).utilisateur;
    if (acteur == null) return;
    final ecart = compte - l.stockUnites;
    final saisie = await showDialog<_Correction>(
      context: context,
      builder: (_) => _DialogueCorrection(
        produit: l.produit,
        theorique: l.stockUnites,
        compte: compte,
        excedent: ecart > 0,
      ),
    );
    if (saisie == null) return;
    try {
      await ref
          .read(inventaireServiceProvider)
          .corriger(
            acteur: acteur,
            produitId: l.produit.id,
            compteUnites: compte,
            motif: saisie.motif,
            expirationExcedent: saisie.expiration,
          );
      rafraichirCatalogue(ref);
      _message(t.inventaireCorrige(l.produit.designation));
    } catch (e) {
      _message(t.erreur(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final peutCorriger = ref
        .watch(authControllerProvider)
        .peut(Permission.inventaire);
    final lignes = ref.watch(
      // Inventaire : on cherche un produit par son nom ; sans recherche,
      // seuls les premiers sont affichés (appareils modestes).
      catalogueProvider((
        recherche: _texte,
        categorieId: null,
        limite: taillePageListe * 4,
      )),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: TextField(
            key: const ValueKey('inventaire-recherche'),
            controller: _recherche,
            onChanged: (v) {
              _delai?.cancel();
              _delai = Timer(const Duration(milliseconds: 250), () {
                if (mounted) setState(() => _texte = v);
              });
            },
            decoration: InputDecoration(
              hintText: t.produitsRecherche,
              prefixIcon: const Icon(Icons.search),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text(
            t.inventaireAide(_comptes.length),
            key: const ValueKey('inventaire-aide'),
          ),
        ),
        Expanded(
          child: lignes.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text(t.erreur(e))),
            data: (liste) => ListView.builder(
              key: const ValueKey('inventaire-liste'),
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
              itemCount: liste.length,
              itemBuilder: (context, i) {
                final l = liste[i];
                final p = l.produit;
                final compte = _comptes[p.id];
                final ecart = compte == null ? null : compte - l.stockUnites;
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p.designation,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                t.inventaireTheorique(
                                  t.quantite(l.stockUnites, p),
                                ),
                              ),
                              if (compte != null) ...[
                                Text(
                                  t.inventaireCompte(t.quantite(compte, p)),
                                  key: ValueKey('inventaire-compte-${p.id}'),
                                ),
                                Text(
                                  t.inventaireEcart(_ecart(t, ecart!, p)),
                                  key: ValueKey('inventaire-ecart-${p.id}'),
                                  style: TextStyle(
                                    color: _couleurEcart(ecart),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            OutlinedButton.icon(
                              key: ValueKey('inventaire-compter-${p.id}'),
                              onPressed: () => _compter(l),
                              icon: const Icon(Icons.fact_check_outlined),
                              label: Text(
                                compte == null
                                    ? t.inventaireCompter
                                    : t.inventaireRecompter,
                              ),
                            ),
                            if (ecart != null && ecart != 0 && peutCorriger)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: FilledButton.icon(
                                  key: ValueKey('inventaire-corriger-${p.id}'),
                                  onPressed: () => _corriger(l, compte!),
                                  icon: const Icon(Icons.build_outlined),
                                  label: Text(t.inventaireCorriger),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

/// Saisie du comptage dans les conditionnements du produit
/// (boîtes, plaquettes, unités) → total en unités.
class _DialogueComptage extends StatefulWidget {
  const _DialogueComptage({
    required this.produit,
    required this.theorique,
    this.initial,
  });
  final Produit produit;
  final int theorique;
  final int? initial;

  @override
  State<_DialogueComptage> createState() => _DialogueComptageState();
}

class _DialogueComptageState extends State<_DialogueComptage> {
  final _boites = TextEditingController();
  final _plaquettes = TextEditingController();
  final _unites = TextEditingController();

  Produit get _p => widget.produit;
  bool get _avecBoites => _p.unitesParBoite > 1;
  bool get _avecPlaquettes => _p.unitesParPlaquette != null;

  @override
  void initState() {
    super.initState();
    final i = widget.initial;
    if (i != null) _unites.text = '$i';
  }

  @override
  void dispose() {
    _boites.dispose();
    _plaquettes.dispose();
    _unites.dispose();
    super.dispose();
  }

  int _lire(TextEditingController c) => int.tryParse(c.text.trim()) ?? 0;

  int get _total =>
      (_avecBoites ? _lire(_boites) * _p.unitesParBoite : 0) +
      (_avecPlaquettes ? _lire(_plaquettes) * _p.unitesParPlaquette! : 0) +
      _lire(_unites);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ecart = _total - widget.theorique;
    Widget champ(String cle, TextEditingController c, String libelle) =>
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: TextField(
            key: ValueKey(cle),
            controller: c,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(labelText: libelle),
          ),
        );
    return AlertDialog(
      title: Text(_p.designation),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.inventaireConsigne),
            const SizedBox(height: 12),
            if (_avecBoites)
              champ('comptage-boites', _boites, t.inventaireBoitesPleines),
            if (_avecPlaquettes)
              champ(
                'comptage-plaquettes',
                _plaquettes,
                t.inventairePlaquettesPleines,
              ),
            champ(
              'comptage-unites',
              _unites,
              t.inventaireUnitesSeules(_p.nomUnite),
            ),
            Text(t.inventaireTheorique(t.quantite(widget.theorique, _p))),
            Text(
              t.inventaireCompte(t.quantite(_total, _p)),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            Text(
              t.inventaireEcart(_ecart(t, ecart, _p)),
              key: const ValueKey('comptage-ecart'),
              style: TextStyle(
                color: _couleurEcart(ecart),
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.boutonAnnuler),
        ),
        FilledButton(
          key: const ValueKey('comptage-valider'),
          onPressed: () => Navigator.of(context).pop(_total),
          child: Text(t.boutonValider),
        ),
      ],
    );
  }
}

typedef _Correction = ({String motif, DateTime? expiration});

enum _MotifCorrection { casse, perte, erreur, autre }

/// Motif obligatoire (+ date d'expiration des unités en trop).
class _DialogueCorrection extends StatefulWidget {
  const _DialogueCorrection({
    required this.produit,
    required this.theorique,
    required this.compte,
    required this.excedent,
  });
  final Produit produit;
  final int theorique;
  final int compte;
  final bool excedent;

  @override
  State<_DialogueCorrection> createState() => _DialogueCorrectionState();
}

class _DialogueCorrectionState extends State<_DialogueCorrection> {
  _MotifCorrection? _motif;
  final _details = TextEditingController();
  final _expiration = TextEditingController();
  String? _erreur;

  @override
  void dispose() {
    _details.dispose();
    _expiration.dispose();
    super.dispose();
  }

  void _valider() {
    final t = AppLocalizations.of(context);
    final details = _details.text.trim();
    final base = switch (_motif) {
      null => null,
      _MotifCorrection.casse => t.motifCasse,
      _MotifCorrection.perte => t.motifPerte,
      _MotifCorrection.erreur => t.motifErreurSaisie,
      _MotifCorrection.autre => details.isEmpty ? null : details,
    };
    if (base == null) {
      setState(() => _erreur = t.motifObligatoire);
      return;
    }
    DateTime? expiration;
    if (widget.excedent) {
      expiration = lireDateExpiration(_expiration.text);
      final n = DateTime.now();
      if (expiration == null ||
          expiration.isBefore(DateTime(n.year, n.month, n.day))) {
        setState(() => _erreur = t.inventaireExpirationInvalide);
        return;
      }
    }
    Navigator.of(context).pop((
      motif: _motif != _MotifCorrection.autre && details.isNotEmpty
          ? '$base : $details'
          : base,
      expiration: expiration,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final p = widget.produit;
    return AlertDialog(
      title: Text(t.inventaireCorriger),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t.inventaireConfirmation(
                p.designation,
                t.quantite(widget.theorique, p),
                t.quantite(widget.compte, p),
              ),
            ),
            const SizedBox(height: 8),
            RadioGroup<_MotifCorrection>(
              groupValue: _motif,
              onChanged: (m) => setState(() => _motif = m),
              child: Column(
                children: [
                  for (final (m, libelle) in [
                    (_MotifCorrection.casse, t.motifCasse),
                    (_MotifCorrection.perte, t.motifPerte),
                    (_MotifCorrection.erreur, t.motifErreurSaisie),
                    (_MotifCorrection.autre, t.motifAutre),
                  ])
                    RadioListTile<_MotifCorrection>(
                      key: ValueKey('correction-motif-${m.name}'),
                      value: m,
                      title: Text(libelle),
                    ),
                ],
              ),
            ),
            TextField(
              key: const ValueKey('correction-details'),
              controller: _details,
              decoration: InputDecoration(
                labelText: _motif == _MotifCorrection.autre
                    ? t.motifDetailsObligatoire
                    : t.motifDetails,
              ),
            ),
            if (widget.excedent) ...[
              const SizedBox(height: 12),
              TextField(
                key: const ValueKey('correction-expiration'),
                controller: _expiration,
                decoration: InputDecoration(
                  labelText: t.inventaireExpirationExcedent,
                  hintText: '05/2027',
                ),
              ),
            ],
            if (_erreur != null) ...[
              const SizedBox(height: 8),
              Text(
                _erreur!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 8),
            Text(t.inventaireAudit),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.boutonAnnuler),
        ),
        FilledButton(
          key: const ValueKey('correction-valider'),
          onPressed: _valider,
          child: Text(t.inventaireCorriger),
        ),
      ],
    );
  }
}
