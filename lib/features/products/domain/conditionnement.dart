import 'package:pharmagest/core/database/app_database.dart';

/// Une quantité en unités de base, découpée en boîtes / plaquettes / unités.
class Decomposition {
  const Decomposition({
    required this.boites,
    required this.plaquettes,
    required this.unites,
  });

  final int boites;
  final int plaquettes;
  final int unites;

  @override
  bool operator ==(Object other) =>
      other is Decomposition &&
      other.boites == boites &&
      other.plaquettes == plaquettes &&
      other.unites == unites;

  @override
  int get hashCode => Object.hash(boites, plaquettes, unites);

  @override
  String toString() => '$boites b + $plaquettes p + $unites u';
}

/// Découpe [unitesTotal] (unités de base) selon le conditionnement.
///
/// - `unitesParBoite == 1` : le produit se compte à l'unité (flacon,
///   tube…) → tout en unités.
/// - Sans plaquette : boîtes + unités.
/// - Avec plaquettes : boîtes + plaquettes + unités.
Decomposition decomposer(
  int unitesTotal, {
  required int unitesParBoite,
  int? unitesParPlaquette,
}) {
  if (unitesTotal <= 0) {
    return const Decomposition(boites: 0, plaquettes: 0, unites: 0);
  }
  if (unitesParBoite <= 1) {
    return Decomposition(boites: 0, plaquettes: 0, unites: unitesTotal);
  }
  final boites = unitesTotal ~/ unitesParBoite;
  var reste = unitesTotal % unitesParBoite;
  var plaquettes = 0;
  if (unitesParPlaquette != null && unitesParPlaquette > 1) {
    plaquettes = reste ~/ unitesParPlaquette;
    reste = reste % unitesParPlaquette;
  }
  return Decomposition(boites: boites, plaquettes: plaquettes, unites: reste);
}

/// Pluriel simple d'un nom d'unité saisi par l'utilisateur
/// (« comprimé » → « comprimés », « gaz » reste « gaz »).
String pluraliserUnite(String nom, int n) {
  if (n <= 1 || nom.isEmpty) return nom;
  final dernier = nom[nom.length - 1].toLowerCase();
  if (dernier == 's' || dernier == 'x' || dernier == 'z') return nom;
  return '${nom}s';
}

/// Libellés traduits nécessaires à l'affichage d'une quantité.
class LibellesQuantite {
  const LibellesQuantite({
    required this.boites,
    required this.plaquettes,
    required this.rupture,
  });

  final String Function(int n) boites;
  final String Function(int n) plaquettes;
  final String rupture;
}

/// « 2 boîtes + 7 comprimés », « 1 boîte + 2 plaquettes + 3 comprimés »,
/// « 5 flacons », ou le libellé de rupture si le stock est nul.
String formaterQuantite(
  int unitesTotal,
  Produit produit,
  LibellesQuantite libelles,
) {
  if (unitesTotal <= 0) return libelles.rupture;
  final d = decomposer(
    unitesTotal,
    unitesParBoite: produit.unitesParBoite,
    unitesParPlaquette: produit.unitesParPlaquette,
  );
  return [
    if (d.boites > 0) libelles.boites(d.boites),
    if (d.plaquettes > 0) libelles.plaquettes(d.plaquettes),
    if (d.unites > 0)
      '${d.unites} ${pluraliserUnite(produit.nomUnite, d.unites)}',
  ].join(' + ');
}

/// Unités de base contenues dans une unité de vente [mode] du produit
/// (null si le produit ne se vend pas ainsi).
int? unitesPour(Produit p, UniteVente mode) => switch (mode) {
  UniteVente.boite => p.unitesParBoite,
  UniteVente.plaquette => p.unitesParPlaquette,
  UniteVente.detail => 1,
};

/// Modes de vente proposés pour ce produit (boîte toujours ; plaquette et
/// détail seulement si un prix est défini).
List<UniteVente> modesDeVente(Produit p) => [
  UniteVente.boite,
  if (p.unitesParPlaquette != null && p.prixVentePlaquette != null)
    UniteVente.plaquette,
  if (p.prixVenteUnite != null) UniteVente.detail,
];
