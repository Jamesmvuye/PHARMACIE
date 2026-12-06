import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';

/// Largeur du papier thermique.
enum LargeurTicket {
  mm58(32),
  mm80(48);

  const LargeurTicket(this.colonnes);

  /// Caractères par ligne (police A standard).
  final int colonnes;
}

/// Un article du reçu (lignes de vente regroupées par produit et mode).
class ArticleRecu {
  const ArticleRecu({
    required this.designation,
    required this.quantite,
    required this.unite,
    required this.prixUnitaire,
    required this.total,
  });

  final String designation;

  /// Quantité dans l'unité de vente (boîtes, plaquettes ou unités).
  final int quantite;

  /// Libellé court de l'unité (« bte », « plq », « cp »…).
  final String unite;
  final int prixUnitaire;
  final int total;
}

/// Tout ce qui s'imprime sur le reçu.
class Recu {
  const Recu({
    required this.pharmacie,
    required this.numero,
    required this.date,
    required this.articles,
    required this.total,
    required this.devise,
    required this.taux,
    required this.modePaiement,
    this.adresse,
    this.telephone,
    this.vendeur,
    this.client,
    this.reference,
    this.nomPatient,
    this.nomPrescripteur,
    this.annulee = false,
  });

  final String pharmacie;
  final String? adresse;
  final String? telephone;
  final String numero;
  final DateTime date;
  final String? vendeur;
  final String? client;
  final List<ArticleRecu> articles;

  /// Total en centimes de [devise] (devise de paiement).
  final int total;
  final Devise devise;
  final double taux;
  final String modePaiement;
  final String? reference;
  final String? nomPatient;
  final String? nomPrescripteur;
  final bool annulee;

  Devise get autreDevise => devise == Devise.usd ? Devise.cdf : Devise.usd;

  /// Le total dans l'autre monnaie, au taux de la vente.
  int get totalAutreDevise => convertir(total, devise, autreDevise, taux);
}

/// Textes fixes du reçu (traduits par l'interface).
class LibellesRecu {
  const LibellesRecu({
    required this.vente,
    required this.date,
    required this.vendeur,
    required this.client,
    required this.total,
    required this.soit,
    required this.taux,
    required this.paiement,
    required this.reference,
    required this.patient,
    required this.prescripteur,
    required this.annulee,
    required this.merci,
  });

  final String vente;
  final String date;
  final String vendeur;
  final String client;
  final String total;
  final String soit;
  final String taux;
  final String paiement;
  final String reference;
  final String patient;
  final String prescripteur;
  final String annulee;
  final String merci;
}

enum Alignement { gauche, centre, droite }

/// Une ligne du ticket, avec son style.
class LigneTicket {
  const LigneTicket(
    this.texte, {
    this.alignement = Alignement.gauche,
    this.gras = false,
    this.grand = false,
  });

  /// Ligne pleine de tirets.
  const LigneTicket.separateur() : this('');

  final String texte;
  final Alignement alignement;
  final bool gras;

  /// Double hauteur et double largeur.
  final bool grand;

  bool get estSeparateur => texte.isEmpty;
}

String _deux(int n) => n.toString().padLeft(2, '0');

/// Espaces insécables (formats numériques français) → espace simple.
String _simple(String s) => s.replaceAll(RegExp('[  ]'), ' ');

/// Coupe [texte] en lignes de [largeur] caractères au plus (aux espaces).
List<String> couper(String texte, int largeur) {
  final lignes = <String>[];
  var courante = '';
  for (final mot in texte.split(RegExp(r'\s+')).where((m) => m.isNotEmpty)) {
    var m = mot;
    while (m.length > largeur) {
      if (courante.isNotEmpty) {
        lignes.add(courante);
        courante = '';
      }
      lignes.add(m.substring(0, largeur));
      m = m.substring(largeur);
    }
    if (courante.isEmpty) {
      courante = m;
    } else if (courante.length + 1 + m.length <= largeur) {
      courante = '$courante $m';
    } else {
      lignes.add(courante);
      courante = m;
    }
  }
  if (courante.isNotEmpty) lignes.add(courante);
  return lignes;
}

