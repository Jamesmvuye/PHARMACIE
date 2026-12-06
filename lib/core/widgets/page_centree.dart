import 'package:material_ui/material_ui.dart';

/// Page plein écran, contenu centré et limité en largeur (lisible sur PC),
/// défilable sur petit téléphone.
class PageCentree extends StatelessWidget {
  const PageCentree({super.key, required this.child, this.largeurMax = 480});

  final Widget child;
  final double largeurMax;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: largeurMax),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}
