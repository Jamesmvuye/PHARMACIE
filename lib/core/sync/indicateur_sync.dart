import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/core/sync/sync_controller.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// « Hors ligne », « Synchronisation… », « À jour (il y a X min) ».
/// Fonction pure (testée sans interface). Null : rien à afficher.
String? libelleSync(EtatSync e, AppLocalizations t, DateTime maintenant) {
  switch (e.statut) {
    case StatutSync.inactif:
      return null;
    case StatutSync.enCours:
      return t.syncEnCours;
    case StatutSync.erreur:
      return t.syncErreur;
    case StatutSync.horsLigne:
      return e.enAttente > 0
          ? t.syncHorsLigneEnAttente(e.enAttente)
          : t.syncHorsLigne;
    case StatutSync.aJour:
      final ecart = e.derniere == null
          ? Duration.zero
          : maintenant.difference(e.derniere!);
      if (ecart.inMinutes < 1) return t.syncAJourInstant;
      if (ecart.inMinutes < 60) return t.syncAJourMinutes(ecart.inMinutes);
      if (ecart.inHours < 24) return t.syncAJourHeures(ecart.inHours);
      return t.syncAJourJours(ecart.inDays);
  }
}

/// Indicateur compact (barre du haut). Touché : synchronise tout de suite.
class IndicateurSync extends ConsumerStatefulWidget {
  const IndicateurSync({super.key});

  @override
  ConsumerState<IndicateurSync> createState() => _IndicateurSyncState();
}

class _IndicateurSyncState extends ConsumerState<IndicateurSync> {
  /// Rafraîchit « il y a X min » sans attendre une synchronisation.
  Timer? _horloge;

  @override
  void dispose() {
    _horloge?.cancel();
    super.dispose();
  }

  void _suivreHorloge(bool actif) {
    if (actif && _horloge == null) {
      _horloge = Timer.periodic(
        const Duration(seconds: 30),
        (_) => mounted ? setState(() {}) : null,
      );
    } else if (!actif) {
      _horloge?.cancel();
      _horloge = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final etat = ref.watch(syncControllerProvider);
    final texte = libelleSync(etat, t, DateTime.now());
    _suivreHorloge(etat.statut == StatutSync.aJour);
    if (texte == null) return const SizedBox.shrink();

    final couleurs = Theme.of(context).colorScheme;
    final (icone, couleur) = switch (etat.statut) {
      StatutSync.horsLigne => (Icons.cloud_off, couleurs.error),
      StatutSync.erreur => (Icons.sync_problem, couleurs.error),
      StatutSync.enCours => (Icons.sync, couleurs.primary),
      _ => (Icons.cloud_done_outlined, couleurs.primary),
    };
    return Tooltip(
      message: t.syncToucherPourSynchroniser,
      child: TextButton.icon(
        key: const ValueKey('indicateur-sync'),
        onPressed: etat.statut == StatutSync.enCours
            ? null
            : () => ref.read(syncControllerProvider.notifier).synchroniser(),
        icon: Icon(icone, color: couleur),
        label: Text(
          texte,
          style: TextStyle(color: couleur, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
