import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/features/sales/domain/recu.dart';
import 'package:pharmagest/features/sales/presentation/libelles_ventes.dart';
import 'package:pharmagest/features/sales/presentation/providers.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Construit les lignes d'un ticket pour une largeur de papier donnée
/// (null : rien à imprimer).
typedef ConstructeurTicket = Future<List<LigneTicket>?> Function(
  LargeurTicket largeur,
);

/// Imprime un ticket sur l'imprimante de cet appareil ; message de succès
/// ou d'échec. Retourne true si imprimé.
Future<bool> imprimerTicket(
  BuildContext context,
  WidgetRef ref,
  ConstructeurTicket construire,
) async {
  final t = AppLocalizations.of(context);
  final messager = ScaffoldMessenger.of(context);
  try {
    final service = ref.read(impressionServiceProvider);
    final config = await service.config();
    final lignes = await construire(config.largeur);
    if (lignes == null) return false;
    await service.imprimer(lignes, avec: config);
    messager.showSnackBar(SnackBar(content: Text(t.recuImprime)));
    return true;
  } catch (e) {
    messager.showSnackBar(SnackBar(content: Text(t.recuEchec('$e'))));
    return false;
  }
}

/// Aperçu d'un ticket à l'écran (aussi utile sans imprimante).
Future<void> afficherTicket(
  BuildContext context,
  WidgetRef ref,
  ConstructeurTicket construire, {
  String? titre,
}) async {
  final t = AppLocalizations.of(context);
  final config = await ref.read(impressionServiceProvider).config();
  final lignes = await construire(config.largeur);
  if (lignes == null || !context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(titre ?? t.recuApercu),
      content: SingleChildScrollView(
        child: Container(
          color: Colors.white,
          padding: const EdgeInsets.all(8),
          child: Text(
            enTexte(lignes, config.largeur),
            key: const ValueKey('recu-texte'),
            style: const TextStyle(
              fontFamily: 'monospace',
              fontFamilyFallback: ['Courier New', 'Courier'],
              fontSize: 13,
              color: Colors.black,
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(t.boutonFermer),
        ),
      ],
    ),
  );
}

/// Lignes du reçu d'une vente.
ConstructeurTicket _recu(WidgetRef ref, AppLocalizations t, String venteId) =>
    (largeur) async {
      final recu = await ref
          .read(ventesServiceProvider)
          .recu(
            venteId,
            libelleMode: t.modePaiement,
            libelleUnite: t.uniteRecu,
          );
      return recu == null
          ? null
          : mettreEnPage(recu, t.libellesRecu, largeur: largeur);
    };

/// Imprime le reçu ; en cas d'échec, un message (la vente, elle, est
/// enregistrée). Retourne true si imprimé.
Future<bool> imprimerRecu(
  BuildContext context,
  WidgetRef ref,
  String venteId,
) => imprimerTicket(
  context,
  ref,
  _recu(ref, AppLocalizations.of(context), venteId),
);

/// Aperçu du reçu à l'écran.
Future<void> afficherApercu(
  BuildContext context,
  WidgetRef ref,
  String venteId,
) => afficherTicket(
  context,
  ref,
  _recu(ref, AppLocalizations.of(context), venteId),
);
