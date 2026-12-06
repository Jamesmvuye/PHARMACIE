import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

final RegExp _formatPin = RegExp(r'^\d{4,6}$');

/// Champ de saisie d'un code PIN : chiffres uniquement, masqué, 6 max.
/// Clavier numérique sur téléphone, clavier normal sur PC.
class ChampPin extends StatelessWidget {
  const ChampPin({
    super.key,
    required this.controller,
    required this.label,
    this.autofocus = false,
    this.confirmeAvec,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final bool autofocus;

  /// Si fourni, la valeur doit être identique à celle de ce champ.
  final TextEditingController? confirmeAvec;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      obscureText: true,
      keyboardType: TextInputType.number,
      maxLength: 6,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: const TextStyle(fontSize: 24, letterSpacing: 8),
      decoration: InputDecoration(labelText: label, counterText: ''),
      onFieldSubmitted: onSubmitted,
      validator: (v) {
        if (v == null || !_formatPin.hasMatch(v)) return t.erreurPinFormat;
        if (confirmeAvec != null && v != confirmeAvec!.text) {
          return t.erreurPinDifferent;
        }
        return null;
      },
    );
  }
}
