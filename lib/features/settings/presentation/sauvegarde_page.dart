import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as chemin;
import 'package:pharmagest/features/auth/presentation/auth_controller.dart';
import 'package:pharmagest/features/auth/presentation/libelles.dart';
import 'package:pharmagest/features/finance/presentation/providers.dart';
import 'package:pharmagest/features/settings/data/sauvegarde_service.dart';
import 'package:pharmagest/features/settings/presentation/providers.dart';
import 'package:pharmagest/features/settings/presentation/settings_page.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

extension LibellesSauvegarde on AppLocalizations {
  String erreurSauvegarde(Object e) => switch (e) {
    SauvegardeRefuseeException(:final motif) => switch (motif) {
      MotifSauvegarde.interdite => sauvegardeErreurInterdite,
      MotifSauvegarde.fichierInvalide => sauvegardeErreurFichier,
      MotifSauvegarde.pasPharmaGest => sauvegardeErreurPasPharmaGest,
      MotifSauvegarde.versionPlusRecente => sauvegardeErreurVersion,
    },
    _ => erreur(e),
  };
}

/// Paramètres › Sauvegarde manuelle (propriétaire) : copie complète des
/// données dans un fichier, et restauration depuis un tel fichier.
class SauvegardePage extends ConsumerStatefulWidget {
  const SauvegardePage({super.key});

  @override
  ConsumerState<SauvegardePage> createState() => _SauvegardePageState();
}

class _SauvegardePageState extends ConsumerState<SauvegardePage> {
  bool _occupe = false;
  bool _enAttente = false;
  String? _erreur;

  @override
  void initState() {
    super.initState();
    _lireEtat();
  }

  Future<void> _lireEtat() async {
    final base = await ref.read(cheminBaseProvider)();
    if (mounted) setState(() => _enAttente = restaurationEnAttente(base));
  }

  Future<T?> _travail<T>(Future<T> Function() f) async {
    setState(() {
      _occupe = true;
      _erreur = null;
    });
    try {
      return await f();
    } on Exception catch (e) {
      if (mounted) {
        setState(
          () => _erreur = AppLocalizations.of(context).erreurSauvegarde(e),
        );
      }
      return null;
    } finally {
      if (mounted) setState(() => _occupe = false);
    }
  }

  Future<void> _exporter() async {
    final t = AppLocalizations.of(context);
    final acteur = ref.read(authControllerProvider).utilisateur;
    if (acteur == null) return;
    final messager = ScaffoldMessenger.of(context);
    final enregistrer = ref.read(enregistrerFichierProvider);
    final ok = await _travail(() async {
      final dossier = Directory.systemTemp.createTempSync('pgsauv');
      try {
        final nom = nomFichierSauvegarde(DateTime.now());
        final fichier = await ref
            .read(sauvegardeServiceProvider)
            .exporter(chemin.join(dossier.path, nom), acteur: acteur);
        return await enregistrer(
          nom,
          await File(fichier).readAsBytes(),
          'application/octet-stream',
        );
      } finally {
        dossier.deleteSync(recursive: true);
      }
    });
    if (ok ?? false) {
      messager.showSnackBar(SnackBar(content: Text(t.sauvegardeExportee)));
    }
  }

  Future<void> _restaurer() async {
    final t = AppLocalizations.of(context);
    final acteur = ref.read(authControllerProvider).utilisateur;
    if (acteur == null) return;
    final choisi = await ref.read(choisirSauvegardeProvider)();
    if (choisi == null || !mounted) return;
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: const Icon(Icons.warning_amber, size: 40),
        title: Text(t.sauvegardeRestaurerTitre),
        content: Text(t.sauvegardeRestaurerConfirmation(choisi.$1)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(t.boutonAnnuler),
          ),
          FilledButton(
            key: const ValueKey('confirmer-restauration'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(t.sauvegardeRestaurer),
          ),
        ],
      ),
    );
    if (confirme != true || !mounted) return;
    final base = await ref.read(cheminBaseProvider)();
    final apercu = await _travail(() async {
      final dossier = Directory.systemTemp.createTempSync('pgsauv');
      try {
        final source = File(
          chemin.join(dossier.path, 'source.$extensionSauvegarde'),
        )..writeAsBytesSync(choisi.$2);
        return await ref
            .read(sauvegardeServiceProvider)
            .preparerRestauration(
              source.path,
              cheminBase: base,
              acteur: acteur,
            );
      } finally {
        dossier.deleteSync(recursive: true);
      }
    });
    if (apercu == null || !mounted) return;
    setState(() => _enAttente = true);
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        key: const ValueKey('restauration-prete'),
        icon: const Icon(Icons.restart_alt, size: 40),
        title: Text(t.sauvegardePreteTitre),
        content: Text(
          t.sauvegardePrete(
            apercu.nomPharmacie,
            apercu.nombreProduits,
            apercu.nombreVentes,
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(t.boutonFermer),
          ),
        ],
      ),
    );
  }

  Future<void> _annulerRestauration() async {
    annulerRestaurationEnAttente(await ref.read(cheminBaseProvider)());
    if (mounted) setState(() => _enAttente = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const RetourParametres(),
        Text(t.sauvegardeTitre, style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(t.sauvegardeIntro),
        const SizedBox(height: 16),
        if (_enAttente)
          Card(
            key: const ValueKey('restauration-en-attente'),
            color: theme.colorScheme.tertiaryContainer,
            child: ListTile(
              leading: const Icon(Icons.restart_alt, size: 32),
              title: Text(t.sauvegardeEnAttente),
              trailing: TextButton(
                onPressed: _occupe ? null : _annulerRestauration,
                child: Text(t.boutonAnnuler),
              ),
            ),
          ),
        Card(
          child: ListTile(
            key: const ValueKey('sauvegarde-exporter'),
            leading: const Icon(Icons.save_alt, size: 32),
            title: Text(t.sauvegardeExporter),
            subtitle: Text(t.sauvegardeExporterAide),
            enabled: !_occupe,
            onTap: _exporter,
          ),
        ),
        Card(
          child: ListTile(
            key: const ValueKey('sauvegarde-restaurer'),
            leading: const Icon(Icons.settings_backup_restore, size: 32),
            title: Text(t.sauvegardeRestaurer),
            subtitle: Text(t.sauvegardeRestaurerAide),
            enabled: !_occupe,
            onTap: _restaurer,
          ),
        ),
        if (_occupe) ...[
          const SizedBox(height: 16),
          const Center(child: CircularProgressIndicator()),
        ],
        if (_erreur != null) ...[
          const SizedBox(height: 12),
          Text(
            _erreur!,
            key: const ValueKey('erreur-sauvegarde'),
            style: TextStyle(color: theme.colorScheme.error),
          ),
        ],
      ],
    );
  }
}
