import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/products/domain/conditionnement.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/purchases/data/achats_service.dart';
import 'package:pharmagest/features/purchases/domain/brouillon_achat.dart';
import 'package:pharmagest/features/purchases/presentation/libelles_achats.dart';
import 'package:pharmagest/features/purchases/presentation/ligne_achat_dialog.dart';
import 'package:pharmagest/features/purchases/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Saisie d'un achat : fournisseur, lignes, validation en une transaction.
class NouvelAchatPage extends ConsumerStatefulWidget {
  const NouvelAchatPage({super.key});

  @override
  ConsumerState<NouvelAchatPage> createState() => _NouvelAchatPageState();
}

class _NouvelAchatPageState extends ConsumerState<NouvelAchatPage> {
  final _commentaire = TextEditingController();
  final List<LigneBrouillon> _lignes = [];
  ChoixFournisseur? _fournisseur;
  bool _envoi = false;

  /// Devise proposée pour la prochaine ligne : celle de la dernière saisie.
  Devise get _deviseCourante =>
      _lignes.isEmpty ? Devise.usd : _lignes.last.devise;

  @override
  void dispose() {
    _commentaire.dispose();
    super.dispose();
  }

  void _message(String texte) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texte)));

  Future<void> _ajouterLigne() async {
    final l = await saisirLigneAchat(context, devise: _deviseCourante);
    if (l != null) setState(() => _lignes.add(l));
  }

  Future<void> _modifierLigne(int i) async {
    final l = await saisirLigneAchat(
      context,
      initiale: _lignes[i],
      devise: _lignes[i].devise,
    );
    if (l != null) setState(() => _lignes[i] = l);
  }

  Future<void> _nouveauFournisseur() async {
    final f = await showDialog<NouveauFournisseur>(
      context: context,
      builder: (_) => const _DialogueFournisseur(),
    );
    if (f != null) setState(() => _fournisseur = f);
  }

  Future<void> _valider() async {
    final t = AppLocalizations.of(context);
    setState(() => _envoi = true);
    try {
      await ref
          .read(achatsServiceProvider)
          .valider(
            lignes: List.of(_lignes),
            fournisseur: _fournisseur,
            commentaire: _commentaire.text,
          );
      if (!mounted) return;
      rafraichirAchats(ref);
      _message(t.achatEnregistre);
      context.go('/purchases');
    } on AchatInvalideException catch (e) {
      _message(t.motifAchat(e));
    } catch (e) {
      _message(t.achatEchec(t.erreur(e)));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const espace = SizedBox(height: 16);

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 820),
        child: ListView(
          key: const ValueKey('achat-liste'),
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
            Text(t.achatNouveau, style: theme.textTheme.headlineSmall),
            espace,

            // ── Fournisseur ──
            Text(t.achatSectionFournisseur, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            _choixFournisseur(t),
            espace,

            // ── Lignes ──
            Text(
              t.achatSectionLignes(_lignes.length),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            if (_lignes.isEmpty) Text(t.achatAucuneLigne),
            for (var i = 0; i < _lignes.length; i++)
              _CarteLigne(
                ligne: _lignes[i],
                index: i,
                onModifier: () => _modifierLigne(i),
                onSupprimer: () => setState(() => _lignes.removeAt(i)),
              ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                key: const ValueKey('bouton-ajouter-ligne'),
                onPressed: _ajouterLigne,
                icon: const Icon(Icons.add),
                label: Text(t.achatAjouterLigne),
              ),
            ),
            espace,
            Text(
              t.achatTotal(formaterTotaux(totauxDesLignes(_lignes))),
              key: const ValueKey('achat-total'),
              style: theme.textTheme.titleMedium,
            ),
            espace,
            TextField(
              key: const ValueKey('achat-commentaire'),
              controller: _commentaire,
              maxLines: 2,
              decoration: InputDecoration(labelText: t.achatCommentaire),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              key: const ValueKey('achat-valider'),
              onPressed: _envoi || _lignes.isEmpty ? null : _valider,
              icon: const Icon(Icons.check),
              label: Text(t.achatValider),
            ),
            const SizedBox(height: 8),
            Text(t.achatValiderAide),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _choixFournisseur(AppLocalizations t) {
    if (_fournisseur case NouveauFournisseur(:final nom)) {
      return Align(
        alignment: Alignment.centerLeft,
        child: InputChip(
          key: const ValueKey('achat-fournisseur-nouveau'),
          label: Text(t.fournisseurNouveauChoisi(nom)),
          onDeleted: () => setState(() => _fournisseur = null),
        ),
      );
    }
    final liste = ref.watch(fournisseursProvider).value ?? const [];
    final choisi = switch (_fournisseur) {
      FournisseurExistant(:final fournisseur) => fournisseur.id,
      _ => null,
    };
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 400, minWidth: 240),
          child: DropdownButtonFormField<String?>(
            key: ValueKey('achat-fournisseur-$choisi-${liste.length}'),
            initialValue: choisi,
            isExpanded: true,
            decoration: InputDecoration(labelText: t.achatFournisseur),
            items: [
              DropdownMenuItem(
                value: null,
                child: Text(t.achatSansFournisseur),
              ),
              for (final f in liste)
                DropdownMenuItem(value: f.id, child: Text(f.nom)),
            ],
            onChanged: (id) => setState(
              () => _fournisseur = id == null
                  ? null
                  : FournisseurExistant(liste.firstWhere((f) => f.id == id)),
            ),
          ),
        ),
        OutlinedButton.icon(
          key: const ValueKey('bouton-nouveau-fournisseur'),
          onPressed: _nouveauFournisseur,
          icon: const Icon(Icons.person_add_alt),
          label: Text(t.fournisseurNouveau),
        ),
      ],
    );
  }
}

