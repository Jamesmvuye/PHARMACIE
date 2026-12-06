import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:excel/excel.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/core/utils/texte.dart';

// ═══════════════════════════ Lecture des fichiers ═══════════════════════════

/// Une feuille (Excel) ou un fichier CSV, sous forme de tableau de textes.
class TableauImporte {
  const TableauImporte({required this.nom, required this.lignes});

  final String nom;
  final List<List<String>> lignes;

  int get nombreColonnes =>
      lignes.fold(0, (m, l) => l.length > m ? l.length : m);

  String cellule(int ligne, int colonne) {
    final l = lignes[ligne];
    return colonne < l.length ? l[colonne] : '';
  }
}

class FormatNonSupporteException implements Exception {
  const FormatNonSupporteException(this.nomFichier);
  final String nomFichier;
}

/// Lit un fichier .xlsx (une entrée par feuille non vide) ou .csv/.txt.
/// Les anciens .xls ne sont pas lisibles : les enregistrer en .xlsx.
List<TableauImporte> lireFichier(String nomFichier, Uint8List octets) {
  final nom = nomFichier.toLowerCase();
  if (nom.endsWith('.xlsx')) return lireExcel(octets);
  if (nom.endsWith('.csv') || nom.endsWith('.txt')) {
    return [lireCsv(octets, nom: nomFichier)];
  }
  throw FormatNonSupporteException(nomFichier);
}

List<TableauImporte> lireExcel(Uint8List octets) {
  final classeur = Excel.decodeBytes(octets);
  final resultat = <TableauImporte>[];
  for (final entree in classeur.tables.entries) {
    final lignes = [
      for (final ligne in entree.value.rows)
        [for (final c in ligne) _texteCellule(c?.value)],
    ];
    if (lignes.any((l) => l.any((c) => c.isNotEmpty))) {
      resultat.add(TableauImporte(nom: entree.key, lignes: lignes));
    }
  }
  return resultat;
}

String _texteCellule(CellValue? v) => switch (v) {
  null => '',
  IntCellValue(:final value) => '$value',
  // Les codes-barres et quantités arrivent souvent en nombres décimaux.
  DoubleCellValue(:final value) =>
    value == value.truncateToDouble() && value.abs() < 1e15
        ? value.toInt().toString()
        : value.toString(),
  BoolCellValue(:final value) => value ? 'oui' : 'non',
  DateCellValue() =>
    '${v.year}-${v.month.toString().padLeft(2, '0')}-'
        '${v.day.toString().padLeft(2, '0')}',
  _ => v.toString().trim(),
};

/// Lit un CSV : séparateur détecté (« ; » d'Excel en français, « , » ou
/// tabulation), guillemets gérés, encodage UTF-8 ou Windows (latin-1).
TableauImporte lireCsv(Uint8List octets, {String nom = 'CSV'}) {
  var texte = _decoder(octets);
  if (texte.startsWith('﻿')) texte = texte.substring(1);
  final premiere = texte.split('\n').first;
  final separateur = [';', ',', '\t'].reduce(
    (a, b) => premiere.split(b).length > premiere.split(a).length ? b : a,
  );

  final lignes = <List<String>>[];
  var ligne = <String>[];
  final champ = StringBuffer();
  var entreGuillemets = false;
  for (var i = 0; i < texte.length; i++) {
    final c = texte[i];
    if (entreGuillemets) {
      if (c == '"') {
        if (i + 1 < texte.length && texte[i + 1] == '"') {
          champ.write('"');
          i++;
        } else {
          entreGuillemets = false;
        }
      } else {
        champ.write(c);
      }
    } else if (c == '"') {
      entreGuillemets = true;
    } else if (c == separateur) {
      ligne.add(champ.toString().trim());
      champ.clear();
    } else if (c == '\n' || c == '\r') {
      if (c == '\r' && i + 1 < texte.length && texte[i + 1] == '\n') i++;
      ligne.add(champ.toString().trim());
      champ.clear();
      lignes.add(ligne);
      ligne = <String>[];
    } else {
      champ.write(c);
    }
  }
  if (champ.isNotEmpty || ligne.isNotEmpty) {
    ligne.add(champ.toString().trim());
    lignes.add(ligne);
  }
  return TableauImporte(nom: nom, lignes: lignes);
}

String _decoder(Uint8List octets) {
  try {
    return utf8.decode(octets);
  } on FormatException {
    return latin1.decode(octets); // CSV enregistré par Excel sous Windows
  }
}

// ═══════════════════════ Correspondance des colonnes ═══════════════════════