/// « gauche ........ droite » sur [largeur] caractères.
String deuxColonnes(String gauche, String droite, int largeur) {
  final espace = largeur - gauche.length - droite.length;
  if (espace >= 1) return '$gauche${' ' * espace}$droite';
  // Trop long : la partie gauche est tronquée.
  final g = gauche.substring(
    0,
    (largeur - droite.length - 1).clamp(0, gauche.length),
  );
  return '$g ${droite.padLeft(largeur - g.length - 1)}';
}

/// Met le reçu en page pour un papier de [largeur].
List<LigneTicket> mettreEnPage(
  Recu r,
  LibellesRecu l, {
  LargeurTicket largeur = LargeurTicket.mm58,
}) {
  final n = largeur.colonnes;
  final d = r.date;
  final quand =
      '${_deux(d.day)}/${_deux(d.month)}/${d.year} ${_deux(d.hour)}:${_deux(d.minute)}';
  String m(int c, Devise dv) => _simple(formaterMontant(c, dv));

  return [
    for (final t in couper(r.pharmacie, n ~/ 2))
      LigneTicket(t, alignement: Alignement.centre, gras: true, grand: true),
    if (r.adresse != null)
      for (final t in couper(r.adresse!, n))
        LigneTicket(t, alignement: Alignement.centre),
    if (r.telephone != null)
      LigneTicket(r.telephone!, alignement: Alignement.centre),
    const LigneTicket.separateur(),
    if (r.annulee)
      LigneTicket(
        l.annulee,
        alignement: Alignement.centre,
        gras: true,
        grand: true,
      ),
    LigneTicket(deuxColonnes(l.vente, r.numero, n)),
    LigneTicket(deuxColonnes(l.date, quand, n)),
    if (r.vendeur != null) LigneTicket(deuxColonnes(l.vendeur, r.vendeur!, n)),
    if (r.client != null) LigneTicket(deuxColonnes(l.client, r.client!, n)),
    const LigneTicket.separateur(),
    for (final a in r.articles) ...[
      for (final t in couper(a.designation, n)) LigneTicket(t, gras: true),
      LigneTicket(
        deuxColonnes(
          '  ${a.quantite} ${a.unite} x ${m(a.prixUnitaire, r.devise)}',
          m(a.total, r.devise),
          n,
        ),
      ),
    ],
    const LigneTicket.separateur(),
    LigneTicket(deuxColonnes(l.total, m(r.total, r.devise), n), gras: true),
    LigneTicket(deuxColonnes(l.soit, m(r.totalAutreDevise, r.autreDevise), n)),
    LigneTicket(deuxColonnes(l.taux, _simple(formaterTaux(r.taux)), n)),
    LigneTicket(deuxColonnes(l.paiement, r.modePaiement, n)),
    if (r.reference != null)
      LigneTicket(deuxColonnes(l.reference, r.reference!, n)),
    if (r.nomPatient != null)
      LigneTicket(deuxColonnes(l.patient, r.nomPatient!, n)),
    if (r.nomPrescripteur != null)
      LigneTicket(deuxColonnes(l.prescripteur, r.nomPrescripteur!, n)),
    const LigneTicket.separateur(),
    LigneTicket(l.merci, alignement: Alignement.centre),
  ];
}

/// Version texte (aperçu à l'écran, tests).
String enTexte(List<LigneTicket> lignes, LargeurTicket largeur) {
  final n = largeur.colonnes;
  return lignes
      .map((l) {
        if (l.estSeparateur) return '-' * n;
        final largeurUtile = l.grand ? n ~/ 2 : n;
        final t = l.texte.length > largeurUtile
            ? l.texte.substring(0, largeurUtile)
            : l.texte;
        return switch (l.alignement) {
          Alignement.gauche => t,
          Alignement.droite => t.padLeft(n),
          Alignement.centre =>
            ' ' * ((n - (l.grand ? t.length * 2 : t.length)) ~/ 2).clamp(0, n) +
                t,
        };
      })
      .join('\n');
}