/// Saisie d'un nouveau fournisseur (nom obligatoire).
class _DialogueFournisseur extends StatefulWidget {
  const _DialogueFournisseur();

  @override
  State<_DialogueFournisseur> createState() => _DialogueFournisseurState();
}

class _DialogueFournisseurState extends State<_DialogueFournisseur> {
  final _nom = TextEditingController();
  final _telephone = TextEditingController();
  bool _essaye = false;

  @override
  void dispose() {
    _nom.dispose();
    _telephone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(t.fournisseurNouveau),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const ValueKey('fournisseur-nom'),
            controller: _nom,
            autofocus: true,
            decoration: InputDecoration(
              labelText: t.fournisseurNom,
              errorText: _essaye && _nom.text.trim().isEmpty
                  ? t.erreurAchatNomFournisseur
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('fournisseur-telephone'),
            controller: _telephone,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: t.fournisseurTelephone),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.boutonAnnuler),
        ),
        FilledButton(
          key: const ValueKey('fournisseur-valider'),
          onPressed: () {
            if (_nom.text.trim().isEmpty) {
              setState(() => _essaye = true);
              return;
            }
            Navigator.of(context).pop(
              NouveauFournisseur(
                nom: _nom.text.trim(),
                telephone: _telephone.text.trim(),
              ),
            );
          },
          child: Text(t.boutonValider),
        ),
      ],
    );
  }
}

class _CarteLigne extends StatelessWidget {
  const _CarteLigne({
    required this.ligne,
    required this.index,
    required this.onModifier,
    required this.onSupprimer,
  });

  final LigneBrouillon ligne;
  final int index;
  final VoidCallback onModifier;
  final VoidCallback onSupprimer;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final nomUnite = ligne.produit?.nomUnite ?? 'unité';
    final unites = ligne.quantiteUnites;
    final quantite = ligne.enBoites
        ? '${t.quantiteBoites(ligne.quantite)} '
              '($unites ${pluraliserUnite(nomUnite, unites)})'
        : '$unites ${pluraliserUnite(nomUnite, unites)}';
    final prix = formaterMontant(ligne.prixSaisi, ligne.devise);
    final details = [
      quantite,
      ligne.enBoites ? t.prixParBoite(prix) : t.prixParUnite(prix, nomUnite),
      '${t.achatTotalLigne} ${formaterMontant(ligne.total, ligne.devise)}',
    ].join(' · ');
    final lot = [
      if (ligne.numeroLot != null) t.achatLot(ligne.numeroLot!),
      t.achatExpire(formaterDate(ligne.dateExpiration)),
    ].join(' · ');

    return Card(
      key: ValueKey('ligne-achat-$index'),
      child: ListTile(
        onTap: onModifier,
        title: Text(
          ligne.nouveauProduit == null
              ? ligne.designation
              : '${ligne.designation} (${t.achatProduitNouveau})',
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('$details\n$lot'),
        isThreeLine: true,
        trailing: IconButton(
          key: ValueKey('ligne-supprimer-$index'),
          tooltip: t.achatRetirerLigne,
          icon: const Icon(Icons.delete_outline),
          onPressed: onSupprimer,
        ),
      ),
    );
  }
}
