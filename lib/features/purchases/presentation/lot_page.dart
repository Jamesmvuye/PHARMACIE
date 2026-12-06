import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/purchases/data/historique_service.dart';
import 'package:pharmagest/features/purchases/presentation/libelles_achats.dart';
import 'package:pharmagest/features/purchases/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Détail d'un lot, avec « Retirer ce lot » (lot rappelé ou contrefait).
class LotPage extends ConsumerWidget {
  const LotPage({super.key, required this.lotId});

  final String lotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final detail = ref.watch(detailLotProvider(lotId));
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
                onPressed: () => context.go('/purchases'),
                icon: const Icon(Icons.arrow_back),
                label: Text(t.retourAchats),
              ),
            ),
            ...detail.when(
              loading: () => [const Center(child: CircularProgressIndicator())],
              error: (e, _) => [Text(t.erreur(e))],
              data: (d) =>
                  d == null ? [Text(t.lotIntrouvable)] : [_Contenu(detail: d)],
            ),
          ],
        ),
      ),
    );
  }
}

class _Contenu extends ConsumerWidget {
  const _Contenu({required this.detail});

  final DetailLot detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lot = detail.lot;
    final p = detail.produit;
    final erreur = theme.colorScheme.error;
    final n = DateTime.now();
    final expire = lot.dateExpiration.isBefore(
      DateTime(n.year, n.month, n.day),
    );
    final peutRetirer =
        !detail.retire &&
        ref.watch(authControllerProvider).peut(Permission.supprimer);

    Widget info(String libelle, String valeur, {Color? couleur, Key? key}) =>
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 220,
                child: Text(
                  libelle,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Expanded(
                child: Text(
                  valeur,
                  key: key,
                  style: TextStyle(color: couleur),
                ),
              ),
            ],
          ),
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(t.lotTitre(p.designation), style: theme.textTheme.headlineSmall),
        if (detail.retire) ...[
          const SizedBox(height: 12),
          Container(
            key: const ValueKey('lot-retire'),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: erreur, width: 2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              t.lotRetireLe(
                formaterDateHeure(lot.retireLe!),
                lot.motifRetrait ?? '—',
              ),
              style: TextStyle(color: erreur, fontWeight: FontWeight.w700),
            ),
          ),
        ],
        const SizedBox(height: 12),
        info(t.lotNumero, lot.numeroLot ?? '—'),
        info(
          t.colDateExpiration,
          expire
              ? t.lotExpire(formaterDate(lot.dateExpiration))
              : formaterDate(lot.dateExpiration),
          couleur: expire ? erreur : null,
        ),
        info(t.lotQuantiteAchetee, t.quantite(lot.quantiteInitialeUnites, p)),
        info(t.lotQuantiteVendue, t.quantite(detail.unitesVendues, p)),
        info(
          t.lotQuantiteRestante,
          t.quantite(lot.quantiteRestanteUnites, p),
          key: const ValueKey('lot-restant'),
        ),
        info(
          t.lotPrixAchat,
          t.prixParUnite(
            formaterMontant(lot.prixAchatUnitaire, lot.devise),
            p.nomUnite,
          ),
        ),
        info(t.colFournisseur, detail.fournisseur ?? '—'),
        info(
          t.lotDateAchat,
          detail.dateAchat == null
              ? t.lotStockInitial
              : formaterDateHeure(detail.dateAchat!),
        ),
        info(t.lotEnregistrePar, detail.utilisateur ?? '—'),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: () => context.go('/products/${p.id}'),
            icon: const Icon(Icons.medication_outlined),
            label: Text(t.lotVoirProduit),
          ),
        ),
        if (peutRetirer) ...[
          const SizedBox(height: 24),
          FilledButton.icon(
            key: const ValueKey('lot-retirer'),
            style: FilledButton.styleFrom(backgroundColor: erreur),
            onPressed: () => _retirer(context, ref),
            icon: const Icon(Icons.block),
            label: Text(t.lotRetirer),
          ),
          const SizedBox(height: 8),
          Text(t.lotRetirerAide),
        ],
      ],
    );
  }

  Future<void> _retirer(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final motif = await showDialog<String>(
      context: context,
      builder: (_) => _DialogueRetrait(
        quantite: t.quantite(detail.lot.quantiteRestanteUnites, detail.produit),
      ),
    );
    if (motif == null || !context.mounted) return;
    try {
      await ref
          .read(appDatabaseProvider)
          .lotsDao
          .retirerLot(detail.lot.id, motif: motif);
      rafraichirAchats(ref);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.lotRetireOk)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(t.erreur(e))));
      }
    }
  }
}

enum _Motif { rappel, contrefacon, autre }

/// Demande le motif du retrait (obligatoire). Retourne le motif complet.
class _DialogueRetrait extends StatefulWidget {
  const _DialogueRetrait({required this.quantite});
  final String quantite;

  @override
  State<_DialogueRetrait> createState() => _DialogueRetraitState();
}

class _DialogueRetraitState extends State<_DialogueRetrait> {
  _Motif? _motif;
  final _details = TextEditingController();
  bool _essaye = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  String? _texte(AppLocalizations t) {
    final details = _details.text.trim();
    final base = switch (_motif) {
      null => null,
      _Motif.rappel => t.motifRappel,
      _Motif.contrefacon => t.motifContrefacon,
      _Motif.autre => details.isEmpty ? null : details,
    };
    if (base == null) return null;
    return _motif != _Motif.autre && details.isNotEmpty
        ? '$base : $details'
        : base;
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final motif = _texte(t);
    return AlertDialog(
      title: Text(t.lotRetirer),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(t.lotRetirerConfirmation(widget.quantite)),
            const SizedBox(height: 12),
            RadioGroup<_Motif>(
              groupValue: _motif,
              onChanged: (m) => setState(() => _motif = m),
              child: Column(
                children: [
                  RadioListTile(
                    key: const ValueKey('motif-rappel'),
                    value: _Motif.rappel,
                    title: Text(t.motifRappel),
                  ),
                  RadioListTile(
                    key: const ValueKey('motif-contrefacon'),
                    value: _Motif.contrefacon,
                    title: Text(t.motifContrefacon),
                  ),
                  RadioListTile(
                    key: const ValueKey('motif-autre'),
                    value: _Motif.autre,
                    title: Text(t.motifAutre),
                  ),
                ],
              ),
            ),
            TextField(
              key: const ValueKey('retrait-details'),
              controller: _details,
              maxLines: 2,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: _motif == _Motif.autre
                    ? t.motifDetailsObligatoire
                    : t.motifDetails,
              ),
            ),
            if (_essaye && motif == null) ...[
              const SizedBox(height: 8),
              Text(
                t.motifObligatoire,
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
          key: const ValueKey('retrait-confirmer'),
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
          onPressed: () {
            if (motif == null) {
              setState(() => _essaye = true);
              return;
            }
            Navigator.of(context).pop(motif);
          },
          child: Text(t.lotRetirerConfirmer),
        ),
      ],
    );
  }
}