/// Champs PharmaGest qu'on peut remplir depuis une colonne du fichier.
enum ChampImport {
  designation,
  categorie,
  forme,
  dosage,
  reference,
  codeBarre,
  surOrdonnance,
  nomUnite,
  unitesParBoite,
  unitesParPlaquette,
  prixBoite,
  prixPlaquette,
  prixUnite,
  devise,
  seuil,
}

/// Indices de colonne choisis pour chaque champ (absent = ignoré).
typedef Correspondance = Map<ChampImport, int>;

bool _contientUn(String t, List<String> mots) => mots.any(t.contains);

/// Propose une correspondance d'après les en-têtes (modifiable à l'écran).
/// Chaque colonne n'est utilisée qu'une fois ; l'ordre des règles compte.
Correspondance devinerCorrespondance(List<String> entetes) {
  final normalises = entetes.map(normaliserRecherche).toList();
  bool prix(String t) => _contientUn(t, ['prix', 'pv', 'tarif']);
  final regles = <ChampImport, bool Function(String)>{
    ChampImport.codeBarre: (t) =>
        _contientUn(t, ['barre', 'ean', 'gtin', 'barcode']),
    ChampImport.prixPlaquette: (t) => prix(t) && t.contains('plaquette'),
    ChampImport.prixUnite: (t) =>
        prix(t) && _contientUn(t, ['unit', 'detail', 'comprime']),
    ChampImport.prixBoite: (t) =>
        prix(t) && !_contientUn(t, ['achat', 'revient', 'cout']),
    ChampImport.unitesParPlaquette: (t) =>
        t.contains('plaquette') &&
        _contientUn(t, ['unite', 'cp', 'compr', 'par']),
    ChampImport.unitesParBoite: (t) => _contientUn(t, [
      'par boite',
      'conditionnement',
      'colisage',
      'unites/boite',
      'qte/boite',
    ]),
    // « Code produit », « Réf. article » : jamais pris pour la désignation.
    ChampImport.designation: (t) =>
        !_contientUn(t, ['code', 'ref']) &&
        _contientUn(t, [
          'design',
          'libelle',
          'produit',
          'article',
          'medicament',
          'nom',
        ]),
    ChampImport.categorie: (t) =>
        _contientUn(t, ['categ', 'famille', 'classe', 'rayon']),
    ChampImport.forme: (t) => t.contains('forme'),
    ChampImport.dosage: (t) => t.contains('dos'),
    ChampImport.reference: (t) => _contientUn(t, ['ref', 'code']),
    ChampImport.surOrdonnance: (t) =>
        _contientUn(t, ['ordonnance', 'prescription']),
    ChampImport.devise: (t) => _contientUn(t, ['devise', 'monnaie']),
    ChampImport.seuil: (t) => _contientUn(t, ['seuil', 'minimum', 'stock min']),
    ChampImport.nomUnite: (t) => _contientUn(t, ['unite de base', 'unite']),
  };
  final resultat = <ChampImport, int>{};
  final utilisees = <int>{};
  for (final regle in regles.entries) {
    for (var i = 0; i < normalises.length; i++) {
      if (utilisees.contains(i) || normalises[i].isEmpty) continue;
      if (regle.value(normalises[i])) {
        resultat[regle.key] = i;
        utilisees.add(i);
        break;
      }
    }
  }
  return resultat;
}

// ═════════════════════════════ Analyse des lignes ═════════════════════════════

enum TypeErreurImport {
  designationVide,
  nombreInvalide,
  conditionnementIncoherent,
}

class ErreurImport {
  const ErreurImport({
    required this.ligne,
    required this.type,
    this.champ,
    this.valeur = '',
  });

  /// Numéro de ligne tel qu'affiché dans Excel (1 = première ligne).
  final int ligne;
  final TypeErreurImport type;
  final ChampImport? champ;
  final String valeur;
}

/// Un produit lu dans le fichier. Les champs null n'étaient pas fournis.
class ProduitImporte {
  const ProduitImporte({
    required this.ligne,
    required this.designation,
    required this.devise,
    this.categorie,
    this.forme,
    this.dosage,
    this.reference,
    this.codeBarre,
    this.surOrdonnance,
    this.nomUnite,
    this.unitesParBoite,
    this.unitesParPlaquette,
    this.prixBoite,
    this.prixPlaquette,
    this.prixUnite,
    this.seuil,
  });

