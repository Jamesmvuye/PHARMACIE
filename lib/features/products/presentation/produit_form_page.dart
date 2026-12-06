import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/alerts/presentation/marquage.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/products/data/catalogue_service.dart';
import 'package:pharmagest/features/products/domain/conditionnement.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/products/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Données nécessaires à l'ouverture du formulaire.
class _Chargement {
  const _Chargement({
    required this.categories,
    this.produit,
    this.stock = 0,
    this.lots = const [],
    this.seuilParDefaut = 3,
  });

  final List<Categorie> categories;
  final Produit? produit;
  final int stock;
  final List<Lot> lots;

  /// Paramètres › Seuils d'alerte : proposé pour un NOUVEAU produit.
  final int seuilParDefaut;
}

final _chargementProvider = FutureProvider.autoDispose
    .family<_Chargement, String?>((ref, id) async {
      final db = ref.watch(appDatabaseProvider);
      final categories = await db.categoriesDao.lister();
      if (id == null) {
        final p = await db.parametresDao.obtenir();
        return _Chargement(
          categories: categories,
          seuilParDefaut: p?.seuilStockDefaut ?? 3,
        );
      }
      final produit = await db.produitsDao.parId(id);
      if (produit == null) return _Chargement(categories: categories);
      // Lots avec du reste, EXPIRÉS COMPRIS (affichés bloqués, fond rouge).
      final lots = await db.stockDao.lotsAvecReste(id);
      return _Chargement(
        categories: categories,
        produit: produit,
        stock: await db.stockDao.stockProduit(id),
        lots: lots,
      );
    });

/// Ajout ([produitId] null) ou modification d'un produit.
class ProduitFormPage extends ConsumerWidget {
  const ProduitFormPage({super.key, this.produitId});

  final String? produitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final chargement = ref.watch(_chargementProvider(produitId));
    return chargement.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => Center(child: Text(t.erreur(e))),
      data: (c) {
        if (produitId != null && c.produit == null) {
          return Center(child: Text(t.ficheProduitIntrouvable));
        }
        return _Formulaire(chargement: c);
      },
    );
  }
}

const _unitesCourantes = [
  'comprimé',
  'gélule',
  'flacon',
  'ampoule',
  'sachet',
  'tube',
  'unité',
];

class _Formulaire extends ConsumerStatefulWidget {
  const _Formulaire({required this.chargement});

  final _Chargement chargement;

  @override
  ConsumerState<_Formulaire> createState() => _FormulaireState();
}

class _FormulaireState extends ConsumerState<_Formulaire> {
  final _cle = GlobalKey<FormState>();
  late final FicheProduit _initiale;

  late final _designation = TextEditingController(text: _initiale.designation);
  late final _forme = TextEditingController(text: _initiale.forme);
  late final _dosage = TextEditingController(text: _initiale.dosage);
  late final _reference = TextEditingController(text: _initiale.reference);
  late final _codeBarre = TextEditingController(text: _initiale.codeBarre);
  late final _nomUnite = TextEditingController(text: _initiale.nomUnite);
  late final _plaquettes = TextEditingController(
    text: '${_initiale.plaquettesParBoite ?? ''}',
  );
  late final _unites = TextEditingController(
    text: '${_initiale.unitesParPlaquetteOuBoite}',
  );
  late final _prixBoite = TextEditingController(
    text: _initiale.prixVenteBoite == 0
        ? ''
        : montantPourSaisie(_initiale.prixVenteBoite),
  );
  late final _prixPlaquette = TextEditingController(
    text: _initiale.prixVentePlaquette == null
        ? ''
        : montantPourSaisie(_initiale.prixVentePlaquette!),
  );
  late final _prixUnite = TextEditingController(
    text: _initiale.prixVenteUnite == null
        ? ''
        : montantPourSaisie(_initiale.prixVenteUnite!),
  );
  late final _seuil = TextEditingController(
    text: '${_initiale.seuilAlerteStock}',
  );

  late String? _categorieId = _initiale.categorieId;
  late bool _surOrdonnance = _initiale.surOrdonnance;
  late bool _avecPlaquettes = _initiale.plaquettesParBoite != null;
  late bool _ventePlaquette = _initiale.prixVentePlaquette != null;
  late bool _venteDetail = _initiale.prixVenteUnite != null;
  late Devise _devise = _initiale.devise;
  late UniteVente _uniteVente = _initiale.uniteVente;
  bool _envoi = false;

