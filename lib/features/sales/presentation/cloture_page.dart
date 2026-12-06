import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/alerts/presentation/marquage.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/purchases/presentation/libelles_achats.dart';
import 'package:pharmagest/features/sales/data/cloture_service.dart';
import 'package:pharmagest/features/sales/domain/ticket_cloture.dart';
import 'package:pharmagest/features/sales/presentation/libelles_ventes.dart';
import 'package:pharmagest/features/sales/presentation/providers.dart';
import 'package:pharmagest/features/sales/presentation/recu_actions.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

Color? _couleurEcart(int ecart) =>
    ecart < 0 ? rougeAlerte : (ecart > 0 ? orangeStockBas : null);

/// Ticket de clôture (chiffres figés), pour impression ou aperçu.
ConstructeurTicket ticketDeCloture(
  WidgetRef ref,
  AppLocalizations t,
  ClotureCaisse c,
  String? caissier,
) => (largeur) async {
  final p = await ref.read(appDatabaseProvider).parametresDao.obtenir();
  return ticketCloture(
    cloture: c,
    pharmacie: p?.nomPharmacie ?? 'PharmaGest',
    caissier: caissier,
    libelles: t.libellesCloture,
    largeur: largeur,
  );
};

/// Clôture de caisse : argent compté (USD et CDF) face au montant attendu
/// (espèces seulement), écart, enregistrement DÉFINITIF, ticket.
class CloturePage extends ConsumerStatefulWidget {
  const CloturePage({super.key});

  @override
  ConsumerState<CloturePage> createState() => _CloturePageState();
}

class _CloturePageState extends ConsumerState<CloturePage> {
  final _usd = TextEditingController();
  final _cdf = TextEditingController();
  final _commentaire = TextEditingController();
  bool _envoi = false;

  @override
  void dispose() {
    _usd.dispose();
    _cdf.dispose();
    _commentaire.dispose();
    super.dispose();
  }

  /// Champ vide = 0 compté ; illisible = null.
  int? _lire(TextEditingController c) =>
      c.text.trim().isEmpty ? 0 : parserMontant(c.text);