  final int ligne;
  final String designation;
  final Devise devise;
  final String? categorie;
  final String? forme;
  final String? dosage;
  final String? reference;
  final String? codeBarre;
  final bool? surOrdonnance;
  final String? nomUnite;
  final int? unitesParBoite;
  final int? unitesParPlaquette;
  final int? prixBoite;
  final int? prixPlaquette;
  final int? prixUnite;
  final int? seuil;
}

class AnalyseImport {
  const AnalyseImport({required this.produits, required this.erreurs});
  final List<ProduitImporte> produits;
  final List<ErreurImport> erreurs;
}

/// « 30 », « 30.0 », « B/30 », « boîte de 30 » → 30 ; « 3x10 » → 30.
int? lireEntier(String texte) {
  final t = texte.trim();
  if (t.isEmpty) return null;
  final produit = RegExp(r'(\d+)\s*[x×*]\s*(\d+)').firstMatch(t);
  if (produit != null) {
    return int.parse(produit.group(1)!) * int.parse(produit.group(2)!);
  }
  final nombre = RegExp(r'\d+([.,]\d+)?').firstMatch(t);
  if (nombre == null) return null;
  return double.parse(nombre.group(0)!.replaceAll(',', '.')).round();
}

bool? lireOuiNon(String texte) {
  final t = normaliserRecherche(texte);
  if (t.isEmpty) return null;
  return const {
    'oui',
    'o',
    'yes',
    'y',
    '1',
    'x',
    'vrai',
    'true',
    'ordonnance',
  }.contains(t);
}

Devise? lireDevise(String texte) {
  final t = normaliserRecherche(texte);
  if (t.isEmpty) return null;
  if (_contientUn(t, [r'$', 'usd', 'dollar'])) return Devise.usd;
  if (_contientUn(t, ['fc', 'cdf', 'franc'])) return Devise.cdf;
  return null;
}

/// Transforme les lignes du tableau en produits, sans rien écrire.
/// La désignation est OBLIGATOIRE : une ligne sans désignation est rejetée,
/// même si elle a une référence ou un code (jamais utilisés comme nom).
AnalyseImport analyserImport(
  TableauImporte tableau,
  Correspondance correspondance, {
  required bool premiereLigneEntetes,
  required Devise deviseParDefaut,
}) {
  final produits = <ProduitImporte>[];
  final erreurs = <ErreurImport>[];

  for (var i = premiereLigneEntetes ? 1 : 0; i < tableau.lignes.length; i++) {
    if (tableau.lignes[i].every((c) => c.trim().isEmpty)) continue;
    final numero = i + 1;
    String? texte(ChampImport champ) {
      final col = correspondance[champ];
      if (col == null) return null;
      final v = tableau.cellule(i, col).trim();
      return v.isEmpty ? null : v;
    }

    final erreursLigne = <ErreurImport>[];
    int? nombre(ChampImport champ, int? Function(String) lecteur) {
      final v = texte(champ);
      if (v == null) return null;
      final n = lecteur(v);
      if (n == null || n < 0) {
        erreursLigne.add(
          ErreurImport(
            ligne: numero,
            type: TypeErreurImport.nombreInvalide,
            champ: champ,
            valeur: v,
          ),
        );
      }
      return n;
    }

    final designation = texte(ChampImport.designation);
    if (designation == null) {
      erreurs.add(
        ErreurImport(ligne: numero, type: TypeErreurImport.designationVide),
      );
      continue;
    }

    var parBoite = nombre(ChampImport.unitesParBoite, lireEntier);
    final parPlaquette = nombre(ChampImport.unitesParPlaquette, lireEntier);
    if (parPlaquette != null && parPlaquette > 0) {
      parBoite ??= parPlaquette;
      if (parBoite % parPlaquette != 0) {
        erreursLigne.add(
          ErreurImport(
            ligne: numero,
            type: TypeErreurImport.conditionnementIncoherent,
            champ: ChampImport.unitesParPlaquette,
            valeur: '$parBoite / $parPlaquette',
          ),
        );
      }
    }
    if (parBoite == 0) parBoite = null;

    final prixBoite = nombre(ChampImport.prixBoite, parserMontant);
    final prixPlaquette = nombre(ChampImport.prixPlaquette, parserMontant);
    final prixUnite = nombre(ChampImport.prixUnite, parserMontant);
    final seuil = nombre(ChampImport.seuil, lireEntier);

    if (erreursLigne.isNotEmpty) {
      erreurs.addAll(erreursLigne);
      continue;
    }

    final devise =
        lireDevise(texte(ChampImport.devise) ?? '') ??
        lireDevise(texte(ChampImport.prixBoite) ?? '') ??
        deviseParDefaut;

    produits.add(
      ProduitImporte(
        ligne: numero,
        designation: designation,
        devise: devise,
        categorie: texte(ChampImport.categorie),
        forme: texte(ChampImport.forme),
        dosage: texte(ChampImport.dosage),
        reference: texte(ChampImport.reference),
        codeBarre: texte(ChampImport.codeBarre),
        surOrdonnance: lireOuiNon(texte(ChampImport.surOrdonnance) ?? ''),
        nomUnite: texte(ChampImport.nomUnite),
        unitesParBoite: parBoite,
        unitesParPlaquette: (parPlaquette ?? 0) > 0 ? parPlaquette : null,
        prixBoite: prixBoite,
        prixPlaquette: prixPlaquette,
        prixUnite: prixUnite,
        seuil: seuil,
      ),
    );
  }
  return AnalyseImport(produits: produits, erreurs: erreurs);
}

