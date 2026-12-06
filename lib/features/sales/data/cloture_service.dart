import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/dates.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/sales/domain/paiement_mobile.dart';

/// Montants par devise (centimes), devises absentes = 0.
typedef ParDevise = Map<Devise, int>;

int _de(ParDevise m, Devise d) => m[d] ?? 0;

/// Ce que la caisse doit contenir depuis la dernière clôture.
class EtatCaisse {
  const EtatCaisse({
    required this.debut,
    required this.fin,
    required this.ventesEspeces,
    required this.remboursementsEspeces,
    required this.mobileMoney,
    required this.credit,
    required this.nombreVentes,
    required this.nombreAnnulees,
  });

  /// Période [debut, fin).
  final DateTime debut;
  final DateTime fin;

  /// Ventes payées en espèces (ventes annulées exclues).
  final ParDevise ventesEspeces;

  /// Remboursements de dettes reçus en espèces.
  final ParDevise remboursementsEspeces;

  /// Mobile Money (ventes + remboursements), HORS caisse : par mode.
  final Map<ModePaiement, ParDevise> mobileMoney;

  /// Ventes à crédit (aucun argent reçu).
  final ParDevise credit;
  final int nombreVentes;
  final int nombreAnnulees;

  /// ATTENDU dans le tiroir = espèces seulement.
  int attendu(Devise d) =>
      _de(ventesEspeces, d) + _de(remboursementsEspeces, d);

  Map<String, Object?> versJson() => {
    'ventes_especes': _json(ventesEspeces),
    'remboursements_especes': _json(remboursementsEspeces),
    'mobile_money': {
      for (final e in mobileMoney.entries) e.key.code: _json(e.value),
    },
    'credit': _json(credit),
    'nombre_ventes': nombreVentes,
    'nombre_annulees': nombreAnnulees,
  };

  /// Détail figé d'une clôture enregistrée (réimpression à l'identique).
  factory EtatCaisse.depuisCloture(ClotureCaisse c) {
    final j = c.details == null
        ? const <String, Object?>{}
        : jsonDecode(c.details!) as Map<String, Object?>;
    ParDevise lire(Object? o) => {
      for (final e in ((o as Map?) ?? const {}).entries)
        Devise.values.firstWhere((d) => d.code == e.key): e.value as int,
    };
    return EtatCaisse(
      debut: c.debut ?? c.date,
      fin: c.date,
      ventesEspeces: lire(j['ventes_especes']),
      remboursementsEspeces: lire(j['remboursements_especes']),
      mobileMoney: {
        for (final e in ((j['mobile_money'] as Map?) ?? const {}).entries)
          ModePaiement.values.firstWhere((m) => m.code == e.key): lire(e.value),
      },
      credit: lire(j['credit']),
      nombreVentes: (j['nombre_ventes'] as int?) ?? 0,
      nombreAnnulees: (j['nombre_annulees'] as int?) ?? 0,
    );
  }

  static Map<String, int> _json(ParDevise m) => {
    for (final e in m.entries)
      if (e.value != 0) e.key.code: e.value,
  };
}

enum MotifCloture { interdite, montantNegatif }

class ClotureRefuseeException implements Exception {
  const ClotureRefuseeException(this.motif);
  final MotifCloture motif;
  @override
  String toString() => 'ClotureRefuseeException(${motif.name})';
}

/// Clôture de caisse : une seule caisse (le tiroir du comptoir), clôturée
/// par équipes successives. Chaque clôture couvre tout ce qui a été
/// encaissé depuis la clôture précédente (par n'importe quel utilisateur),
/// ou depuis le début du jour s'il n'y en a jamais eu.
class ClotureService {
  ClotureService(this._db);
  final AppDatabase _db;

  Future<DateTime> _debutPeriode(DateTime maintenant) async =>
      (await _db.cloturesCaisseDao.derniere())?.date ?? debutDuJour(maintenant);

  Future<EtatCaisse> etatActuel({DateTime? maintenant}) async {
    final fin = maintenant ?? DateTime.now();
    return _calculer(await _debutPeriode(fin), fin);
  }