  Future<void> _cloturer(EtatCaisse etat) async {
    final t = AppLocalizations.of(context);
    final messager = ScaffoldMessenger.of(context);
    final acteur = ref.read(authControllerProvider).utilisateur;
    final usd = _lire(_usd);
    final cdf = _lire(_cdf);
    if (acteur == null) return;
    if (usd == null || cdf == null) {
      messager.showSnackBar(SnackBar(content: Text(t.clotureMontantInvalide)));
      return;
    }
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.clotureConfirmerTitre),
        content: Text(
          t.clotureConfirmerTexte(
            formaterMontant(usd, Devise.usd),
            formaterMontant(cdf, Devise.cdf),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.boutonAnnuler),
          ),
          FilledButton(
            key: const ValueKey('cloture-confirmer'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.clotureValider),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _envoi = true);
    try {
      final c = await ref
          .read(clotureServiceProvider)
          .cloturer(
            acteur: acteur,
            compteUsd: usd,
            compteCdf: cdf,
            commentaire: _commentaire.text,
          );
      _usd.clear();
      _cdf.clear();
      _commentaire.clear();
      ref.invalidate(etatCaisseProvider);
      ref.invalidate(historiqueCloturesProvider);
      if (!mounted) return;
      final config = await ref.read(impressionServiceProvider).config();
      if (!mounted) return;
      if (config.configuree) {
        await imprimerTicket(
          context,
          ref,
          ticketDeCloture(ref, t, c, acteur.nom),
        );
      }
      if (!mounted) return;
      await _terminee(c, acteur.nom, imprimante: config.configuree);
    } catch (e) {
      messager.showSnackBar(SnackBar(content: Text(t.erreur(e))));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  Future<void> _terminee(
    ClotureCaisse c,
    String caissier, {
    required bool imprimante,
  }) {
    final t = AppLocalizations.of(context);
    return showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('dialogue-cloture-terminee'),
        title: Text(t.clotureEnregistree),
        content: Text(
          '${t.clotureEcartUsd(formaterEcart(c.ecartUsd, Devise.usd))}\n'
          '${t.clotureEcartCdf(formaterEcart(c.ecartCdf, Devise.cdf))}',
        ),
        actions: [
          TextButton(
            key: const ValueKey('cloture-apercu'),
            onPressed: () =>
                afficherTicket(ctx, ref, ticketDeCloture(ref, t, c, caissier)),
            child: Text(t.recuApercu),
          ),
          if (imprimante)
            OutlinedButton.icon(
              key: const ValueKey('cloture-imprimer'),
              onPressed: () => imprimerTicket(
                ctx,
                ref,
                ticketDeCloture(ref, t, c, caissier),
              ),
              icon: const Icon(Icons.print),
              label: Text(t.clotureImprimer),
            ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.boutonFermer),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final etat = ref.watch(etatCaisseProvider);
    final historique = ref.watch(historiqueCloturesProvider);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 760),
        child: ListView(
          key: const ValueKey('cloture-liste'),
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.go('/sales'),
                icon: const Icon(Icons.arrow_back),
                label: Text(t.retourCaisse),
              ),
            ),
            Text(t.clotureTitre, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 8),
            ...etat.when(
              loading: () => [const Center(child: CircularProgressIndicator())],
              error: (e, _) => [Text(t.erreur(e))],
              data: (e) => [_formulaire(context, e)],
            ),
            const SizedBox(height: 32),
            Text(t.clotureHistorique, style: theme.textTheme.titleLarge),
            ...historique.when(
              loading: () => [const LinearProgressIndicator()],
              error: (e, _) => [Text(t.erreur(e))],
              data: (liste) => liste.isEmpty
                  ? [Text(t.clotureAucune)]
                  : [
                      for (final (c, nom) in liste)
                        ListTile(
                          key: ValueKey('cloture-${c.id}'),
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.lock_outline),
                          title: Text(
                            '${formaterDateHeure(c.date)} — ${nom ?? '—'}',
                          ),
                          subtitle: Text(
                            '${t.clotureEcartUsd(formaterEcart(c.ecartUsd, Devise.usd))} · '
                            '${t.clotureEcartCdf(formaterEcart(c.ecartCdf, Devise.cdf))}',
                          ),
                          trailing: Wrap(
                            children: [
                              IconButton(
                                tooltip: t.recuApercu,
                                icon: const Icon(Icons.receipt_long),
                                onPressed: () => afficherTicket(
                                  context,
                                  ref,
                                  ticketDeCloture(ref, t, c, nom),
                                ),
                              ),
                              IconButton(
                                tooltip: t.clotureImprimer,
                                icon: const Icon(Icons.print),
                                onPressed: () => imprimerTicket(
                                  context,
                                  ref,
                                  ticketDeCloture(ref, t, c, nom),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _formulaire(BuildContext context, EtatCaisse e) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final compte = {Devise.usd: _lire(_usd), Devise.cdf: _lire(_cdf)};

    Widget ligne(String gauche, String droite, {Key? key, TextStyle? style}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Row(
            children: [
              Expanded(child: Text(gauche)),
              Text(droite, key: key, style: style),
            ],
          ),
        );

    final mobile = [
      for (final m in e.mobileMoney.entries)
        for (final d in Devise.values)
          if ((m.value[d] ?? 0) != 0)
            ligne(t.modePaiement(m.key), formaterMontant(m.value[d]!, d)),
    ];
    final credit = [
      for (final d in Devise.values)
        if ((e.credit[d] ?? 0) != 0)
          ligne(t.paiementCredit, formaterMontant(e.credit[d]!, d)),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          t.cloturePeriode(formaterDateHeure(e.debut)),
          key: const ValueKey('cloture-periode'),
        ),
        Text(t.clotureVentes(e.nombreVentes, e.nombreAnnulees)),
        const SizedBox(height: 12),
        for (final d in Devise.values)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    d == Devise.usd ? t.clotureEspecesUsd : t.clotureEspecesCdf,
                    style: theme.textTheme.titleMedium,
                  ),
                  ligne(
                    t.clotureVentesEspeces,
                    formaterMontant(e.ventesEspeces[d] ?? 0, d),
                  ),
                  ligne(
                    t.clotureRemboursements,
                    formaterMontant(e.remboursementsEspeces[d] ?? 0, d),
                  ),
                  ligne(
                    t.clotureAttendu,
                    formaterMontant(e.attendu(d), d),
                    key: ValueKey('cloture-attendu-${d.code}'),
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    key: ValueKey('cloture-compte-${d.code}'),
                    controller: d == Devise.usd ? _usd : _cdf,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                    decoration: InputDecoration(
                      labelText: t.clotureCompte,
                      suffixText: d == Devise.usd ? '\$' : 'FC',
                    ),
                  ),
                  if (compte[d] != null)
                    ligne(
                      t.clotureEcart,
                      formaterEcart(compte[d]! - e.attendu(d), d),
                      key: ValueKey('cloture-ecart-${d.code}'),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: _couleurEcart(compte[d]! - e.attendu(d)),
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (mobile.isNotEmpty || credit.isNotEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(t.clotureHorsCaisse, style: theme.textTheme.titleMedium),
                  ...mobile,
                  ...credit,
                ],
              ),
            ),
          ),
        const SizedBox(height: 12),
        TextField(
          key: const ValueKey('cloture-commentaire'),
          controller: _commentaire,
          maxLines: 2,
          decoration: InputDecoration(labelText: t.clotureCommentaire),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          key: const ValueKey('cloture-valider'),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(60)),
          onPressed: _envoi ? null : () => _cloturer(e),
          icon: const Icon(Icons.lock_outline),
          label: Text(t.clotureValider),
        ),
        const SizedBox(height: 8),
        Text(t.clotureDefinitive),
      ],
    );
  }
}
