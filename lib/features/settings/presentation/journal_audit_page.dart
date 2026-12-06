import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/dates.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/settings/presentation/settings_page.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Nombre maximal d'opérations affichées (téléphones modestes).
const int _limite = 200;

String _deux(int n) => n.toString().padLeft(2, '0');
String _date(DateTime d) => '${_deux(d.day)}/${_deux(d.month)}/${d.year}';
String _dateHeure(DateTime d) =>
    '${_date(d)} ${_deux(d.hour)}:${_deux(d.minute)}';

/// Journal d'audit (propriétaire et gérant), filtrable par date et
/// par utilisateur.
class JournalAuditPage extends ConsumerStatefulWidget {
  const JournalAuditPage({super.key});

  @override
  ConsumerState<JournalAuditPage> createState() => _JournalAuditPageState();
}

class _JournalAuditPageState extends ConsumerState<JournalAuditPage> {
  DateTime? _du;
  DateTime? _au;
  String? _utilisateurId;
  late Future<List<EntreeAudit>> _entrees;
  late final Future<List<Utilisateur>> _utilisateurs;

  AppDatabase get _db => ref.read(appDatabaseProvider);

  @override
  void initState() {
    super.initState();
    _utilisateurs = _db.utilisateursDao.listerTous();
    _charger();
  }

  void _charger() {
    _entrees = _db.journalAuditDao.rechercher(
      du: _du == null ? null : debutDuJour(_du!),
      avant: _au == null ? null : debutDuJourSuivant(_au!),
      utilisateurId: _utilisateurId,
      limite: _limite,
    );
  }

  void _filtrer(VoidCallback changement) => setState(() {
    changement();
    _charger();
  });

  Future<void> _choisirDate({required bool debut}) async {
    final maintenant = DateTime.now();
    final choix = await showDatePicker(
      context: context,
      initialDate: (debut ? _du : _au) ?? maintenant,
      firstDate: DateTime(2020),
      lastDate: maintenant,
    );
    if (choix == null) return;
    _filtrer(() => debut ? _du = choix : _au = choix);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return FutureBuilder<List<Utilisateur>>(
      future: _utilisateurs,
      builder: (context, snapUtilisateurs) {
        final utilisateurs = snapUtilisateurs.data ?? const <Utilisateur>[];
        final noms = {for (final u in utilisateurs) u.id: u.nom};

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const RetourParametres(),
            const SizedBox(height: 8),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                OutlinedButton.icon(
                  key: const ValueKey('filtre-du'),
                  onPressed: () => _choisirDate(debut: true),
                  icon: const Icon(Icons.event),
                  label: Text(
                    '${t.journalDu} ${_du == null ? '…' : _date(_du!)}',
                  ),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('filtre-au'),
                  onPressed: () => _choisirDate(debut: false),
                  icon: const Icon(Icons.event),
                  label: Text(
                    '${t.journalAu} ${_au == null ? '…' : _date(_au!)}',
                  ),
                ),
                SizedBox(
                  width: 260,
                  child: DropdownButtonFormField<String?>(
                    key: const ValueKey('filtre-utilisateur'),
                    initialValue: _utilisateurId,
                    decoration: InputDecoration(
                      labelText: t.journalUtilisateur,
                    ),
                    items: [
                      DropdownMenuItem(value: null, child: Text(t.journalTous)),
                      for (final u in utilisateurs)
                        DropdownMenuItem(value: u.id, child: Text(u.nom)),
                    ],
                    onChanged: (id) => _filtrer(() => _utilisateurId = id),
                  ),
                ),
                TextButton(
                  onPressed: () => _filtrer(() {
                    _du = null;
                    _au = null;
                    _utilisateurId = null;
                  }),
                  child: Text(t.journalReinitialiser),
                ),
              ],
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<EntreeAudit>>(
              future: _entrees,
              builder: (context, snap) {
                if (snap.hasError) return Text(t.erreur(snap.error!));
                if (!snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                final entrees = snap.data!;
                if (entrees.isEmpty) return Text(t.journalAucuneEntree);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (entrees.length >= _limite)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Text(t.journalLimite(_limite)),
                      ),
                    for (final e in entrees)
                      _CarteAudit(
                        entree: e,
                        auteur: e.utilisateurId == null
                            ? t.journalSysteme
                            : (noms[e.utilisateurId] ?? '?'),
                      ),
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _CarteAudit extends StatelessWidget {
  const _CarteAudit({required this.entree, required this.auteur});

  final EntreeAudit entree;
  final String auteur;

  /// JSON → « clé : valeur · clé : valeur » (lisible sans outil).
  static String? _lisible(String? json) {
    if (json == null) return null;
    try {
      final valeur = jsonDecode(json);
      if (valeur is Map) {
        return valeur.entries.map((e) => '${e.key} : ${e.value}').join(' · ');
      }
      return '$valeur';
    } on FormatException {
      return json;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final avant = _lisible(entree.ancienneValeur);
    final apres = _lisible(entree.nouvelleValeur);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${t.actionAudit(entree.action)} — ${entree.nomTable}',
              style: theme.textTheme.titleMedium,
            ),
            Text('${_dateHeure(entree.date)} · $auteur'),
            if (avant != null)
              Text(
                '${t.journalAvant} : $avant',
                style: theme.textTheme.bodySmall,
              ),
            if (apres != null)
              Text(
                '${t.journalApres} : $apres',
                style: theme.textTheme.bodySmall,
              ),
          ],
        ),
      ),
    );
  }
}
