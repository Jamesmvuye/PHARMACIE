import 'package:pharmagest/core/database/app_database.dart';

/// Une ligne d'achat en cours de saisie (pas encore en base).
class LigneBrouillon {
  const LigneBrouillon({
    required this.produit,
    required this.quantite,
    required this.enBoites,
    required this.prixSaisi,
    required this.devise,
    required this.dateExpiration,
    this.numeroLot,
  }) : nouveauProduit = null,
       unitesParBoiteNouveau = 1;

  /// Ligne d'un produit absent du catalogue : il sera créé (avec sa seule
  /// désignation) au moment de la validation, dans la même transaction.
  const LigneBrouillon.nouveauProduit({
    required String designation,
    this.unitesParBoiteNouveau = 1,
    required this.quantite,
    required this.enBoites,
    required this.prixSaisi,
    required this.devise,
    required this.dateExpiration,
    this.numeroLot,
  }) : produit = null,
       nouveauProduit = designation;

  final Produit? produit;
  final String? nouveauProduit;
  final int unitesParBoiteNouveau;

  /// Nombre saisi : de boîtes si [enBoites], sinon d'unités.
  final int quantite;
  final bool enBoites;

  /// Prix d'achat saisi, en centimes : d'une boîte si [enBoites], sinon
  /// d'une unité.
  final int prixSaisi;
  final Devise devise;
  final DateTime dateExpiration;
  final String? numeroLot;

  String get designation => produit?.designation ?? nouveauProduit!;

  int get unitesParBoite => produit?.unitesParBoite ?? unitesParBoiteNouveau;

  /// Quantité en unités de base (ce qui entre dans le stock).
  int get quantiteUnites => enBoites ? quantite * unitesParBoite : quantite;

  /// Montant exact de la ligne, en centimes de [devise].
  int get total => quantite * prixSaisi;

  /// Prix d'une unité de base (arrondi), pour le calcul du bénéfice.
  int get prixUnitaire =>
      quantiteUnites == 0 ? 0 : (total / quantiteUnites).round();
}

/// Fournisseur choisi pour l'achat : existant, nouveau, ou aucun.
sealed class ChoixFournisseur {
  const ChoixFournisseur();
}

class FournisseurExistant extends ChoixFournisseur {
  const FournisseurExistant(this.fournisseur);
  final Fournisseur fournisseur;
}

/// Créé à la validation de l'achat (même transaction).
class NouveauFournisseur extends ChoixFournisseur {
  const NouveauFournisseur({required this.nom, this.telephone});
  final String nom;
  final String? telephone;
}

/// Lit une date d'expiration saisie au clavier :
/// « 31/05/2027 », « 31-05-27 », ou « 05/2027 » / « 5/27 » (mois et année,
/// comme imprimé sur les boîtes : EXP 05/2027 → dernier jour du mois).
/// Retourne null si la saisie est invalide.
DateTime? lireDateExpiration(String saisie) {
  final parties = saisie
      .trim()
      .split(RegExp(r'[/.\-\s]+'))
      .where((p) => p.isNotEmpty)
      .toList();
  if (parties.length < 2 || parties.length > 3) return null;
  final nombres = parties.map(int.tryParse).toList();
  if (nombres.contains(null)) return null;
  int annee(int a) => a < 100 ? 2000 + a : a;

  if (nombres.length == 2) {
    final mois = nombres[0]!;
    final a = annee(nombres[1]!);
    if (mois < 1 || mois > 12 || a < 2000 || a > 2100) return null;
    return DateTime(a, mois + 1, 0); // jour 0 du mois suivant = fin du mois
  }
  final jour = nombres[0]!;
  final mois = nombres[1]!;
  final a = annee(nombres[2]!);
  if (mois < 1 || mois > 12 || a < 2000 || a > 2100) return null;
  final date = DateTime(a, mois, jour);
  // Rejette 31/02 (que DateTime décalerait au 3 mars).
  if (date.month != mois || date.day != jour) return null;
  return date;
}
