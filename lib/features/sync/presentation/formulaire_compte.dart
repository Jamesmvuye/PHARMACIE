import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/sync/compte_distant.dart';
import 'package:pharmagest/core/sync/serveur_sync.dart';
import 'package:pharmagest/core/sync/sync_controller.dart';
import 'package:pharmagest/core/sync/sync_service.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

extension LibellesSync on AppLocalizations {
  String erreurSync(Object e) => switch (e) {
    CompteException(:final motif) => switch (motif) {
      MotifCompte.indisponible => erreurCompteIndisponible,
      MotifCompte.identifiantsInvalides => erreurIdentifiants,
      MotifCompte.confirmationEmail => erreurConfirmationEmail,
      MotifCompte.motDePasseTropCourt => erreurMotDePasseCourt,
      MotifCompte.nonConnecte => erreurNonConnecte,
    },
    LiaisonRefuseeException(:final motif) => switch (motif) {
      MotifLiaison.pharmacieAbsente => erreurPharmacieAbsente,
      MotifLiaison.compteAutrePharmacie => erreurCompteAutrePharmacie,
      MotifLiaison.appareilNonVide => erreurAppareilNonVide,
      MotifLiaison.aucuneSauvegarde => erreurAucuneSauvegarde,
    },
    ServeurInjoignable() => erreurHorsLigne,
    ServeurRefus(:final message) => erreurServeurRefus(message),
    _ => erreur(e),
  };
}

/// E-mail + mot de passe du compte en ligne. [creation] : affiche aussi
/// « Créer un compte » (liaison depuis la pharmacie).
class FormulaireCompte extends ConsumerStatefulWidget {
  const FormulaireCompte({
    super.key,
    required this.onConnecte,
    this.creation = false,
  });

  final VoidCallback onConnecte;
  final bool creation;

  @override
  ConsumerState<FormulaireCompte> createState() => _FormulaireCompteState();
}

class _FormulaireCompteState extends ConsumerState<FormulaireCompte> {
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  bool _envoi = false;
  String? _erreur;

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _envoyer({required bool creer}) async {
    final t = AppLocalizations.of(context);
    if (_email.text.trim().isEmpty || _motDePasse.text.isEmpty) {
      setState(() => _erreur = t.erreurChampObligatoire);
      return;
    }
    setState(() {
      _envoi = true;
      _erreur = null;
    });
    final compte = ref.read(compteDistantProvider);
    try {
      if (creer) {
        await compte.creerCompte(_email.text, _motDePasse.text);
      } else {
        await compte.connecter(_email.text, _motDePasse.text);
      }
      if (mounted) widget.onConnecte();
    } on Exception catch (e) {
      if (mounted) setState(() => _erreur = t.erreurSync(e));
    } finally {
      if (mounted) setState(() => _envoi = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AutofillGroup(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: const ValueKey('champ-email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(labelText: t.champEmail),
          ),
          const SizedBox(height: 16),
          TextField(
            key: const ValueKey('champ-mot-de-passe'),
            controller: _motDePasse,
            obscureText: true,
            autofillHints: const [AutofillHints.password],
            decoration: InputDecoration(labelText: t.champMotDePasse),
            onSubmitted: (_) => _envoyer(creer: false),
          ),
          if (_erreur != null) ...[
            const SizedBox(height: 12),
            Text(
              _erreur!,
              key: const ValueKey('erreur-compte'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
          const SizedBox(height: 16),
          FilledButton(
            key: const ValueKey('bouton-se-connecter'),
            onPressed: _envoi ? null : () => _envoyer(creer: false),
            child: Text(t.compteSeConnecter),
          ),
          if (widget.creation) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              key: const ValueKey('bouton-creer-compte-en-ligne'),
              onPressed: _envoi ? null : () => _envoyer(creer: true),
              child: Text(t.compteCreer),
            ),
          ],
        ],
      ),
    );
  }
}
