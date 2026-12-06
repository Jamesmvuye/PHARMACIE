import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/widgets/champ_pin.dart';
import 'package:pharmagest/core/widgets/page_centree.dart';
import 'package:pharmagest/features/auth/data/auth_service.dart';
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

final _utilisateursActifsProvider =
    FutureProvider.autoDispose<List<Utilisateur>>(
      (ref) => ref.watch(appDatabaseProvider).utilisateursDao.listerActifs(),
    );

/// Connexion rapide : on touche son nom, puis on tape son PIN.
/// Aucune connexion internet nécessaire.
class ConnexionPage extends ConsumerStatefulWidget {
  const ConnexionPage({super.key});

  @override
  ConsumerState<ConnexionPage> createState() => _ConnexionPageState();
}

class _ConnexionPageState extends ConsumerState<ConnexionPage> {
  final _formulaire = GlobalKey<FormState>();
  final _pin = TextEditingController();
  Utilisateur? _choisi;
  String? _erreur;
  bool _envoi = false;

  @override
  void dispose() {
    _pin.dispose();
    super.dispose();
  }

  void _choisir(Utilisateur? u) => setState(() {
    _choisi = u;
    _erreur = null;
    _pin.clear();
  });

  Future<void> _valider() async {
    final u = _choisi;
    if (u == null || _envoi || !_formulaire.currentState!.validate()) return;
    setState(() => _envoi = true);
    final t = AppLocalizations.of(context);
    final resultat = await ref
        .read(authControllerProvider.notifier)
        .connecter(u.id, _pin.text);
    if (!mounted) return;
    setState(() {
      _envoi = false;
      _pin.clear();
      _erreur = switch (resultat) {
        ConnexionReussie() => null,
        PinIncorrect(:final essaisRestants) => t.connexionPinIncorrect(
          essaisRestants,
        ),
        CompteBloque(:final attente) => t.connexionBloquee(
          attente.inSeconds.clamp(1, 3600),
        ),
        UtilisateurIndisponible() => t.connexionIndisponible,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final utilisateurs = ref.watch(_utilisateursActifsProvider);

    return PageCentree(
      child: _choisi == null
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  t.connexionTitre,
                  style: theme.textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                ...utilisateurs.when(
                  loading: () => [
                    const Center(child: CircularProgressIndicator()),
                  ],
                  error: (e, _) => [Text(t.erreur(e))],
                  data: (liste) => liste.isEmpty
                      ? [Text(t.connexionAucunUtilisateur)]
                      : [
                          for (final u in liste)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: OutlinedButton(
                                key: ValueKey('utilisateur-${u.nom}'),
                                onPressed: () => _choisir(u),
                                style: OutlinedButton.styleFrom(
                                  minimumSize: const Size.fromHeight(72),
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 20,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(Icons.person_outline, size: 32),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(u.nom),
                                          Text(
                                            t.role(u.role),
                                            style: theme.textTheme.bodyMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                ),
              ],
            )
          : Form(
              key: _formulaire,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.lock_outline, size: 56),
                  const SizedBox(height: 8),
                  Text(
                    _choisi!.nom,
                    style: theme.textTheme.headlineMedium,
                    textAlign: TextAlign.center,
                  ),
                  Text(t.role(_choisi!.role), textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  ChampPin(
                    key: const ValueKey('champ-pin-connexion'),
                    controller: _pin,
                    label: t.connexionSaisirPin,
                    autofocus: true,
                    onSubmitted: (_) => _valider(),
                  ),
                  if (_erreur != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      _erreur!,
                      key: const ValueKey('erreur-connexion'),
                      style: TextStyle(
                        color: theme.colorScheme.error,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const ValueKey('bouton-connexion'),
                    onPressed: _envoi ? null : _valider,
                    child: Text(t.boutonValider),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => _choisir(null),
                    child: Text(t.connexionAutreUtilisateur),
                  ),
                ],
              ),
            ),
    );
  }
}