// ═══════════════════════════════ Écriture ═══════════════════════════════

/// Que faire d'un produit dont la désignation existe déjà ?
enum ModeDoublons { ignorer, mettreAJour }

class RapportImport {
  const RapportImport({
    required this.crees,
    required this.misAJour,
    required this.ignores,
    required this.categoriesCreees,
  });

  final int crees;
  final int misAJour;
  final int ignores;
  final int categoriesCreees;
}

/// Enregistre les produits en une transaction (tout ou rien).
/// Doublon = même désignation (sans accents ni majuscules). En mise à jour,
/// seuls les champs présents dans le fichier sont modifiés, et les
/// changements de prix sont tracés dans le journal d'audit.
Future<RapportImport> importerProduits(
  AppDatabase db,
  List<ProduitImporte> produits, {
  required ModeDoublons doublons,
}) {
  return db.transaction(() async {
    final categories = {
      for (final c in await db.categoriesDao.lister())
        normaliserRecherche(c.nom): c.id,
    };
    final existants = <String, String>{};
    for (final p in await db.produitsDao.rechercher('')) {
      existants.putIfAbsent(p.designationNormalisee, () => p.id);
    }

    var crees = 0, misAJour = 0, ignores = 0, categoriesCreees = 0;

    for (final p in produits) {
      String? categorieId;
      if (p.categorie != null) {
        final cle = normaliserRecherche(p.categorie!);
        categorieId = categories[cle];
        if (categorieId == null) {
          categorieId = (await db.categoriesDao.ajouter(p.categorie!.trim()))
              .id;
          categories[cle] = categorieId;
          categoriesCreees++;
        }
      }

      final cle = normaliserRecherche(p.designation);
      final idExistant = existants[cle];
      // La devise n'est changée sur un produit existant que si le fichier
      // fournit des prix (sinon ses prix changeraient de sens).
      final avecPrix =
          p.prixBoite != null || p.prixPlaquette != null || p.prixUnite != null;

      final companion = ProduitsCompanion(
        designation: Value(p.designation),
        categorieId: categorieId == null
            ? const Value.absent()
            : Value(categorieId),
        forme: Value.absentIfNull(p.forme),
        dosage: Value.absentIfNull(p.dosage),
        reference: Value.absentIfNull(p.reference),
        codeBarre: Value.absentIfNull(p.codeBarre),
        surOrdonnance: Value.absentIfNull(p.surOrdonnance),
        nomUnite: Value.absentIfNull(p.nomUnite),
        unitesParBoite: Value.absentIfNull(p.unitesParBoite),
        unitesParPlaquette: p.unitesParPlaquette == null
            ? const Value.absent()
            : Value(p.unitesParPlaquette),
        prixVenteBoite: Value.absentIfNull(p.prixBoite),
        prixVentePlaquette: p.prixPlaquette == null
            ? const Value.absent()
            : Value(p.prixPlaquette),
        prixVenteUnite: p.prixUnite == null
            ? const Value.absent()
            : Value(p.prixUnite),
        devise: idExistant == null || avecPrix
            ? Value(p.devise)
            : const Value.absent(),
        seuilAlerteStock: Value.absentIfNull(p.seuil),
      );

      if (idExistant == null) {
        final cree = await db.produitsDao.ajouter(companion);
        existants[cle] = cree.id;
        crees++;
      } else if (doublons == ModeDoublons.ignorer) {
        ignores++;
      } else {
        await db.produitsDao.modifier(idExistant, companion);
        misAJour++;
      }
    }
    return RapportImport(
      crees: crees,
      misAJour: misAJour,
      ignores: ignores,
      categoriesCreees: categoriesCreees,
    );
  });
}
