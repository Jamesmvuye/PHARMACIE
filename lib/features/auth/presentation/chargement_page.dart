import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

class ChargementPage extends StatelessWidget {
  const ChargementPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(context).chargement),
          ],
        ),
      ),
    );
  }
}
