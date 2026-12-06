import 'dart:typed_data';

import 'package:excel/excel.dart' as xl;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/finance/domain/rapport_financier.dart';
import 'package:pharmagest/features/finance/presentation/libelles_finance.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/purchases/presentation/libelles_achats.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

/// Les polices PDF intégrées (Helvetica) ne couvrent que le Latin-1 :
/// on remplace les espaces fines, tirets longs, etc. Aucune police n'est
/// téléchargée (contrainte : léger et hors ligne).
String textePdf(String s) {
  final r = s
      .replaceAll(' ', ' ')
      .replaceAll(' ', ' ')
      .replaceAll('−', '-')
      .replaceAll('—', '-')
      .replaceAll('–', '-')
      .replaceAll('…', '...')
      .replaceAll('’', "'")
      .replaceAll('≈', '~')
      .replaceAll('œ', 'oe')
      .replaceAll('Œ', 'OE');
  return String.fromCharCodes(r.runes.map((c) => c > 0xFF ? 0x3F : c));
}

/// Une ligne « libellé / USD / équivalent CDF » du rapport.
typedef LigneRapport = (String libelle, int usd);

List<LigneRapport> lignesRapport(AppLocalizations t, RapportFinancier r) => [
  (t.financeChiffreAffaires, r.chiffreAffaires),
  (t.financeCoutAchat, r.coutAchat),
  (t.financeBeneficeBrut, r.beneficeBrut),
  for (final type in TypeCharge.values)
    if ((r.chargesParType[type] ?? 0) != 0)
      ('  ${t.typeCharge(type)}', r.chargesParType[type]!),
  (t.financeCharges, r.charges),
  (t.financeGainNet, r.gainNet),
  (t.financeValeurStock, r.valeurStock),
  if (r.valeurPerimee != 0) (t.financeValeurPerimee, r.valeurPerimee),
  (t.financeDettes, r.dettesClients),
];

String _cdf(RapportFinancier r, int usd) {
  final c = r.enCdf(usd);
  return c == null ? '—' : formaterMontant(c, Devise.cdf);
}

List<String> avertissements(AppLocalizations t, RapportFinancier r) => [
  if (r.lignesSansPrixAchat > 0) t.financeSansPrixAchat(r.lignesSansPrixAchat),
  if (r.montantsNonConvertis) t.financeTauxManquant,
];

pw.Widget _entete(String pharmacie, String titre, String sousTitre) =>
    pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          textePdf(pharmacie),
          style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        pw.Text(textePdf(titre), style: const pw.TextStyle(fontSize: 14)),
        pw.Text(textePdf(sousTitre), style: const pw.TextStyle(fontSize: 10)),
        pw.SizedBox(height: 12),
      ],
    );

pw.Widget _tableau(
  List<String> entetes,
  List<List<String>> lignes, {
  Set<int> aDroite = const {},
}) => pw.TableHelper.fromTextArray(
  headers: [for (final e in entetes) textePdf(e)],
  data: [
    for (final l in lignes) [for (final c in l) textePdf(c)],
  ],
  headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
  cellStyle: const pw.TextStyle(fontSize: 9),
  headerDecoration: const pw.BoxDecoration(color: PdfColors.grey300),
  cellAlignments: {for (final i in aDroite) i: pw.Alignment.centerRight},
  cellPadding: const pw.EdgeInsets.symmetric(horizontal: 4, vertical: 3),
);

String _sousTitre(AppLocalizations t, RapportFinancier r, DateTime genere) =>
    '${t.libellePeriode(r.periode, r.debut)} · '
    '${t.financeGenereLe(formaterDateHeure(genere))} · '
    '${r.taux == null ? t.financeSansTaux : formaterTaux(r.taux!)}';

