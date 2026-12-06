import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/products/data/import_produits.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/products/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Lecture hors du fil d'affichage (gros fichiers Excel sur petit téléphone).
List<TableauImporte> _lire((String, Uint8List) fichier) =>
    lireFichier(fichier.$1, fichier.$2);

/// « A », « B », … « Z », « AA »…
String lettreColonne(int index) {
  var n = index + 1;
  var s = '';
  while (n > 0) {
    final r = (n - 1) % 26;
    s = String.fromCharCode(65 + r) + s;
    n = (n - 1) ~/ 26;
  }
  return s;
}

/// Import d'une liste de produits depuis Excel (.xlsx) ou CSV, avec écran
/// de correspondance des colonnes.
class ImportProduitsPage extends ConsumerStatefulWidget {
  const ImportProduitsPage({super.key});

  @override
  ConsumerState<ImportProduitsPage> createState() => _ImportProduitsPageState();
}

class _ImportProduitsPageState extends ConsumerState<ImportProduitsPage> {
  String? _nomFichier;
  List<TableauImporte> _feuilles = const [];
  int _feuille = 0;
  bool _entetes = true;
  Correspondance _correspondance = {};
  Devise _devise = Devise.usd;
  ModeDoublons _doublons = ModeDoublons.ignorer;
  AnalyseImport? _analyse;
  RapportImport? _rapport;
  String? _erreur;
  bool _occupe = false;

  TableauImporte? get _tableau =>
      _feuilles.isEmpty ? null : _feuilles[_feuille];

