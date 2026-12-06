import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/exceptions.dart';
import 'package:pharmagest/core/router/redirection.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/alerts/presentation/marquage.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/licence/presentation/compteur_ventes.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/sales/data/caisse_service.dart';
import 'package:pharmagest/features/sales/domain/panier.dart';
import 'package:pharmagest/features/sales/presentation/libelles_ventes.dart';
import 'package:pharmagest/features/sales/presentation/paiement_dialog.dart';
import 'package:pharmagest/features/sales/presentation/providers.dart';
import 'package:pharmagest/features/sales/presentation/recu_actions.dart';
import 'package:pharmagest/features/sales/presentation/taux_dialog.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

const double _largeurDeuxColonnes = 900;

/// CAISSE : recherche (désignation ou code-barres), panier en USD et CDF,
/// encaissement. Pensée pour le comptoir : clavier d'abord, gros boutons.
class SalesPage extends ConsumerStatefulWidget {
  const SalesPage({super.key});

  @override
  ConsumerState<SalesPage> createState() => _SalesPageState();
}

class _SalesPageState extends ConsumerState<SalesPage> {
  final _recherche = TextEditingController();
  final _focusRecherche = FocusNode();
  Timer? _delai;
  List<(Produit, int)> _resultats = const [];
  final List<LignePanier> _lignes = [];

  /// Stock disponible (unités) des produits du panier.
  final Map<String, int> _stocks = {};

  /// Expiration du prochain lot vendu (FEFO) : bordure rouge si ≤ 3 mois.
  Map<String, DateTime> _expirations = const {};
  bool _envoi = false;
  bool _tauxDemande = false;

  AppDatabase get _db => ref.read(appDatabaseProvider);

  @override
  void dispose() {
    _delai?.cancel();
    _recherche.dispose();
    _focusRecherche.dispose();
    super.dispose();
  }

