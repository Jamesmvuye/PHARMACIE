import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/sales/data/impression.dart';
import 'package:pharmagest/features/sales/domain/recu.dart';
import 'package:pharmagest/features/sales/presentation/libelles_ventes.dart';
import 'package:pharmagest/features/sales/presentation/providers.dart';
import 'package:pharmagest/features/settings/presentation/settings_page.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Imprimante de reçus de CET appareil : Bluetooth (Android) ou imprimante
/// installée (Windows, USB), 58 ou 80 mm. Réglage local, jamais synchronisé.
class ImprimantePage extends ConsumerStatefulWidget {
  const ImprimantePage({super.key});

  @override
  ConsumerState<ImprimantePage> createState() => _ImprimantePageState();
}

class _ImprimantePageState extends ConsumerState<ImprimantePage> {
  ConfigImprimante? _config;
  List<ImprimanteTrouvee> _trouvees = const [];
  bool _recherche = false;
  String? _erreurRecherche;

  @override
  void initState() {
    super.initState();
    ref.read(impressionServiceProvider).config().then((c) {
      if (mounted) setState(() => _config = c);
      if (c.type != TypeImprimante.aucune) _rechercher(c.type);
    });
  }

  ImpressionService get _service => ref.read(impressionServiceProvider);

  Future<void> _enregistrer(ConfigImprimante c) async {
    setState(() => _config = c);
    await _service.enregistrer(c);
    ref.invalidate(configImprimanteProvider);
  }

  Future<void> _rechercher(TypeImprimante type) async {
    setState(() {
      _recherche = true;
      _erreurRecherche = null;
    });
    try {
      final l = await _service.rechercher(type);
      if (mounted) setState(() => _trouvees = l);
    } catch (e) {
      if (mounted) setState(() => _erreurRecherche = '$e');
    } finally {
      if (mounted) setState(() => _recherche = false);
    }
  }

  Future<void> _testerImpression() async {
    final t = AppLocalizations.of(context);
    final messager = ScaffoldMessenger.of(context);
    final c = _config!;
    final p = await ref.read(appDatabaseProvider).parametresDao.obtenir();
    final recu = Recu(
      pharmacie: p?.nomPharmacie ?? 'PharmaGest',
      adresse: p?.adresse,
      telephone: p?.telephone,
      numero: 'TEST',
      date: DateTime.now(),
      articles: [
        ArticleRecu(
          designation: t.imprimanteArticleTest,
          quantite: 1,
          unite: t.recuBoite,
          prixUnitaire: 150,
          total: 150,
        ),
      ],
      total: 150,
      devise: Devise.usd,
      taux: 2800,
      modePaiement: t.paiementEspeces,
    );
    try {
      await _service.imprimer(
        mettreEnPage(recu, t.libellesRecu, largeur: c.largeur),
        avec: c,
      );
      messager.showSnackBar(SnackBar(content: Text(t.recuImprime)));
    } catch (e) {
      messager.showSnackBar(SnackBar(content: Text(t.recuEchec('$e'))));
    }
  }

  String _libelleType(AppLocalizations t, TypeImprimante type) =>
      switch (type) {
        TypeImprimante.aucune => t.imprimanteAucune,
        TypeImprimante.bluetooth => t.imprimanteBluetooth,
        TypeImprimante.windows => t.imprimanteWindows,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final c = _config;
    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const RetourParametres(),
            Text(t.parametresImprimante, style: theme.textTheme.headlineSmall),
            const SizedBox(height: 4),
            Text(t.imprimanteAide),
            const SizedBox(height: 16),
            if (c == null)
              const Center(child: CircularProgressIndicator())
            else ...[
              Text(t.imprimanteType, style: theme.textTheme.titleMedium),
              Wrap(
                spacing: 8,
                children: [
                  for (final type in typesDisponibles())
                    ChoiceChip(
                      key: ValueKey('imprimante-type-${type.code}'),
                      label: Text(_libelleType(t, type)),
                      selected: c.type == type,
                      onSelected: (_) {
                        _enregistrer(
                          ConfigImprimante(
                            type: type,
                            largeur: c.largeur,
                            accents: c.accents,
                            impressionAuto: c.impressionAuto,
                          ),
                        );
                        setState(() => _trouvees = const []);
                        if (type != TypeImprimante.aucune) _rechercher(type);
                      },
                    ),
                ],
              ),
              if (c.type != TypeImprimante.aucune) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        c.nom == null
                            ? t.imprimanteNonChoisie
                            : t.imprimanteChoisie(c.nom!),
                        key: const ValueKey('imprimante-choisie'),
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    TextButton.icon(
                      key: const ValueKey('imprimante-rechercher'),
                      onPressed: _recherche ? null : () => _rechercher(c.type),
                      icon: const Icon(Icons.refresh),
                      label: Text(t.imprimanteRechercher),
                    ),
                  ],
                ),
                if (_recherche) const LinearProgressIndicator(),
                if (_erreurRecherche != null)
                  Text(
                    _erreurRecherche!,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                if (!_recherche &&
                    _trouvees.isEmpty &&
                    _erreurRecherche == null)
                  Text(
                    c.type == TypeImprimante.bluetooth
                        ? t.imprimanteAucuneBluetooth
                        : t.imprimanteAucuneWindows,
                  ),
                RadioGroup<String>(
                  groupValue: c.adresse,
                  onChanged: (a) {
                    final i = _trouvees.firstWhere((x) => x.adresse == a);
                    _enregistrer(c.copie(adresse: i.adresse, nom: i.nom));
                  },
                  child: Column(
                    children: [
                      for (final i in _trouvees)
                        RadioListTile<String>(
                          key: ValueKey('imprimante-${i.adresse}'),
                          value: i.adresse,
                          title: Text(i.nom),
                          subtitle: i.nom == i.adresse ? null : Text(i.adresse),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(t.imprimanteLargeur, style: theme.textTheme.titleMedium),
                SegmentedButton<LargeurTicket>(
                  key: const ValueKey('imprimante-largeur'),
                  segments: const [
                    ButtonSegment(
                      value: LargeurTicket.mm58,
                      label: Text('58 mm'),
                    ),
                    ButtonSegment(
                      value: LargeurTicket.mm80,
                      label: Text('80 mm'),
                    ),
                  ],
                  selected: {c.largeur},
                  onSelectionChanged: (s) =>
                      _enregistrer(c.copie(largeur: s.first)),
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  key: const ValueKey('imprimante-auto'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.imprimanteAuto),
                  value: c.impressionAuto,
                  onChanged: (v) => _enregistrer(c.copie(impressionAuto: v)),
                ),
                SwitchListTile(
                  key: const ValueKey('imprimante-accents'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.imprimanteAccents),
                  subtitle: Text(t.imprimanteAccentsAide),
                  value: c.accents,
                  onChanged: (v) => _enregistrer(c.copie(accents: v)),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  key: const ValueKey('imprimante-test'),
                  onPressed: c.configuree ? _testerImpression : null,
                  icon: const Icon(Icons.print),
                  label: Text(t.imprimanteTest),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
