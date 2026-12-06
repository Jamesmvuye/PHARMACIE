import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/dates.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/finance/domain/rapport_financier.dart';

enum MotifCharge { interdite, montantInvalide, descriptionObligatoire }

class ChargeRefuseeException implements Exception {
  const ChargeRefuseeException(this.motif);
  final MotifCharge motif;
  @override
  String toString() => 'ChargeRefuseeException(${motif.name})';
}

/// Finances : charges, rapport journalier/mensuel, rapport d'inventaire.
/// Tout est calculé en local à partir des ventes, lots, charges et dettes.
class FinanceService {
  FinanceService(this._db);
  final AppDatabase _db;

  // ─────────────────────────────── Charges ───────────────────────────────

  void _verifier(Utilisateur acteur) {
    if (!aLaPermission(acteur.role, Permission.finances)) {
      throw const ChargeRefuseeException(MotifCharge.interdite);
    }
  }

  /// Enregistre une charge (loyer, transport, salaires, autre). Description
  /// obligatoire pour « autre ». Tracée au journal d'audit.
  Future<Charge> ajouterCharge({
    required Utilisateur acteur,
    required TypeCharge type,
    required int montant,
    required Devise devise,
    required DateTime date,
    String? description,
  }) {
    _verifier(acteur);
    if (montant <= 0) {
      throw const ChargeRefuseeException(MotifCharge.montantInvalide);
    }
    final texte = description?.trim();
    final desc = texte == null || texte.isEmpty ? null : texte;
    if (type == TypeCharge.autre && desc == null) {
      throw const ChargeRefuseeException(MotifCharge.descriptionObligatoire);
    }
    return _db.transaction(() async {
      final c = await _db.chargesDao.ajouter(
        type: type,
        montant: montant,
        devise: devise,
        date: date,
        description: desc,
      );
      await _db.journalAuditDao.enregistrer(
        action: ActionsAudit.creation,
        nomTable: 'charges',
        enregistrementId: c.id,
        utilisateurId: acteur.id,
        nouvelleValeur: jsonEncode({
          'type': type.code,
          'montant': montant,
          'devise': devise.code,
          'date': date.toIso8601String().substring(0, 10),
          'description': ?desc,
        }),
      );
      return c;
    });
  }

  /// Suppression logique (audit `suppression` automatique).
  Future<void> supprimerCharge({
    required Utilisateur acteur,
    required String id,
  }) {
    _verifier(acteur);
    return _db.chargesDao.supprimer(id);
  }

  Future<List<Charge>> charges(DateTime debut, DateTime fin) =>
      _db.chargesDao.listerEntre(debut, fin);

  // ─────────────────────────────── Rapport ───────────────────────────────