  void _message(String texte) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texte)));

  // ───────────────────────── Taux du jour ─────────────────────────

  Future<void> _demanderTaux({bool premiere = true}) async {
    final caisse = ref.read(caisseServiceProvider);
    final dernier = await caisse.dernierTaux();
    if (!mounted) return;
    final taux = await saisirTaux(
      context,
      initial: dernier,
      premiereVente: premiere,
    );
    if (taux == null) return;
    await caisse.definirTauxDuJour(taux);
    ref.invalidate(tauxDuJourProvider);
  }

  // ─────────────────────────── Recherche ──────────────────────────

  void _surSaisie(String texte) {
    _delai?.cancel();
    _delai = Timer(const Duration(milliseconds: 200), () => _chercher(texte));
  }

  Future<void> _chercher(String texte) async {
    final t = texte.trim();
    if (t.isEmpty) {
      if (mounted) setState(() => _resultats = const []);
      return;
    }
    final produits = await _db.produitsDao.rechercher(t, limite: 12);
    final parCode = await _db.produitsDao.parCodeBarre(t);
    final tous = [?parCode, ...produits.where((p) => p.id != parCode?.id)];
    final avecStock = [
      for (final p in tous) (p, await _db.stockDao.stockProduit(p.id)),
    ];
    final expirations = await _db.stockDao.prochainesExpirations();
    if (mounted && _recherche.text.trim() == t) {
      setState(() {
        _resultats = avecStock;
        _expirations = expirations;
      });
    }
  }

  /// Entrée (ou douchette code-barres, qui envoie « Entrée ») : un code-barres
  /// connu ajoute le produit ; sinon le premier résultat.
  Future<void> _surEntree(String texte) async {
    final t = texte.trim();
    if (t.isEmpty) return;
    final parCode = await _db.produitsDao.parCodeBarre(t);
    if (parCode != null) return _ajouter(parCode);
    await _chercher(t);
    if (_resultats.isNotEmpty) await _ajouter(_resultats.first.$1);
  }

  Future<void> _ajouter(Produit p) async {
    final stock = await _db.stockDao.stockProduit(p.id);
    final expirations = await _db.stockDao.prochainesExpirations();
    setState(() {
      _expirations = expirations;
      _stocks[p.id] = stock;
      final mode = modeParDefaut(p);
      final i = _lignes.indexWhere(
        (l) => l.produit.id == p.id && l.mode == mode,
      );
      if (i >= 0) {
        _lignes[i] = _lignes[i].avecQuantite(_lignes[i].quantite + 1);
      } else {
        _lignes.add(LignePanier.pour(p, mode: mode));
      }
      _recherche.clear();
      _resultats = const [];
    });
    _focusRecherche.requestFocus();
  }

  // ─────────────────────────── Panier ─────────────────────────────

  bool _stockInsuffisant(String produitId) =>
      (unitesParProduit(_lignes)[produitId] ?? 0) > (_stocks[produitId] ?? 0);

  Future<void> _encaisser(double? taux) async {
    final t = AppLocalizations.of(context);
    final vendeur = ref.read(authControllerProvider).utilisateur;
    if (vendeur == null || _lignes.isEmpty) return;
    if (taux == null) return _demanderTaux();
    final probleme = _lignes
        .where((l) => _stockInsuffisant(l.produit.id))
        .firstOrNull;
    if (probleme != null) {
      return _message(
        t.caisseStockInsuffisant(
          probleme.produit.designation,
          t.quantite(_stocks[probleme.produit.id] ?? 0, probleme.produit),
        ),
      );
    }
    try {
      CaisseService.verifier(
        _lignes,
        const Encaissement(mode: ModePaiement.especes, devise: Devise.usd),
        role: vendeur.role,
      );
    } on VenteRefuseeException catch (e) {
      return _message(t.motifCaisse(e));
    }

    final encaissement = await demanderEncaissement(
      context,
      totaux: totauxPanier(_lignes, taux),
      ordonnance: contientOrdonnance(_lignes),
    );
    if (encaissement == null || !mounted) return;

    setState(() => _envoi = true);
    try {
      final vente = await ref
          .read(caisseServiceProvider)
          .valider(
            lignes: List.of(_lignes),
            encaissement: encaissement,
            taux: taux,
            vendeur: vendeur,
          );
      if (!mounted) return;
      setState(() {
        _lignes.clear();
        _stocks.clear();
      });
      rafraichirVentes(ref);
      await _venteTerminee(vente);
    } on StockInsuffisantException catch (e) {
      _message(t.stockInsuffisant(e, null));
    } on LicenceRequiseException catch (e) {
      await _licenceRequise(e);
    } on VenteRefuseeException catch (e) {
      _message(t.motifCaisse(e));
    } catch (e) {
      _message(t.caisseEchec(t.erreur(e)));
    } finally {
      if (mounted) setState(() => _envoi = false);
      _focusRecherche.requestFocus();
    }
  }

  Future<void> _venteTerminee(Vente vente) async {
    final t = AppLocalizations.of(context);
    final config = await ref.read(impressionServiceProvider).config();
    if (!mounted) return;
    if (config.configuree && config.impressionAuto) {
      await imprimerRecu(context, ref, vente.id);
    }
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('dialogue-vente-terminee'),
        title: Text(t.venteEnregistree(vente.numero)),
        content: Text(
          t.venteEnregistreeTotal(formaterMontant(vente.total, vente.devise)),
        ),
        actions: [
          TextButton(
            key: const ValueKey('recu-apercu'),
            onPressed: () => afficherApercu(ctx, ref, vente.id),
            child: Text(t.recuApercu),
          ),
          if (config.configuree)
            OutlinedButton.icon(
              key: const ValueKey('recu-imprimer'),
              onPressed: () => imprimerRecu(ctx, ref, vente.id),
              icon: const Icon(Icons.print),
              label: Text(t.recuImprimer),
            ),
          FilledButton(
            key: const ValueKey('vente-nouvelle'),
            autofocus: true,
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.venteNouvelle),
          ),
        ],
      ),
    );
  }

  Future<void> _licenceRequise(LicenceRequiseException e) {
    final t = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('dialogue-licence'),
        icon: const Icon(Icons.verified_outlined, size: 40),
        title: Text(t.licenceTitre),
        content: Text(t.licenceMessage(quotaVentesGratuitParMois)),
        actions: [
          if (ref.read(authControllerProvider).peut(Permission.gererLicence))
            TextButton(
              key: const ValueKey('dialogue-licence-activer'),
              onPressed: () {
                Navigator.of(ctx).pop();
                context.go(Chemins.licence);
              },
              child: Text(t.licenceActiver),
            ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.boutonFermer),
          ),
        ],
      ),
    );
  }

  // ─────────────────────────── Interface ──────────────────────────

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    final etatTaux = ref.watch(tauxDuJourProvider);
    final taux = etatTaux.value;

    // Pas de taux aujourd'hui : on le demande avant la première vente.
    if (etatTaux.hasValue && taux == null && !_tauxDemande) {
      _tauxDemande = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _demanderTaux();
      });
    }

    final entete = Wrap(
      spacing: 12,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(t.caisseTitre, style: Theme.of(context).textTheme.headlineSmall),
        ActionChip(
          key: const ValueKey('caisse-taux'),
          avatar: Icon(
            taux == null
                ? Icons.warning_amber_rounded
                : Icons.currency_exchange,
          ),
          label: Text(
            taux == null ? t.tauxASaisir : t.tauxAffiche(formaterTaux(taux)),
          ),
          onPressed: taux == null || auth.peut(Permission.finances)
              ? () => _demanderTaux(premiere: taux == null)
              : null,
        ),
        OutlinedButton.icon(
          key: const ValueKey('bouton-ventes-jour'),
          onPressed: () => context.go('/sales/ventes'),
          icon: const Icon(Icons.receipt_long),
          label: Text(t.ventesDuJour),
        ),
        if (auth.peut(Permission.clotureCaisse))
          OutlinedButton.icon(
            key: const ValueKey('bouton-cloture'),
            onPressed: () => context.go('/sales/cloture'),
            icon: const Icon(Icons.lock_clock_outlined),
            label: Text(t.clotureTitre),
          ),
        if (auth.peut(Permission.encaissement))
          OutlinedButton.icon(
            key: const ValueKey('bouton-dettes'),
            onPressed: () => context.go('/sales/dettes'),
            icon: const Icon(Icons.account_balance_wallet_outlined),
            label: Text(t.dettesTitre),
          ),
        const CompteurVentesGratuites(compact: true),
      ],
    );

    final recherche = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          key: const ValueKey('caisse-recherche'),
          controller: _recherche,
          focusNode: _focusRecherche,
          autofocus: true,
          onChanged: (v) {
            setState(() {});
            _surSaisie(v);
          },
          onSubmitted: _surEntree,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: t.caisseRecherche,
            prefixIcon: const Icon(Icons.qr_code_scanner),
            suffixIcon: _recherche.text.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Icons.clear),
                    onPressed: () => setState(() {
                      _recherche.clear();
                      _resultats = const [];
                    }),
                  ),
          ),
        ),
        for (final (p, stock) in _resultats)
          _Resultat(
            produit: p,
            stock: stock,
            expiration: _expirations[p.id],
            onTap: () => _ajouter(p),
          ),
        if (_recherche.text.trim().isNotEmpty && _resultats.isEmpty)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(t.caisseAucunProduit),
          ),
      ],
    );

    final peutModifierPrix = auth.peut(Permission.modifierPrixVente);
    final panier = _lignes.isEmpty
        ? Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(t.caissePanierVide, textAlign: TextAlign.center),
            ),
          )
        : ListView(
            key: const ValueKey('caisse-panier'),
            padding: const EdgeInsets.only(bottom: 8),
            children: [
              if (contientOrdonnance(_lignes))
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: AvertissementOrdonnance(
                    key: const ValueKey('caisse-ordonnance'),
                    texte: t.ordonnanceAvertissement,
                  ),
                ),
              for (var i = 0; i < _lignes.length; i++)
                _LignePanierVue(
                  index: i,
                  ligne: _lignes[i],
                  stock: _stocks[_lignes[i].produit.id] ?? 0,
                  expiration: _expirations[_lignes[i].produit.id],
                  stockInsuffisant: _stockInsuffisant(_lignes[i].produit.id),
                  peutModifierPrix: peutModifierPrix,
                  onChange: (l) => setState(() => _lignes[i] = l),
                  onRetirer: () => setState(() => _lignes.removeAt(i)),
                ),
            ],
          );

    final totaux = taux == null ? null : totauxPanier(_lignes, taux);
    final pied = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(height: 1),
        const SizedBox(height: 8),
        if (totaux != null) ...[
          Text(
            t.caisseTotal(formaterMontant(totaux.usd, Devise.usd)),
            key: const ValueKey('caisse-total-usd'),
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w800),
          ),
          Text(
            t.caisseTotalCdf(formaterMontant(totaux.cdf, Devise.cdf)),
            key: const ValueKey('caisse-total-cdf'),
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ] else
          Text(t.tauxASaisir),
        const SizedBox(height: 8),
        FilledButton.icon(
          key: const ValueKey('bouton-encaisser'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(64)),
          onPressed: _envoi || _lignes.isEmpty ? null : () => _encaisser(taux),
          icon: const Icon(Icons.payments_outlined),
          label: Text(t.caisseEncaisser, style: const TextStyle(fontSize: 20)),
        ),
      ],
    );

    return LayoutBuilder(
      builder: (context, c) {
        final large = c.maxWidth >= _largeurDeuxColonnes;
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              entete,
              const SizedBox(height: 12),
              Expanded(
                child: large
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 5,
                            child: SingleChildScrollView(child: recherche),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 6,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: panier),
                                pied,
                              ],
                            ),
                          ),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: c.maxHeight * 0.45,
                            ),
                            child: SingleChildScrollView(child: recherche),
                          ),
                          const SizedBox(height: 8),
                          Expanded(child: panier),
                          pied,
                        ],
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Bordure rouge : le prochain lot vendu expire dans 3 mois ou moins.
final _bordureRouge = RoundedRectangleBorder(
  side: const BorderSide(color: rougeAlerte, width: 2),
  borderRadius: BorderRadius.circular(12),
);