/// Rapport financier (jour ou mois) pour le comptable.
Future<Uint8List> rapportPdf({
  required AppLocalizations t,
  required String pharmacie,
  required RapportFinancier rapport,
  required List<Charge> charges,
  DateTime? genereLe,
}) {
  final r = rapport;
  final doc = pw.Document(title: t.financeTitreRapport);
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      build: (_) => [
        _entete(
          pharmacie,
          t.financeTitreRapport,
          _sousTitre(t, r, genereLe ?? DateTime.now()),
        ),
        _tableau(
          [t.financeColLibelle, t.financeColUsd, t.financeColCdf],
          [
            for (final (libelle, usd) in lignesRapport(t, r))
              [libelle, formaterMontant(usd, Devise.usd), _cdf(r, usd)],
          ],
          aDroite: {1, 2},
        ),
        pw.SizedBox(height: 6),
        pw.Text(
          textePdf(t.financeNoteActuel),
          style: const pw.TextStyle(fontSize: 8),
        ),
        for (final a in avertissements(t, r))
          pw.Text(textePdf(a), style: const pw.TextStyle(fontSize: 9)),
        if (r.periode == PeriodeRapport.mois) ...[
          pw.SizedBox(height: 14),
          pw.Text(
            textePdf(t.financeParJour),
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          _tableau(
            [
              t.colDate,
              t.financeColVentes,
              t.financeCoutAchat,
              t.financeBeneficeBrut,
              t.financeColNombre,
            ],
            [
              for (final j in r.jours)
                [
                  formaterDate(j.jour),
                  formaterMontant(j.ventes, Devise.usd),
                  formaterMontant(j.coutAchat, Devise.usd),
                  formaterMontant(j.benefice, Devise.usd),
                  '${j.nombreVentes}',
                ],
            ],
            aDroite: {1, 2, 3, 4},
          ),
        ],
        pw.SizedBox(height: 14),
        pw.Text(
          textePdf(t.financeChargesPeriode),
          style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
        ),
        pw.SizedBox(height: 4),
        if (charges.isEmpty)
          pw.Text(textePdf(t.financeAucuneCharge))
        else
          _tableau(
            [
              t.colDate,
              t.financeColType,
              t.financeColDescription,
              t.financeColMontant,
            ],
            [
              for (final c in charges)
                [
                  formaterDate(c.date),
                  t.typeCharge(c.type),
                  c.description ?? '',
                  formaterMontant(c.montant, c.devise),
                ],
            ],
            aDroite: {3},
          ),
      ],
    ),
  );
  return doc.save();
}

xl.CellValue _texte(String s) => xl.TextCellValue(s);
xl.CellValue _nombre(int centimes) => xl.DoubleCellValue(centimes / 100);

Uint8List _encoder(xl.Excel e) => Uint8List.fromList(e.encode()!);

/// Même rapport en Excel : montants en nombres (USD, CDF) pour les calculs
/// du comptable.
Uint8List rapportExcel({
  required AppLocalizations t,
  required String pharmacie,
  required RapportFinancier rapport,
  required List<Charge> charges,
  DateTime? genereLe,
}) {
  final r = rapport;
  final e = xl.Excel.createExcel();
  final defaut = e.getDefaultSheet()!;
  e.rename(defaut, t.financeFeuilleRapport);
  final s = e[t.financeFeuilleRapport];
  s.appendRow([_texte(pharmacie)]);
  s.appendRow([_texte(t.financeTitreRapport)]);
  s.appendRow([_texte(_sousTitre(t, r, genereLe ?? DateTime.now()))]);
  s.appendRow([]);
  s.appendRow([
    _texte(t.financeColLibelle),
    _texte(t.financeColUsd),
    _texte(t.financeColCdf),
  ]);
  for (final (libelle, usd) in lignesRapport(t, r)) {
    final cdf = r.enCdf(usd);
    s.appendRow([
      _texte(libelle.trim()),
      _nombre(usd),
      cdf == null ? null : _nombre(cdf),
    ]);
  }
  s.appendRow([]);
  s.appendRow([_texte(t.financeNoteActuel)]);
  for (final a in avertissements(t, r)) {
    s.appendRow([_texte(a)]);
  }
  s.setColumnWidth(0, 34);
  s.setColumnWidth(1, 16);
  s.setColumnWidth(2, 18);

  if (r.periode == PeriodeRapport.mois) {
    final j = e[t.financeFeuilleJours];
    j.appendRow([
      _texte(t.colDate),
      _texte(t.financeColVentes),
      _texte(t.financeCoutAchat),
      _texte(t.financeBeneficeBrut),
      _texte(t.financeColNombre),
    ]);
    for (final d in r.jours) {
      j.appendRow([
        _texte(formaterDate(d.jour)),
        _nombre(d.ventes),
        _nombre(d.coutAchat),
        _nombre(d.benefice),
        xl.IntCellValue(d.nombreVentes),
      ]);
    }
  }

  final c = e[t.financeFeuilleCharges];
  c.appendRow([
    _texte(t.colDate),
    _texte(t.financeColType),
    _texte(t.financeColDescription),
    _texte(t.financeColMontant),
    _texte(t.financeColDevise),
  ]);
  for (final ch in charges) {
    c.appendRow([
      _texte(formaterDate(ch.date)),
      _texte(t.typeCharge(ch.type)),
      _texte(ch.description ?? ''),
      _nombre(ch.montant),
      _texte(ch.devise.code),
    ]);
  }
  return _encoder(e);
}