  /// Rapport de la période ([PeriodeRapport.jour] ou [PeriodeRapport.mois])
  /// qui contient [date].
  Future<RapportFinancier> rapport(
    PeriodeRapport periode,
    DateTime date, {
    DateTime? maintenant,
  }) async {
    final now = maintenant ?? DateTime.now();
    final (debut, fin) = bornesPeriode(periode, date);
    // Taux de référence : celui de la fin de la période, ou d'aujourd'hui
    // si la période n'est pas terminée.
    final finRef = fin.isAfter(now)
        ? now
        : fin.subtract(const Duration(seconds: 1));
    final taux = (await _db.tauxChangeDao.tauxDuJour(aLaDate: finRef))
        ?.usdVersCdf;
    var nonConvertis = false;

    /// Convertit en centimes USD ; [tauxMontant] = taux propre au montant.
    int usd(int centimes, Devise devise, [double? tauxMontant]) {
      if (devise == Devise.usd || centimes == 0) return centimes;
      final t = tauxMontant ?? taux;
      if (t == null) {
        nonConvertis = true;
        return 0;
      }
      return convertir(centimes, Devise.cdf, Devise.usd, t);
    }

    Devise devise(String code) =>
        Devise.values.firstWhere((d) => d.code == code);

    final variables = [Variable<DateTime>(debut), Variable<DateTime>(fin)];

    // Ventes validées de la période.
    final ventes = await _db
        .customSelect(
          '''
SELECT id, date, total, devise, taux_du_jour FROM ventes
 WHERE deleted = 0 AND statut = 'validee' AND date >= ? AND date < ?''',
          variables: variables,
          readsFrom: {_db.ventes},
        )
        .get();

    // Jour de chaque vente et taux de la vente.
    final jourDe = <String, DateTime>{};
    final tauxDe = <String, double>{};
    final parJour = <DateTime, (int, int, int)>{}; // ventes, coût, nombre
    var ca = 0;
    for (final v in ventes) {
      final id = v.read<String>('id');
      final jour = debutDuJour(v.read<DateTime>('date'));
      final t = v.read<double>('taux_du_jour');
      jourDe[id] = jour;
      tauxDe[id] = t;
      final montant = usd(
        v.read<int>('total'),
        devise(v.read<String>('devise')),
        t,
      );
      ca += montant;
      final (a, b, n) = parJour[jour] ?? (0, 0, 0);
      parJour[jour] = (a + montant, b, n + 1);
    }

    // Coût d'achat : prix d'achat copié sur chaque ligne (devise du lot).
    final lignes = await _db
        .customSelect(
          '''
SELECT lv.vente_id, lv.quantite_unites, lv.prix_achat_unitaire, l.devise
  FROM lignes_vente lv
  JOIN ventes v ON v.id = lv.vente_id
  JOIN lots l ON l.id = lv.lot_id
 WHERE lv.deleted = 0 AND v.deleted = 0 AND v.statut = 'validee'
   AND v.date >= ? AND v.date < ?''',
          variables: variables,
          readsFrom: {_db.lignesVente, _db.ventes, _db.lots},
        )
        .get();
    var cout = 0;
    var sansPrix = 0;
    for (final l in lignes) {
      final venteId = l.read<String>('vente_id');
      final prix = l.read<int>('prix_achat_unitaire');
      if (prix == 0) sansPrix++;
      final montant = usd(
        l.read<int>('quantite_unites') * prix,
        devise(l.read<String>('devise')),
        tauxDe[venteId],
      );
      cout += montant;
      final jour = jourDe[venteId]!;
      final (a, b, n) = parJour[jour]!;
      parJour[jour] = (a, b + montant, n);
    }

    // Charges de la période, au taux de leur jour.
    final chargesParType = <TypeCharge, int>{};
    for (final c in await _db.chargesDao.listerEntre(debut, fin)) {
      final t = (await _db.tauxChangeDao.tauxDuJour(aLaDate: c.date))
          ?.usdVersCdf;
      chargesParType[c.type] =
          (chargesParType[c.type] ?? 0) + usd(c.montant, c.devise, t);
    }

    // Stock actuel au prix d'achat (vendable / périmé).
    var stock = 0;
    var perime = 0;
    final lots =
        await (_db.select(_db.lots)..where(
              (l) =>
                  l.deleted.equals(false) &
                  l.quantiteRestanteUnites.isBiggerThanValue(0),
            ))
            .get();
    final produitsActifs = {
      for (final p in await (_db.select(
        _db.produits,
      )..where((p) => p.deleted.equals(false))).get())
        p.id,
    };
    final aujourdhui = debutDuJour(now);
    for (final l in lots) {
      if (!produitsActifs.contains(l.produitId)) continue;
      final valeur = usd(
        l.quantiteRestanteUnites * l.prixAchatUnitaire,
        l.devise,
      );
      if (l.dateExpiration.isBefore(aujourdhui)) {
        perime += valeur;
      } else {
        stock += valeur;
      }
    }

    // Dettes clients non payées (reste dû actuel).
    var dettes = 0;
    for (final d in await _db.dettesDao.dettesEnCours()) {
      dettes += usd(d.montant - d.montantPaye, d.devise);
    }

    final jours = <JourFinancier>[];
    for (var j = debut; j.isBefore(fin); j = debutDuJourSuivant(j)) {
      final (a, b, n) = parJour[j] ?? (0, 0, 0);
      jours.add(
        JourFinancier(jour: j, ventes: a, coutAchat: b, nombreVentes: n),
      );
    }

    return RapportFinancier(
      periode: periode,
      debut: debut,
      fin: fin,
      taux: taux,
      chiffreAffaires: ca,
      coutAchat: cout,
      chargesParType: chargesParType,
      valeurStock: stock,
      valeurPerimee: perime,
      dettesClients: dettes,
      nombreVentes: ventes.length,
      lignesSansPrixAchat: sansPrix,
      montantsNonConvertis: nonConvertis,
      jours: jours,
    );
  }

  // ───────────────────── Rapport d'inventaire et de lots ─────────────────────

  /// Tous les lots avec du reste (périmés compris), par désignation puis
  /// expiration : document pour l'inspection.
  Future<List<LigneLotInventaire>> lotsPourInspection({
    DateTime? maintenant,
  }) async {
    final now = maintenant ?? DateTime.now();
    final produits = {
      for (final p in await (_db.select(
        _db.produits,
      )..where((p) => p.deleted.equals(false))).get())
        p.id: p,
    };
    final lignes = await _db
        .customSelect(
          '''
SELECT l.produit_id, l.numero_lot, l.date_expiration,
       l.quantite_restante_unites, l.prix_achat_unitaire, l.devise,
       c.nom AS categorie,
       (SELECT f.nom FROM lignes_achat la
          JOIN achats a ON a.id = la.achat_id
          JOIN fournisseurs f ON f.id = a.fournisseur_id
         WHERE la.lot_id = l.id LIMIT 1) AS fournisseur
  FROM lots l
  JOIN produits p ON p.id = l.produit_id
  LEFT JOIN categories c ON c.id = p.categorie_id AND c.deleted = 0
 WHERE l.deleted = 0 AND p.deleted = 0 AND l.quantite_restante_unites > 0
 ORDER BY p.designation_normalisee, l.date_expiration, l.id''',
          readsFrom: {
            _db.lots,
            _db.produits,
            _db.categories,
            _db.lignesAchat,
            _db.achats,
            _db.fournisseurs,
          },
        )
        .get();
    return [
      for (final r in lignes)
        if (produits[r.read<String>('produit_id')] case final p?)
          () {
            final exp = r.read<DateTime>('date_expiration');
            final etat = etatPeremption(exp, maintenant: now);
            return LigneLotInventaire(
              produit: p,
              categorie: r.readNullable<String>('categorie'),
              numeroLot: r.readNullable<String>('numero_lot'),
              dateExpiration: exp,
              quantiteUnites: r.read<int>('quantite_restante_unites'),
              prixAchatUnitaire: r.read<int>('prix_achat_unitaire'),
              devise: Devise.values.firstWhere(
                (d) => d.code == r.read<String>('devise'),
              ),
              fournisseur: r.readNullable<String>('fournisseur'),
              perime: etat == EtatPeremption.perime,
              bientot: etat == EtatPeremption.bientot,
            );
          }(),
    ];
  }
}