/// Un produit trouvé : désignation, stock, prix ; un clic l'ajoute.
class _Resultat extends StatelessWidget {
  const _Resultat({
    required this.produit,
    required this.stock,
    required this.onTap,
    this.expiration,
  });

  final Produit produit;
  final int stock;
  final VoidCallback onTap;
  final DateTime? expiration;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final erreur = Theme.of(context).colorScheme.error;
    final p = produit;
    final details = [
      [p.forme, p.dosage].whereType<String>().join(' '),
      t.prixDeVente(p).join(' · '),
    ].where((s) => s.isNotEmpty).join(' — ');
    final bientot =
        expiration != null &&
        etatPeremption(expiration!) == EtatPeremption.bientot;
    return Card(
      shape: bientot ? _bordureRouge : null,
      child: ListTile(
        key: ValueKey('caisse-produit-${p.id}'),
        onTap: stock > 0 ? onTap : null,
        title: Row(
          children: [
            Flexible(
              child: Text(
                p.designation,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            if (p.surOrdonnance) ...[
              const SizedBox(width: 8),
              Text(
                t.ordonnanceBadge,
                style: const TextStyle(
                  color: AvertissementOrdonnance.couleur,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ],
        ),
        subtitle: Text(
          '${details.isEmpty ? '' : '$details\n'}'
          '${t.colStock} : ${t.quantite(stock, p)}'
          '${bientot ? ' · ${t.caisseExpireLe(formaterDate(expiration!))}' : ''}',
          style: TextStyle(color: stock > 0 ? null : erreur),
        ),
        isThreeLine: details.isNotEmpty,
        trailing: Icon(
          Icons.add_circle,
          size: 32,
          color: stock > 0 ? null : erreur,
        ),
      ),
    );
  }
}

/// Une ligne du panier : mode (boîte / plaquette / détail), quantité, prix.
class _LignePanierVue extends StatelessWidget {
  const _LignePanierVue({
    required this.index,
    required this.ligne,
    required this.stock,
    required this.stockInsuffisant,
    required this.peutModifierPrix,
    required this.onChange,
    required this.onRetirer,
    this.expiration,
  });

  final int index;
  final LignePanier ligne;
  final int stock;
  final DateTime? expiration;
  final bool stockInsuffisant;
  final bool peutModifierPrix;
  final ValueChanged<LignePanier> onChange;
  final VoidCallback onRetirer;

  Future<String?> _demander(
    BuildContext context,
    String titre,
    String initial, {
    bool decimal = false,
  }) {
    final t = AppLocalizations.of(context);
    final c = TextEditingController(text: initial);
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(titre),
        content: TextField(
          key: const ValueKey('saisie-nombre'),
          controller: c,
          autofocus: true,
          keyboardType: TextInputType.numberWithOptions(decimal: decimal),
          inputFormatters: decimal
              ? null
              : [FilteringTextInputFormatter.digitsOnly],
          onSubmitted: (v) => Navigator.of(ctx).pop(v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.boutonAnnuler),
          ),
          FilledButton(
            key: const ValueKey('saisie-nombre-valider'),
            onPressed: () => Navigator.of(ctx).pop(c.text),
            child: Text(t.boutonValider),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final erreur = Theme.of(context).colorScheme.error;
    final p = ligne.produit;
    final modes = modesCaisse(p);
    final i = index;
    final prix = formaterMontant(ligne.prixUnitaire, ligne.devisePrix);

    final bientot =
        expiration != null &&
        etatPeremption(expiration!) == EtatPeremption.bientot;
    return Card(
      key: ValueKey('panier-$i'),
      shape: bientot ? _bordureRouge : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    p.designation,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (p.surOrdonnance)
                  const Icon(
                    Icons.warning_amber_rounded,
                    color: AvertissementOrdonnance.couleur,
                  ),
                IconButton(
                  key: ValueKey('panier-$i-retirer'),
                  tooltip: t.caisseRetirer,
                  icon: const Icon(Icons.close),
                  onPressed: onRetirer,
                ),
              ],
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (modes.length > 1)
                  for (final m in modes)
                    ChoiceChip(
                      key: ValueKey('panier-$i-mode-${m.code}'),
                      label: Text(t.modeCaisse(m, p)),
                      selected: ligne.mode == m,
                      onSelected: (_) => onChange(ligne.avecMode(m)),
                    ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  key: ValueKey('panier-$i-moins'),
                  icon: const Icon(Icons.remove_circle_outline, size: 30),
                  onPressed: ligne.quantite > 1
                      ? () => onChange(ligne.avecQuantite(ligne.quantite - 1))
                      : null,
                ),
                InkWell(
                  key: ValueKey('panier-$i-quantite'),
                  onTap: () async {
                    final v = await _demander(
                      context,
                      t.caisseQuantite,
                      '${ligne.quantite}',
                    );
                    final n = int.tryParse(v ?? '');
                    if (n != null && n > 0) onChange(ligne.avecQuantite(n));
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      '${ligne.quantite}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                IconButton(
                  key: ValueKey('panier-$i-plus'),
                  icon: const Icon(Icons.add_circle_outline, size: 30),
                  onPressed: () =>
                      onChange(ligne.avecQuantite(ligne.quantite + 1)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    ligne.sansPrix
                        ? t.caissePrixManquant
                        : '× $prix = ${formaterMontant(ligne.quantite * ligne.prixUnitaire, ligne.devisePrix)}',
                    key: ValueKey('panier-$i-total'),
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: ligne.sansPrix ? erreur : null,
                    ),
                  ),
                ),
                if (peutModifierPrix)
                  IconButton(
                    key: ValueKey('panier-$i-prix'),
                    tooltip: t.caisseModifierPrix,
                    icon: const Icon(Icons.edit_outlined),
                    onPressed: () async {
                      final v = await _demander(
                        context,
                        t.caisseNouveauPrix(t.modeCaisse(ligne.mode, p)),
                        montantPourSaisie(ligne.prixUnitaire),
                        decimal: true,
                      );
                      final c = parserMontant(v ?? '');
                      if (c != null) onChange(ligne.avecPrix(c));
                    },
                  ),
              ],
            ),
            if (ligne.prixModifie)
              Text(
                t.caissePrixModifie,
                style: const TextStyle(color: AvertissementOrdonnance.couleur),
              ),
            if (stockInsuffisant)
              Text(
                t.caisseStockDispo(t.quantite(stock, p)),
                key: ValueKey('panier-$i-stock'),
                style: TextStyle(color: erreur, fontWeight: FontWeight.w700),
              ),
          ],
        ),
      ),
    );
  }
}
