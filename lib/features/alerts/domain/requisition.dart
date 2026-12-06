import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/products/domain/conditionnement.dart';
import 'package:pharmagest/features/sales/domain/recu.dart';

/// Une ligne de la liste des produits à commander.
class LigneRequisition {
  const LigneRequisition({
    required this.produit,
    required this.stockUnites,
    required this.quantite,
    this.fournisseur,
    this.incluse = true,
  });

  final Produit produit;
  final int stockUnites;

  /// Quantité à commander, dans l'UNITÉ DE VENTE du produit (boîtes,
  /// plaquettes ou unités), comme le seuil.
  final int quantite;

  /// Dernier fournisseur connu (null : jamais acheté avec fournisseur).
  final String? fournisseur;

  /// Cochée = figure dans la liste envoyée.
  final bool incluse;

  LigneRequisition copie({int? quantite, bool? incluse}) => LigneRequisition(
    produit: produit,
    stockUnites: stockUnites,
    quantite: quantite ?? this.quantite,
    fournisseur: fournisseur,
    incluse: incluse ?? this.incluse,
  );
}

/// Quantité suggérée (unité de vente) : de quoi remonter à 2 × le seuil,
/// au moins 1. Ex. : seuil 3 boîtes, il en reste 1 → 5 boîtes.
int quantiteSuggeree(Produit p, int stockUnites) {
  final parUnite = unitesPour(p, p.uniteVente) ?? 1;
  final enStock = stockUnites ~/ (parUnite < 1 ? 1 : parUnite);
  final q = 2 * p.seuilAlerteStock - enStock;
  return q < 1 ? 1 : q;
}

/// Textes traduits fournis par l'écran.
class LibellesRequisition {
  const LibellesRequisition({
    required this.titre,
    required this.date,
    required this.fournisseur,
    required this.sansFournisseur,
    required this.quantite,
    required this.stock,
    required this.total,
  });

  final String titre;
  final String Function(String date) date;
  final String Function(String nom) fournisseur;
  final String sansFournisseur;

  /// « 5 boîtes »
  final String Function(LigneRequisition l) quantite;

  /// « stock : 2 comprimés »
  final String Function(LigneRequisition l) stock;
  final String Function(int nombre) total;
}

/// Lignes incluses, regroupées par fournisseur (ordre alphabétique,
/// « sans fournisseur » en dernier), produits triés par désignation.
List<(String?, List<LigneRequisition>)> grouperParFournisseur(
  List<LigneRequisition> lignes,
) {
  final groupes = <String?, List<LigneRequisition>>{};
  for (final l in lignes.where((l) => l.incluse)) {
    groupes.putIfAbsent(l.fournisseur, () => []).add(l);
  }
  final cles = groupes.keys.toList()
    ..sort((a, b) {
      if (a == null) return 1;
      if (b == null) return -1;
      return a.toLowerCase().compareTo(b.toLowerCase());
    });
  return [
    for (final k in cles)
      (
        k,
        groupes[k]!..sort(
          (a, b) => a.produit.designation.toLowerCase().compareTo(
            b.produit.designation.toLowerCase(),
          ),
        ),
      ),
  ];
}

String _date(DateTime d) =>
    '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

/// Texte à partager (WhatsApp : *gras*).
String texteRequisition({
  required String pharmacie,
  required DateTime date,
  required List<LigneRequisition> lignes,
  required LibellesRequisition libelles,
}) {
  final l = libelles;
  final groupes = grouperParFournisseur(lignes);
  final avecFournisseurs = groupes.any((g) => g.$1 != null);
  final b = StringBuffer()
    ..writeln('*${l.titre} — $pharmacie*')
    ..writeln(l.date(_date(date)));
  var n = 0;
  for (final (fournisseur, liste) in groupes) {
    b.writeln();
    if (avecFournisseurs) {
      b.writeln(
        fournisseur == null
            ? '_${l.sansFournisseur}_'
            : '*${l.fournisseur(fournisseur)}*',
      );
    }
    for (final x in liste) {
      n++;
      b.writeln(
        '$n. ${x.produit.designation} : *${l.quantite(x)}* (${l.stock(x)})',
      );
    }
  }
  b
    ..writeln()
    ..write(l.total(n));
  return b.toString();
}

/// Même liste, mise en page pour l'imprimante thermique.
List<LigneTicket> ticketRequisition({
  required String pharmacie,
  required DateTime date,
  required List<LigneRequisition> lignes,
  required LibellesRequisition libelles,
  LargeurTicket largeur = LargeurTicket.mm58,
}) {
  final l = libelles;
  final c = largeur.colonnes;
  final groupes = grouperParFournisseur(lignes);
  final avecFournisseurs = groupes.any((g) => g.$1 != null);
  final sortie = <LigneTicket>[
    for (final s in couper(pharmacie, c))
      LigneTicket(s, alignement: Alignement.centre, gras: true),
    LigneTicket(
      l.titre,
      alignement: Alignement.centre,
      gras: true,
      grand: true,
    ),
    LigneTicket(l.date(_date(date)), alignement: Alignement.centre),
  ];
  var n = 0;
  for (final (fournisseur, liste) in groupes) {
    sortie.add(const LigneTicket.separateur());
    if (avecFournisseurs) {
      for (final s in couper(
        fournisseur == null ? l.sansFournisseur : l.fournisseur(fournisseur),
        c,
      )) {
        sortie.add(LigneTicket(s, gras: true));
      }
    }
    for (final x in liste) {
      n++;
      for (final s in couper('$n. ${x.produit.designation}', c)) {
        sortie.add(LigneTicket(s));
      }
      sortie.add(
        LigneTicket(deuxColonnes('  ${l.stock(x)}', l.quantite(x), c)),
      );
    }
  }
  sortie
    ..add(const LigneTicket.separateur())
    ..add(LigneTicket(l.total(n), gras: true));
  return sortie;
}
