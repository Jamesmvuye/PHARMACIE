import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/purchases/presentation/libelles_achats.dart';
import 'package:pharmagest/features/sales/data/caisse_service.dart';
import 'package:pharmagest/features/sales/data/ventes_service.dart';
import 'package:pharmagest/features/sales/presentation/libelles_ventes.dart';
import 'package:pharmagest/features/sales/presentation/providers.dart';
import 'package:pharmagest/features/sales/presentation/recu_actions.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Détail d'une vente : articles, paiement, ordonnance ; réimpression ;
/// annulation (propriétaire ou gérant, motif obligatoire).
class VenteDetailPage extends ConsumerWidget {
  const VenteDetailPage({super.key, required this.venteId});

  final String venteId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final detail = ref.watch(detailVenteProvider(venteId));
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => context.go('/sales/ventes'),
                icon: const Icon(Icons.arrow_back),
                label: Text(t.ventesDuJour),
              ),
            ),
            ...detail.when(
              loading: () => [const Center(child: CircularProgressIndicator())],
              error: (e, _) => [Text(t.erreur(e))],
              data: (d) => d == null
                  ? [Text(t.venteIntrouvable)]
                  : [_Contenu(detail: d)],
            ),
          ],
        ),
      ),
    );
  }
}

class _Contenu extends ConsumerWidget {
  const _Contenu({required this.detail});
  final VenteDetaillee detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final erreur = theme.colorScheme.error;
    final v = detail.vente;
    final annulee = v.statut == StatutVente.annulee;
    final peutAnnuler =
        !annulee &&
        ref.watch(authControllerProvider).peut(Permission.annulerVente);
    final autre = v.devise == Devise.usd ? Devise.cdf : Devise.usd;

    Widget info(String libelle, String valeur, {Key? key}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 180,
            child: Text(
              libelle,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(child: Text(valeur, key: key)),
        ],
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.venteTitre(v.numero), style: theme.textTheme.headlineSmall),
        if (annulee) ...[
          const SizedBox(height: 12),
          Container(
            key: const ValueKey('vente-annulee'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: erreur, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              t.venteAnnuleeMotif(v.motifAnnulation ?? '—'),
              style: TextStyle(color: erreur, fontWeight: FontWeight.w700),
            ),
          ),
        ],
        const SizedBox(height: 12),
        info(t.recuDate, formaterDateHeure(v.date)),
        info(t.recuVendeur, detail.vendeur ?? '—'),
        info(t.recuPaiement, t.modePaiement(v.modePaiement)),
        if (v.referencePaiement != null)
          info(t.recuReference, v.referencePaiement!),
        if (detail.client != null) info(t.recuClient, detail.client!.nom),
        if (v.nomPatient != null) info(t.recuPatient, v.nomPatient!),
        if (v.nomPrescripteur != null)
          info(t.recuPrescripteur, v.nomPrescripteur!),
        const Divider(height: 24),
        for (final a in detail.articles)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(a.produit.designation),
            subtitle: Text(
              '${a.quantite} ${t.uniteRecu(a.mode, a.produit, a.quantite)} × '
              '${formaterMontant(a.prixUnitaire, v.devise)}',
            ),
            trailing: Text(
              formaterMontant(a.total, v.devise),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        const Divider(height: 24),
        Text(
          t.caisseTotal(formaterMontant(v.total, v.devise)),
          key: const ValueKey('vente-total'),
          style: theme.textTheme.titleLarge,
        ),
        Text(
          '${t.recuSoit} ${formaterMontant(convertir(v.total, v.devise, autre, v.tauxDuJour), autre)}'
          ' · ${formaterTaux(v.tauxDuJour)}',
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              key: const ValueKey('vente-reimprimer'),
              onPressed: () => imprimerRecu(context, ref, v.id),
              icon: const Icon(Icons.print),
              label: Text(t.recuImprimer),
            ),
            OutlinedButton.icon(
              key: const ValueKey('vente-apercu'),
              onPressed: () => afficherApercu(context, ref, v.id),
              icon: const Icon(Icons.receipt_long),
              label: Text(t.recuApercu),
            ),
            if (peutAnnuler)
              FilledButton.icon(
                key: const ValueKey('vente-annuler'),
                style: FilledButton.styleFrom(backgroundColor: erreur),
                onPressed: () => _annuler(context, ref),
                icon: const Icon(Icons.undo),
                label: Text(t.venteAnnuler),
              ),
          ],
        ),
      ],
    );
  }

  Future<void> _annuler(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final messager = ScaffoldMessenger.of(context);
    final acteur = ref.read(authControllerProvider).utilisateur;
    if (acteur == null) return;
    final motif = await showDialog<String>(
      context: context,
      builder: (_) => _DialogueAnnulation(numero: detail.vente.numero),
    );
    if (motif == null) return;
    try {
      await ref
          .read(caisseServiceProvider)
          .annuler(venteId: detail.vente.id, motif: motif, acteur: acteur);
      rafraichirVentes(ref);
      messager.showSnackBar(SnackBar(content: Text(t.venteAnnuleeOk)));
    } on VenteRefuseeException catch (e) {
      messager.showSnackBar(SnackBar(content: Text(t.motifCaisse(e))));
    } catch (e) {
      messager.showSnackBar(SnackBar(content: Text(t.erreur(e))));
    }
  }
}

/// Motif d'annulation obligatoire.
class _DialogueAnnulation extends StatefulWidget {
  const _DialogueAnnulation({required this.numero});
  final String numero;

  @override
  State<_DialogueAnnulation> createState() => _DialogueAnnulationState();
}

class _DialogueAnnulationState extends State<_DialogueAnnulation> {
  final _motif = TextEditingController();
  bool _essaye = false;

  @override
  void dispose() {
    _motif.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final erreur = Theme.of(context).colorScheme.error;
    final vide = _motif.text.trim().isEmpty;
    return AlertDialog(
      title: Text(t.venteAnnuler),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(t.annulationConfirmation(widget.numero)),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('annulation-motif'),
            controller: _motif,
            autofocus: true,
            maxLines: 2,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: t.annulationMotif,
              errorText: _essaye && vide ? t.annulationMotifObligatoire : null,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.boutonAnnuler),
        ),
        FilledButton(
          key: const ValueKey('annulation-confirmer'),
          style: FilledButton.styleFrom(backgroundColor: erreur),
          onPressed: () {
            if (_motif.text.trim().isEmpty) {
              setState(() => _essaye = true);
              return;
            }
            Navigator.of(context).pop(_motif.text.trim());
          },
          child: Text(t.annulationConfirmer),
        ),
      ],
    );
  }
}
