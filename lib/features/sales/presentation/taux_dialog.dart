import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Lit un taux saisi : « 2800 », « 2 800 », « 2800,5 ».
double? lireTaux(String texte) {
  final t = texte.replaceAll(RegExp(r'[\s  ]'), '').replaceAll(',', '.');
  final v = double.tryParse(t);
  return v == null || v <= 0 ? null : v;
}

/// Demande le taux USD → CDF du jour. [initial] : dernier taux connu.
Future<double?> saisirTaux(
  BuildContext context, {
  double? initial,
  bool premiereVente = true,
}) => showDialog<double>(
  context: context,
  barrierDismissible: false,
  builder: (_) => _TauxDialog(initial: initial, premiereVente: premiereVente),
);

class _TauxDialog extends StatefulWidget {
  const _TauxDialog({this.initial, required this.premiereVente});
  final double? initial;
  final bool premiereVente;

  @override
  State<_TauxDialog> createState() => _TauxDialogState();
}

class _TauxDialogState extends State<_TauxDialog> {
  late final _saisie = TextEditingController(
    text: widget.initial == null
        ? ''
        : (widget.initial! == widget.initial!.roundToDouble()
              ? widget.initial!.toStringAsFixed(0)
              : '${widget.initial}'),
  );
  bool _essaye = false;

  @override
  void dispose() {
    _saisie.dispose();
    super.dispose();
  }

  void _valider() {
    final v = lireTaux(_saisie.text);
    if (v == null) {
      setState(() => _essaye = true);
      return;
    }
    Navigator.of(context).pop(v);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(t.tauxTitre),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.premiereVente) Text(t.tauxAvantPremiereVente),
          const SizedBox(height: 12),
          TextField(
            key: const ValueKey('taux-saisie'),
            controller: _saisie,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onSubmitted: (_) => _valider(),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              prefixText: '1 \$ = ',
              suffixText: 'FC',
              errorText: _essaye ? t.tauxInvalide : null,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(t.boutonAnnuler),
        ),
        FilledButton(
          key: const ValueKey('taux-valider'),
          onPressed: _valider,
          child: Text(t.boutonValider),
        ),
      ],
    );
  }
}