  Future<void> _choisirFichier() async {
    final t = AppLocalizations.of(context);
    final fichiers = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['xlsx', 'csv', 'txt'],
    );
    if (fichiers.isEmpty) return;
    setState(() {
      _occupe = true;
      _erreur = null;
      _rapport = null;
    });
    try {
      final f = fichiers.first;
      final feuilles = await compute(_lire, (f.name, await f.readAsBytes()));
      if (!mounted) return;
      setState(() {
        _nomFichier = f.name;
        _feuilles = feuilles;
        _feuille = 0;
        if (feuilles.isEmpty) _erreur = t.importFichierVide;
      });
      _deviner();
    } on FormatNonSupporteException {
      setState(() => _erreur = t.importFormatNonSupporte);
    } catch (e) {
      setState(() => _erreur = t.importFormatNonSupporte);
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  void _deviner() {
    final tableau = _tableau;
    if (tableau == null || tableau.lignes.isEmpty) return;
    setState(() {
      _correspondance = _entetes
          ? devinerCorrespondance(tableau.lignes.first)
          : {};
    });
    _analyser();
  }

  void _analyser() {
    final tableau = _tableau;
    setState(() {
      _analyse =
          tableau == null ||
              !_correspondance.containsKey(ChampImport.designation)
          ? null
          : analyserImport(
              tableau,
              _correspondance,
              premiereLigneEntetes: _entetes,
              deviseParDefaut: _devise,
            );
    });
  }

  Future<void> _importer() async {
    final analyse = _analyse;
    if (analyse == null || analyse.produits.isEmpty) return;
    setState(() => _occupe = true);
    try {
      final rapport = await importerProduits(
        ref.read(appDatabaseProvider),
        analyse.produits,
        doublons: _doublons,
      );
      rafraichirCatalogue(ref);
      if (mounted) setState(() => _rapport = rapport);
    } catch (e) {
      if (mounted) {
        setState(() => _erreur = AppLocalizations.of(context).erreur(e));
      }
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  /// Libellé d'une colonne : « Colonne B — Désignation ».
  String _libelleColonne(AppLocalizations t, int i) {
    final tableau = _tableau!;
    final exemple = tableau.lignes.isEmpty ? '' : tableau.cellule(0, i);
    final apercu = exemple.length > 30
        ? '${exemple.substring(0, 30)}…'
        : exemple;
    return apercu.isEmpty
        ? t.importColonne(lettreColonne(i))
        : '${t.importColonne(lettreColonne(i))} — $apercu';
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tableau = _tableau;
    final analyse = _analyse;

    return ListView(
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
        Text(t.importTitre, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 8),
        Text(t.importIntro),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton.icon(
              key: const ValueKey('import-choisir'),
              onPressed: _occupe ? null : _choisirFichier,
              icon: const Icon(Icons.folder_open),
              label: Text(
                _nomFichier == null ? t.importChoisir : t.importAutreFichier,
              ),
            ),
            if (_nomFichier != null)
              Text(_nomFichier!, style: theme.textTheme.titleMedium),
            if (_occupe) const CircularProgressIndicator(),
          ],
        ),
        if (_erreur != null) ...[
          const SizedBox(height: 12),
          Text(_erreur!, style: TextStyle(color: theme.colorScheme.error)),
        ],

        // ───────────── Rapport final ─────────────
        if (_rapport != null) ...[
          const SizedBox(height: 24),
          Card(
            color: const Color(0xFFE8F5EC),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(t.importTermine, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(
                    t.importRapport(
                      _rapport!.crees,
                      _rapport!.misAJour,
                      _rapport!.ignores,
                      _rapport!.categoriesCreees,
                    ),
                    key: const ValueKey('import-rapport'),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => context.go('/products'),
                    child: Text(t.importVoirProduits),
                  ),
                ],
              ),
            ),
          ),
        ],

        // ───────────── Correspondance ─────────────
        if (tableau != null && _rapport == null) ...[
          const SizedBox(height: 24),
          if (_feuilles.length > 1)
            DropdownButtonFormField<int>(
              initialValue: _feuille,
              decoration: InputDecoration(labelText: t.importFeuille),
              items: [
                for (var i = 0; i < _feuilles.length; i++)
                  DropdownMenuItem(value: i, child: Text(_feuilles[i].nom)),
              ],
              onChanged: (i) {
                setState(() => _feuille = i ?? 0);
                _deviner();
              },
            ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            value: _entetes,
            onChanged: (v) {
              setState(() => _entetes = v ?? true);
              _deviner();
            },
            title: Text(t.importEntetes),
          ),
          Text(t.importCorrespondance, style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final champ in ChampImport.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: DropdownButtonFormField<int?>(
                key: ValueKey(
                  'correspondance-${champ.name}-${_correspondance[champ]}-$_feuille-$_entetes',
                ),
                initialValue: _correspondance[champ],
                isExpanded: true,
                decoration: InputDecoration(
                  labelText: champ == ChampImport.designation
                      ? '${t.champImport(champ)} *'
                      : t.champImport(champ),
                ),
                items: [
                  DropdownMenuItem(value: null, child: Text(t.importIgnorer)),
                  for (var i = 0; i < tableau.nombreColonnes; i++)
                    DropdownMenuItem(
                      value: i,
                      child: Text(
                        _libelleColonne(t, i),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                ],
                onChanged: (i) {
                  setState(() {
                    _correspondance = {..._correspondance}..remove(champ);
                    if (i != null) {
                      // Une colonne ne sert qu'à un seul champ.
                      _correspondance.removeWhere((_, col) => col == i);
                      _correspondance[champ] = i;
                    }
                  });
                  _analyser();
                },
              ),
            ),
          const SizedBox(height: 16),
          Text(t.importDeviseDefaut),
          const SizedBox(height: 8),
          SegmentedButton<Devise>(
            segments: const [
              ButtonSegment(value: Devise.usd, label: Text('USD (\$)')),
              ButtonSegment(value: Devise.cdf, label: Text('CDF (FC)')),
            ],
            selected: {_devise},
            onSelectionChanged: (s) {
              setState(() => _devise = s.first);
              _analyser();
            },
          ),
          const SizedBox(height: 16),
          Text(t.importDoublons),
          RadioGroup<ModeDoublons>(
            groupValue: _doublons,
            onChanged: (m) => setState(() => _doublons = m ?? _doublons),
            child: Column(
              children: [
                RadioListTile<ModeDoublons>(
                  contentPadding: EdgeInsets.zero,
                  value: ModeDoublons.ignorer,
                  title: Text(t.importDoublonsIgnorer),
                ),
                RadioListTile<ModeDoublons>(
                  contentPadding: EdgeInsets.zero,
                  value: ModeDoublons.mettreAJour,
                  title: Text(t.importDoublonsMettreAJour),
                ),
              ],
            ),
          ),

          // ───────────── Aperçu et lancement ─────────────
          const SizedBox(height: 16),
          if (analyse == null)
            Text(
              t.importDesignationObligatoire,
              style: TextStyle(color: theme.colorScheme.error),
            )
          else ...[
            Text(
              t.importResume(analyse.produits.length, analyse.erreurs.length),
              key: const ValueKey('import-resume'),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(t.importApercu, style: theme.textTheme.titleLarge),
            for (final p in analyse.produits.take(5))
              Card(
                child: ListTile(
                  title: Text(p.designation),
                  subtitle: Text(
                    [
                      p.categorie,
                      [p.forme, p.dosage].whereType<String>().join(' '),
                      if (p.prixBoite != null)
                        formaterMontant(p.prixBoite!, p.devise),
                    ].where((s) => s != null && s.isNotEmpty).join(' · '),
                  ),
                ),
              ),
            if (analyse.erreurs.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(t.importErreursTitre, style: theme.textTheme.titleMedium),
              for (final e in analyse.erreurs.take(20))
                Text(
                  t.erreurImport(e),
                  style: TextStyle(color: theme.colorScheme.error),
                ),
              if (analyse.erreurs.length > 20) const Text('…'),
            ],
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const ValueKey('import-lancer'),
              onPressed: _occupe || analyse.produits.isEmpty ? null : _importer,
              icon: const Icon(Icons.download_done),
              label: Text(t.importLancer(analyse.produits.length)),
            ),
          ],
        ],
      ],
    );
  }
}