List<String> _entetesLots(AppLocalizations t) => [
  t.colDesignation,
  t.colCategorie,
  t.inspectionColLot,
  t.inspectionColExpiration,
  t.colQuantite,
  t.inspectionColPrixAchat,
  t.inspectionColValeur,
  t.inspectionColFournisseur,
  t.inspectionColEtat,
];

String _etat(AppLocalizations t, LigneLotInventaire l) => l.perime
    ? t.inspectionPerime
    : l.bientot
    ? t.inspectionBientot(moisAlertePeremption)
    : t.inspectionNormal;

Map<Devise, int> _valeurParDevise(List<LigneLotInventaire> lots) {
  final r = <Devise, int>{};
  for (final l in lots) {
    r[l.devise] = (r[l.devise] ?? 0) + l.valeur;
  }
  return r;
}

String _resumeLots(AppLocalizations t, List<LigneLotInventaire> lots) {
  final valeur = _valeurParDevise(lots).entries
      .map((e) => formaterMontant(e.value, e.key))
      .join(' + ');
  return t.inspectionResume(
    lots.length,
    lots.where((l) => l.perime).length,
    valeur.isEmpty ? formaterMontant(0, Devise.usd) : valeur,
  );
}

/// Rapport d'inventaire et de lots (inspection) : chaque lot en stock,
/// périmés compris, avec n° de lot, expiration, quantité, valeur d'achat.
Future<Uint8List> inventairePdf({
  required AppLocalizations t,
  required String pharmacie,
  required List<LigneLotInventaire> lots,
  DateTime? genereLe,
}) {
  final doc = pw.Document(title: t.inspectionTitre);
  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4.landscape,
      margin: const pw.EdgeInsets.all(24),
      build: (_) => [
        _entete(
          pharmacie,
          t.inspectionTitre,
          t.financeGenereLe(formaterDateHeure(genereLe ?? DateTime.now())),
        ),
        pw.Text(textePdf(_resumeLots(t, lots))),
        pw.SizedBox(height: 8),
        _tableau(
          _entetesLots(t),
          [
            for (final l in lots)
              [
                l.produit.designation,
                l.categorie ?? '',
                l.numeroLot ?? '',
                formaterDate(l.dateExpiration),
                t.quantite(l.quantiteUnites, l.produit),
                formaterMontant(l.prixAchatUnitaire, l.devise),
                formaterMontant(l.valeur, l.devise),
                l.fournisseur ?? '',
                _etat(t, l),
              ],
          ],
          aDroite: {5, 6},
        ),
      ],
    ),
  );
  return doc.save();
}

Uint8List inventaireExcel({
  required AppLocalizations t,
  required String pharmacie,
  required List<LigneLotInventaire> lots,
  DateTime? genereLe,
}) {
  final e = xl.Excel.createExcel();
  final defaut = e.getDefaultSheet()!;
  e.rename(defaut, t.inspectionFeuille);
  final s = e[t.inspectionFeuille];
  s.appendRow([_texte(pharmacie)]);
  s.appendRow([_texte(t.inspectionTitre)]);
  s.appendRow([
    _texte(t.financeGenereLe(formaterDateHeure(genereLe ?? DateTime.now()))),
  ]);
  s.appendRow([_texte(_resumeLots(t, lots))]);
  s.appendRow([]);
  s.appendRow([
    for (final h in _entetesLots(t)) _texte(h),
    _texte(t.inspectionColUnites),
    _texte(t.financeColDevise),
  ]);
  for (final l in lots) {
    s.appendRow([
      _texte(l.produit.designation),
      _texte(l.categorie ?? ''),
      _texte(l.numeroLot ?? ''),
      _texte(formaterDate(l.dateExpiration)),
      _texte(t.quantite(l.quantiteUnites, l.produit)),
      _nombre(l.prixAchatUnitaire),
      _nombre(l.valeur),
      _texte(l.fournisseur ?? ''),
      _texte(_etat(t, l)),
      xl.IntCellValue(l.quantiteUnites),
      _texte(l.devise.code),
    ]);
  }
  s.setColumnWidth(0, 32);
  return _encoder(e);
}
