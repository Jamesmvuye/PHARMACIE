import 'package:material_ui/material_ui.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';

/// Rouge des alertes de péremption (bordure, textes). Contraste ≥ 5:1.
const Color rougeAlerte = Color(0xFFC62828);

/// Fond des lots EXPIRÉS (bloqués à la vente). Le texte noir y reste lisible.
const Color fondPerime = Color(0xFFFFCDD2);

/// Orange du stock bas (contraste ≥ 4,5:1 sur blanc et sur [fondPerime]).
const Color orangeStockBas = Color(0xFF9A4D00);

/// Décoration d'une ligne selon l'état de péremption :
/// bientôt (≤ 3 mois) = bordure rouge ; périmé = bordure + fond rouges.
BoxDecoration? decorationPeremption(EtatPeremption etat) => switch (etat) {
  EtatPeremption.normal => null,
  EtatPeremption.bientot => BoxDecoration(
    border: Border.all(color: rougeAlerte, width: 2),
    borderRadius: BorderRadius.circular(8),
  ),
  EtatPeremption.perime => BoxDecoration(
    color: fondPerime,
    border: Border.all(color: rougeAlerte, width: 2),
    borderRadius: BorderRadius.circular(8),
  ),
};

/// Encadre un lot (ou un article) selon son état de péremption.
class LotAlerte extends StatelessWidget {
  const LotAlerte({super.key, required this.etat, required this.child});

  final EtatPeremption etat;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final deco = decorationPeremption(etat);
    if (deco == null) return child;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 3),
      decoration: deco,
      // Le fond reste visible sous les ListTile (encre au-dessus).
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}