  Produit? get _produit => widget.chargement.produit;

  @override
  void initState() {
    super.initState();
    _initiale = _produit == null
        ? FicheProduit(
            designation: '',
            seuilAlerteStock: widget.chargement.seuilParDefaut,
          )
        : FicheProduit.depuis(_produit!);
  }

  @override
  void dispose() {
    for (final c in [
      _designation,
      _forme,
      _dosage,
      _reference,
      _codeBarre,
      _nomUnite,
      _plaquettes,
      _unites,
      _prixBoite,
      _prixPlaquette,
      _prixUnite,
      _seuil,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  int? _entier(TextEditingController c) => int.tryParse(c.text.trim());

  List<UniteVente> get _modesDisponibles => [
    UniteVente.boite,
    if (_avecPlaquettes && _ventePlaquette) UniteVente.plaquette,
    if (_venteDetail) UniteVente.detail,
  ];

  Future<void> _enregistrer() async {
    if (_envoi || !_cle.currentState!.validate()) return;
    final t = AppLocalizations.of(context);
    final fiche = FicheProduit(
      designation: _designation.text,
      categorieId: _categorieId,
      forme: _forme.text,
      dosage: _dosage.text,
      reference: _reference.text,
      codeBarre: _codeBarre.text,
      surOrdonnance: _surOrdonnance,
      nomUnite: _nomUnite.text,
      plaquettesParBoite: _avecPlaquettes ? _entier(_plaquettes) : null,
      unitesParPlaquetteOuBoite: _entier(_unites) ?? 1,
      uniteVente: _modesDisponibles.contains(_uniteVente)
          ? _uniteVente
          : UniteVente.boite,
      devise: _devise,
      prixVenteBoite: parserMontant(_prixBoite.text) ?? 0,
      prixVentePlaquette: _avecPlaquettes && _ventePlaquette
          ? parserMontant(_prixPlaquette.text)
          : null,
      prixVenteUnite: _venteDetail ? parserMontant(_prixUnite.text) : null,
      seuilAlerteStock: _entier(_seuil) ?? 0,
    );
    setState(() => _envoi = true);
    try {
      await ref
          .read(catalogueServiceProvider)
          .enregistrer(fiche, id: _produit?.id);
      rafraichirCatalogue(ref);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(t.ficheEnregistre)));
      context.go('/products');
    } on ProduitInvalideException catch (e) {
      _message(t.motifProduit(e.motif));
    } catch (e) {
      _message(t.erreur(e));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  Future<void> _supprimer() async {
    final t = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(t.ficheConfirmerSuppression(_produit!.designation)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.boutonAnnuler),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.ficheSupprimer),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await ref.read(catalogueServiceProvider).supprimerProduit(_produit!.id);
    rafraichirCatalogue(ref);
    if (mounted) context.go('/products');
  }

  void _message(String texte) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  /// « 1 boîte = 3 plaquettes = 30 comprimés »
  String _resume(AppLocalizations t) {
    final unite = _nomUnite.text.trim().isEmpty
        ? 'unité'
        : _nomUnite.text.trim();
    final parUnite = _entier(_unites) ?? 0;
    if (_avecPlaquettes) {
      final pl = _entier(_plaquettes) ?? 0;
      final total = pl * parUnite;
      return t.resumeBoite(
        '${t.quantitePlaquettes(pl)} = $total ${pluraliserUnite(unite, total)}',
      );
    }
    return t.resumeBoite('$parUnite ${pluraliserUnite(unite, parUnite)}');
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final peutSupprimer = ref
        .watch(authControllerProvider)
        .peut(Permission.supprimer);

    String? obligatoire(String? v) =>
        (v == null || v.trim().isEmpty) ? t.erreurDesignationVide : null;
    String? entierPositif(String? v, {bool facultatif = false}) {
      if ((v == null || v.trim().isEmpty) && facultatif) return null;
      final n = int.tryParse(v?.trim() ?? '');
      return (n == null || n < 1) ? t.erreurNombreInvalide : null;
    }

    String? montant(String? v) {
      if (v == null || v.trim().isEmpty) return null;
      return parserMontant(v) == null ? t.erreurMontantInvalide : null;
    }

    final chiffres = [FilteringTextInputFormatter.digitsOnly];
    const clavierMontant = TextInputType.numberWithOptions(decimal: true);
    Widget section(String titre) => Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Text(titre, style: theme.textTheme.titleLarge),
    );
    const espace = SizedBox(height: 16);

    return Form(
      key: _cle,
      child: ListView(
        key: const ValueKey('fiche-liste'),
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
          Text(
            _produit == null ? t.ficheTitreNouveau : t.ficheTitreModifier,
            style: theme.textTheme.headlineSmall,
          ),

          // ───────────── Identification ─────────────
          section(t.ficheSectionIdentification),
          TextFormField(
            key: const ValueKey('fiche-designation'),
            controller: _designation,
            autofocus: _produit == null,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: t.champDesignation),
            validator: obligatoire,
          ),
          espace,
          DropdownButtonFormField<String?>(
            key: const ValueKey('fiche-categorie'),
            initialValue: _categorieId,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.champCategorie),
            items: [
              DropdownMenuItem(value: null, child: Text(t.aucuneCategorie)),
              for (final c in widget.chargement.categories)
                DropdownMenuItem(value: c.id, child: Text(c.nom)),
            ],
            onChanged: (id) => setState(() => _categorieId = id),
          ),
          espace,
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: const ValueKey('fiche-forme'),
                  controller: _forme,
                  decoration: InputDecoration(labelText: t.champForme),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  key: const ValueKey('fiche-dosage'),
                  controller: _dosage,
                  decoration: InputDecoration(labelText: t.champDosage),
                ),
              ),
            ],
          ),
          espace,
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  key: const ValueKey('fiche-reference'),
                  controller: _reference,
                  decoration: InputDecoration(labelText: t.champReference),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  key: const ValueKey('fiche-code-barre'),
                  controller: _codeBarre,
                  decoration: InputDecoration(labelText: t.champCodeBarre),
                ),
              ),
            ],
          ),
          CheckboxListTile(
            key: const ValueKey('fiche-ordonnance'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _surOrdonnance,
            onChanged: (v) => setState(() => _surOrdonnance = v ?? false),
            title: Text(t.champSurOrdonnance),
          ),

          // ───────────── Conditionnement ─────────────
          section(t.ficheSectionConditionnement),
          TextFormField(
            key: const ValueKey('fiche-nom-unite'),
            controller: _nomUnite,
            decoration: InputDecoration(labelText: t.champNomUnite),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final u in _unitesCourantes)
                ChoiceChip(
                  label: Text(u),
                  selected: _nomUnite.text.trim() == u,
                  onSelected: (_) => setState(() => _nomUnite.text = u),
                ),
            ],
          ),
          CheckboxListTile(
            key: const ValueKey('fiche-avec-plaquettes'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _avecPlaquettes,
            onChanged: (v) => setState(() => _avecPlaquettes = v ?? false),
            title: Text(t.champAvecPlaquettes),
          ),
          Row(
            children: [
              if (_avecPlaquettes) ...[
                Expanded(
                  child: TextFormField(
                    key: const ValueKey('fiche-plaquettes'),
                    controller: _plaquettes,
                    keyboardType: TextInputType.number,
                    inputFormatters: chiffres,
                    decoration: InputDecoration(
                      labelText: t.champPlaquettesParBoite,
                    ),
                    validator: entierPositif,
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: TextFormField(
                  key: const ValueKey('fiche-unites'),
                  controller: _unites,
                  keyboardType: TextInputType.number,
                  inputFormatters: chiffres,
                  decoration: InputDecoration(
                    labelText: _avecPlaquettes
                        ? t.champUnitesParPlaquette
                        : t.champUnitesParBoite,
                  ),
                  validator: entierPositif,
                  onChanged: (_) => setState(() {}),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _resume(t),
            key: const ValueKey('fiche-resume-conditionnement'),
            style: theme.textTheme.titleMedium,
          ),

          // ───────────── Prix ─────────────
          section(t.ficheSectionPrix),
          Text(t.champDevise),
          const SizedBox(height: 8),
          SegmentedButton<Devise>(
            segments: const [
              ButtonSegment(value: Devise.usd, label: Text('USD (\$)')),
              ButtonSegment(value: Devise.cdf, label: Text('CDF (FC)')),
            ],
            selected: {_devise},
            onSelectionChanged: (s) => setState(() => _devise = s.first),
          ),
          espace,
          TextFormField(
            key: const ValueKey('fiche-prix-boite'),
            controller: _prixBoite,
            keyboardType: clavierMontant,
            decoration: InputDecoration(
              labelText: t.champPrixBoite,
              suffixText: _devise == Devise.usd ? '\$' : 'FC',
            ),
            validator: montant,
          ),
          if (_avecPlaquettes) ...[
            CheckboxListTile(
              key: const ValueKey('fiche-vente-plaquette'),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _ventePlaquette,
              onChanged: (v) => setState(() => _ventePlaquette = v ?? false),
              title: Text(t.champVentePlaquette),
            ),
            if (_ventePlaquette)
              TextFormField(
                key: const ValueKey('fiche-prix-plaquette'),
                controller: _prixPlaquette,
                keyboardType: clavierMontant,
                decoration: InputDecoration(
                  labelText: t.champPrixPlaquette,
                  suffixText: _devise == Devise.usd ? '\$' : 'FC',
                ),
                validator: montant,
              ),
          ],
          CheckboxListTile(
            key: const ValueKey('fiche-vente-detail'),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _venteDetail,
            onChanged: (v) => setState(() => _venteDetail = v ?? false),
            title: Text(t.champVenteDetail),
          ),
          if (_venteDetail)
            TextFormField(
              key: const ValueKey('fiche-prix-unite'),
              controller: _prixUnite,
              keyboardType: clavierMontant,
              decoration: InputDecoration(
                labelText: t.champPrixUnite,
                suffixText: _devise == Devise.usd ? '\$' : 'FC',
              ),
              validator: montant,
            ),
          espace,
          DropdownButtonFormField<UniteVente>(
            key: ValueKey('fiche-unite-vente-${_modesDisponibles.length}'),
            initialValue: _modesDisponibles.contains(_uniteVente)
                ? _uniteVente
                : UniteVente.boite,
            decoration: InputDecoration(labelText: t.champUniteVente),
            items: [
              for (final m in _modesDisponibles)
                DropdownMenuItem(value: m, child: Text(t.uniteDeVente(m))),
            ],
            onChanged: (m) => setState(() => _uniteVente = m ?? _uniteVente),
          ),
          espace,
          TextFormField(
            key: const ValueKey('fiche-seuil'),
            controller: _seuil,
            keyboardType: TextInputType.number,
            inputFormatters: chiffres,
            decoration: InputDecoration(labelText: t.champSeuil),
          ),

          // ───────────── Stock (lecture seule) ─────────────
          if (_produit != null) ...[
            section(t.ficheSectionStock),
            Text(
              t.ficheStockTotal(t.quantite(widget.chargement.stock, _produit!)),
              style: theme.textTheme.titleMedium,
            ),
            if (widget.chargement.lots.isEmpty)
              Text(t.ficheAucunLot)
            else
              for (final lot in widget.chargement.lots)
                LotAlerte(
                  key: ValueKey('fiche-lot-${lot.id}'),
                  etat: etatPeremption(lot.dateExpiration),
                  child: ListTile(
                    title: Text(
                      t.ficheLot(
                        lot.numeroLot ?? '—',
                        formaterDate(lot.dateExpiration),
                        t.quantite(lot.quantiteRestanteUnites, _produit!),
                      ),
                    ),
                    subtitle: switch (etatPeremption(lot.dateExpiration)) {
                      EtatPeremption.perime => Text(t.lotPerimeBloque),
                      EtatPeremption.bientot => Text(
                        t.lotExpireDans(
                          joursAvantExpiration(lot.dateExpiration),
                        ),
                      ),
                      EtatPeremption.normal => null,
                    },
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => context.go('/purchases/lots/${lot.id}'),
                  ),
                ),
          ],

          const SizedBox(height: 32),
          FilledButton.icon(
            key: const ValueKey('fiche-enregistrer'),
            onPressed: _envoi ? null : _enregistrer,
            icon: const Icon(Icons.save_outlined),
            label: Text(t.boutonEnregistrer),
          ),
          if (_produit != null && peutSupprimer) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const ValueKey('fiche-supprimer'),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(color: theme.colorScheme.error, width: 2),
              ),
              onPressed: _supprimer,
              icon: const Icon(Icons.delete_outline),
              label: Text(t.ficheSupprimer),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
