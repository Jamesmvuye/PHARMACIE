import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/sales/data/cloture_service.dart';
import 'package:pharmagest/features/sales/domain/recu.dart';

/// Textes traduits du ticket de clôture (fournis par l'écran).
class LibellesCloture {
  const LibellesCloture({
    required this.titre,
    required this.date,
    required this.caissier,
    required this.periode,
    required this.ventes,
    required this.especes,
    required this.ventesEspeces,
    required this.remboursements,
    required this.attendu,
    required this.compte,
    required this.ecart,
    required this.horsCaisse,
    required this.credit,
    required this.modePaiement,
    required this.commentaire,
    required this.signature,
  });

  final String titre;
  final String date;
  final String caissier;

  /// « du 04/12 08:00 au 04/12 18:30 »
  final String Function(String debut, String fin) periode;

  /// « Ventes : 12 (annulées : 1) »
  final String Function(int ventes, int annulees) ventes;
  final String especes;
  final String ventesEspeces;
  final String remboursements;
  final String attendu;
  final String compte;
  final String ecart;

  /// « MOBILE MONEY (hors caisse) »
  final String horsCaisse;
  final String credit;
  final String Function(ModePaiement) modePaiement;
  final String commentaire;
  final String signature;
}

String _deux(int n) => n.toString().padLeft(2, '0');
String _dateHeure(DateTime d) =>
    '${_deux(d.day)}/${_deux(d.month)}/${d.year} ${_deux(d.hour)}:${_deux(d.minute)}';

/// Espaces insécables (formats français) → espaces simples.
String _s(String t) => t.replaceAll(RegExp('[  ]'), ' ');

/// Ticket de clôture, à partir des chiffres FIGÉS de la clôture.
List<LigneTicket> ticketCloture({
  required ClotureCaisse cloture,
  required String pharmacie,
  required String? caissier,
  required LibellesCloture libelles,
  LargeurTicket largeur = LargeurTicket.mm58,
}) {
  final l = libelles;
  final n = largeur.colonnes;
  final etat = EtatCaisse.depuisCloture(cloture);
  String m(int c, Devise d) => _s(formaterMontant(c, d));
  LigneTicket col(String g, String d, {bool gras = false}) =>
      LigneTicket(deuxColonnes(g, d, n), gras: gras);

  final compte = {Devise.usd: cloture.compteUsd, Devise.cdf: cloture.compteCdf};
  final attendu = {
    Devise.usd: cloture.attenduUsd,
    Devise.cdf: cloture.attenduCdf,
  };
  final ecart = {Devise.usd: cloture.ecartUsd, Devise.cdf: cloture.ecartCdf};

  final lignes = <LigneTicket>[
    for (final s in couper(pharmacie, n))
      LigneTicket(s, alignement: Alignement.centre, gras: true),
    LigneTicket(l.titre, alignement: Alignement.centre, gras: true),
    col(l.date, _dateHeure(cloture.date)),
    if (caissier != null) col(l.caissier, caissier),
    for (final s in couper(
      l.periode(_dateHeure(etat.debut), _dateHeure(etat.fin)),
      n,
    ))
      LigneTicket(s),
    LigneTicket(l.ventes(etat.nombreVentes, etat.nombreAnnulees)),
    const LigneTicket.separateur(),
    LigneTicket(l.especes, gras: true),
  ];
  for (final d in Devise.values) {
    final ventes = etat.ventesEspeces[d] ?? 0;
    final remb = etat.remboursementsEspeces[d] ?? 0;
    lignes
      ..add(col(l.ventesEspeces, m(ventes, d)))
      ..addAll([if (remb != 0) col(l.remboursements, m(remb, d))])
      ..add(col(l.attendu, m(attendu[d]!, d), gras: true))
      ..add(col(l.compte, m(compte[d]!, d), gras: true))
      ..add(col(l.ecart, _s(formaterEcart(ecart[d]!, d)), gras: true))
      ..add(const LigneTicket(' ')); // ligne vide entre USD et CDF
  }
  final mobile = etat.mobileMoney.entries.where(
    (e) => e.value.values.any((v) => v != 0),
  );
  if (mobile.isNotEmpty) {
    lignes
      ..add(const LigneTicket.separateur())
      ..add(LigneTicket(l.horsCaisse, gras: true));
    for (final e in mobile) {
      for (final d in Devise.values) {
        final v = e.value[d] ?? 0;
        if (v != 0) lignes.add(col(l.modePaiement(e.key), m(v, d)));
      }
    }
  }
  if (etat.credit.values.any((v) => v != 0)) {
    lignes
      ..add(const LigneTicket.separateur())
      ..addAll([
        for (final d in Devise.values)
          if ((etat.credit[d] ?? 0) != 0) col(l.credit, m(etat.credit[d]!, d)),
      ]);
  }
  if (cloture.commentaire != null) {
    lignes
      ..add(const LigneTicket.separateur())
      ..add(LigneTicket(l.commentaire, gras: true))
      ..addAll([
        for (final s in couper(cloture.commentaire!, n)) LigneTicket(s),
      ]);
  }
  lignes
    ..add(const LigneTicket.separateur())
    ..add(LigneTicket(l.signature))
    ..add(const LigneTicket(' '));
  return lignes;
}