  Future<EtatCaisse> _calculer(DateTime debut, DateTime fin) async {
    void ajouter(ParDevise m, Devise d, int v) => m[d] = (m[d] ?? 0) + v;
    final especes = <Devise, int>{};
    final remboursements = <Devise, int>{};
    final mobile = <ModePaiement, ParDevise>{};
    final credit = <Devise, int>{};
    var nombre = 0;
    var annulees = 0;

    final ventes =
        await (_db.select(_db.ventes)..where(
              (v) =>
                  v.deleted.equals(false) &
                  v.date.isBiggerOrEqualValue(debut) &
                  v.date.isSmallerThanValue(fin),
            ))
            .get();
    for (final v in ventes) {
      if (v.statut == StatutVente.annulee) {
        annulees++;
        continue;
      }
      nombre++;
      switch (v.modePaiement) {
        case ModePaiement.especes:
          ajouter(especes, v.devise, v.total);
        case ModePaiement.credit:
          ajouter(credit, v.devise, v.total);
        case final m when modesMobileMoney.contains(m):
          ajouter(mobile.putIfAbsent(m, () => {}), v.devise, v.total);
        case _:
          break;
      }
    }

    final paiements = await _db
        .customSelect(
          '''
SELECT p.montant, p.mode_paiement, d.devise
  FROM paiements_dette p
  JOIN dettes d ON d.id = p.dette_id
 WHERE p.deleted = 0 AND p.date >= ? AND p.date < ?''',
          variables: [Variable<DateTime>(debut), Variable<DateTime>(fin)],
          readsFrom: {_db.paiementsDette, _db.dettes},
        )
        .get();
    for (final p in paiements) {
      final devise = Devise.values.firstWhere(
        (d) => d.code == p.read<String>('devise'),
      );
      final mode = ModePaiement.values.firstWhere(
        (m) => m.code == p.read<String>('mode_paiement'),
      );
      final montant = p.read<int>('montant');
      if (mode == ModePaiement.especes) {
        ajouter(remboursements, devise, montant);
      } else if (modesMobileMoney.contains(mode)) {
        ajouter(mobile.putIfAbsent(mode, () => {}), devise, montant);
      }
    }

    return EtatCaisse(
      debut: debut,
      fin: fin,
      ventesEspeces: especes,
      remboursementsEspeces: remboursements,
      mobileMoney: mobile,
      credit: credit,
      nombreVentes: nombre,
      nombreAnnulees: annulees,
    );
  }

  /// Enregistre la clôture : le montant attendu est RECALCULÉ ici (au
  /// moment exact de la clôture), l'écart = compté − attendu. Définitive.
  Future<ClotureCaisse> cloturer({
    required Utilisateur acteur,
    required int compteUsd,
    required int compteCdf,
    String? commentaire,
    DateTime? maintenant,
  }) {
    if (!aLaPermission(acteur.role, Permission.clotureCaisse)) {
      throw const ClotureRefuseeException(MotifCloture.interdite);
    }
    if (compteUsd < 0 || compteCdf < 0) {
      throw const ClotureRefuseeException(MotifCloture.montantNegatif);
    }
    return _db.transaction(() async {
      final etat = await etatActuel(maintenant: maintenant);
      final texte = commentaire?.trim();
      return _db.cloturesCaisseDao.enregistrer(
        attenduUsd: etat.attendu(Devise.usd),
        attenduCdf: etat.attendu(Devise.cdf),
        compteUsd: compteUsd,
        compteCdf: compteCdf,
        utilisateurId: acteur.id,
        commentaire: texte == null || texte.isEmpty ? null : texte,
        date: etat.fin,
        debut: etat.debut,
        details: jsonEncode(etat.versJson()),
      );
    });
  }

  /// Dernières clôtures avec le nom de qui les a faites.
  Future<List<(ClotureCaisse, String?)>> historique({int limite = 30}) async {
    final noms = {
      for (final u in await _db.utilisateursDao.listerTous()) u.id: u.nom,
    };
    return [
      for (final c in await _db.cloturesCaisseDao.dernieres(limite: limite))
        (c, noms[c.utilisateurId]),
    ];
  }
}
