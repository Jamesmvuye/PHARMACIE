import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';
import 'package:pharmagest/core/utils/dates.dart';

part 'lots_dao.g.dart';

/// Accès aux lots. Volontairement AUCUNE méthode ne permet de fixer
/// directement une quantité : le stock ne bouge que par les achats
/// (création de lot), les ventes (décrément), leurs annulations, le
/// RETRAIT d'un lot (rappel/contrefaçon : toujours vers 0, motif obligatoire)
/// et la CORRECTION D'INVENTAIRE (motif obligatoire, audit par lot).
@DriftAccessor(tables: [Lots])
class LotsDao extends DatabaseAccessor<AppDatabase> with _$LotsDaoMixin {
  LotsDao(super.attachedDatabase);

  /// Crée un lot (entrée en stock). Utilisé par les achats et pour la
  /// reprise du stock initial d'une pharmacie.
  Future<Lot> ajouterLot({
    required String produitId,
    required DateTime dateExpiration,
    required int quantiteUnites,
    required int prixAchatUnitaire,
    required Devise devise,
    String? numeroLot,
  }) {
    if (quantiteUnites <= 0) {
      throw ArgumentError('La quantité du lot doit être positive.');
    }
    return transaction(() async {
      final lot = await into(lots).insertReturning(
        LotsCompanion.insert(
          produitId: produitId,
          numeroLot: Value(numeroLot),
          dateExpiration: dateExpiration,
          quantiteInitialeUnites: quantiteUnites,
          quantiteRestanteUnites: quantiteUnites,
          prixAchatUnitaire: Value(prixAchatUnitaire),
          devise: devise,
        ),
      );
      await attachedDatabase.journalAuditDao.enregistrer(
        action: ActionsAudit.modificationStock,
        nomTable: 'lots',
        enregistrementId: lot.id,
        ancienneValeur: jsonEncode({
          'produit_id': produitId,
          'quantite_restante_unites': 0,
        }),
        nouvelleValeur: jsonEncode({
          'produit_id': produitId,
          'quantite_restante_unites': quantiteUnites,
          'motif': 'entrée de lot',
        }),
      );
      return lot;
    });
  }

  Future<List<Lot>> lotsDuProduit(String produitId) {
    return (select(lots)
          ..where(
            (l) => l.produitId.equals(produitId) & l.deleted.equals(false),
          )
          ..orderBy([(l) => OrderingTerm.asc(l.dateExpiration)]))
        .get();
  }

  /// Lots encore en stock qui expirent avant la fin du jour [date]
  /// (y compris ceux déjà expirés) : alimente les alertes de péremption.
  Future<List<Lot>> lotsExpirantAvant(DateTime date) {
    return (select(lots)
          ..where(
            (l) =>
                l.deleted.equals(false) &
                l.quantiteRestanteUnites.isBiggerThanValue(0) &
                l.dateExpiration.isSmallerThanValue(debutDuJourSuivant(date)),
          )
          ..orderBy([(l) => OrderingTerm.asc(l.dateExpiration)]))
        .get();
  }

  Future<Lot?> parId(String id) =>
      (select(lots)..where((l) => l.id.equals(id))).getSingleOrNull();

  /// Retire un lot de la vente (lot rappelé, contrefait…) : sa quantité
  /// restante passe à 0 et le [motif] est conservé sur le lot ET dans le
  /// journal d'audit (quantité avant/après). Irréversible.
  Future<Lot> retirerLot(String lotId, {required String motif}) {
    final m = motif.trim();
    if (m.isEmpty) {
      throw ArgumentError('Le motif du retrait est obligatoire.');
    }
    return transaction(() async {
      final avant = await parId(lotId);
      if (avant == null || avant.deleted) {
        throw StateError('Lot introuvable.');
      }
      if (avant.retireLe != null) {
        throw StateError('Ce lot est déjà retiré.');
      }
      await attachedDatabase.modifier(
        lots,
        lotId,
        LotsCompanion(
          quantiteRestanteUnites: const Value(0),
          motifRetrait: Value(m),
          retireLe: Value(DateTime.now()),
        ),
      );
      await attachedDatabase.journalAuditDao.enregistrer(
        action: ActionsAudit.retraitLot,
        nomTable: 'lots',
        enregistrementId: lotId,
        ancienneValeur: jsonEncode({
          'produit_id': avant.produitId,
          'numero_lot': avant.numeroLot,
          'quantite_restante_unites': avant.quantiteRestanteUnites,
        }),
        nouvelleValeur: jsonEncode({
          'produit_id': avant.produitId,
          'numero_lot': avant.numeroLot,
          'quantite_restante_unites': 0,
          'motif': m,
        }),
      );
      return (await parId(lotId))!;
    });
  }

  /// Correction après INVENTAIRE PHYSIQUE : amène le stock vendable du
  /// produit à [compteUnites] (ce qui a été compté). Motif obligatoire,
  /// chaque lot touché est inscrit au journal d'audit (avant/après).
  ///
  /// - Manquant : les unités sont retirées des lots, celui qui expire le
  ///   plus tôt d'abord (FEFO).
  /// - Excédent : un NOUVEAU lot est créé, avec la date d'expiration lue
  ///   sur les boîtes ([expirationExcedent], obligatoire) et le prix
  ///   d'achat du dernier lot du produit (pour le calcul du bénéfice).
  ///
  /// Retourne l'écart appliqué (compté − théorique). Le droit de corriger
  /// (propriétaire ou gérant) est vérifié par `InventaireService`.
  Future<int> ajusterInventaire({
    required String produitId,
    required int compteUnites,
    required String motif,
    DateTime? expirationExcedent,
  }) {
    final m = motif.trim();
    if (m.isEmpty) {
      throw ArgumentError('Le motif de la correction est obligatoire.');
    }
    if (compteUnites < 0) {
      throw ArgumentError('La quantité comptée ne peut pas être négative.');
    }
    return transaction(() async {
      final stockDao = attachedDatabase.stockDao;
      final theorique = await stockDao.stockProduit(produitId);
      final ecart = compteUnites - theorique;
      if (ecart == 0) return 0;

      Future<void> tracer(Lot? lot, int avant, int apres) =>
          attachedDatabase.journalAuditDao.enregistrer(
            action: ActionsAudit.ajustementInventaire,
            nomTable: 'lots',
            enregistrementId: lot?.id ?? produitId,
            ancienneValeur: jsonEncode({
              'produit_id': produitId,
              'quantite_restante_unites': avant,
              'stock_theorique': theorique,
            }),
            nouvelleValeur: jsonEncode({
              'produit_id': produitId,
              'quantite_restante_unites': apres,
              'stock_compte': compteUnites,
              'ecart': ecart,
              'motif': m,
            }),
          );

      if (ecart < 0) {
        var aRetirer = -ecart;
        for (final lot in await stockDao.lotsDisponibles(produitId)) {
          if (aRetirer == 0) break;
          final part = lot.quantiteRestanteUnites < aRetirer
              ? lot.quantiteRestanteUnites
              : aRetirer;
          final apres = lot.quantiteRestanteUnites - part;
          await attachedDatabase.modifier(
            lots,
            lot.id,
            LotsCompanion(quantiteRestanteUnites: Value(apres)),
          );
          await tracer(lot, lot.quantiteRestanteUnites, apres);
          aRetirer -= part;
        }
        return ecart;
      }

      final expiration = expirationExcedent;
      if (expiration == null) {
        throw ArgumentError(
          "La date d'expiration des unités en trop est obligatoire.",
        );
      }
      if (expiration.isBefore(debutDuJour(DateTime.now()))) {
        throw ArgumentError(
          'Des unités périmées ne peuvent pas être ajoutées.',
        );
      }
      final dernier =
          await (select(lots)
                ..where(
                  (l) =>
                      l.produitId.equals(produitId) & l.deleted.equals(false),
                )
                ..orderBy([(l) => OrderingTerm.desc(l.createdAt)])
                ..limit(1))
              .getSingleOrNull();
      final lot = await into(lots).insertReturning(
        LotsCompanion.insert(
          produitId: produitId,
          numeroLot: const Value('INVENTAIRE'),
          dateExpiration: expiration,
          quantiteInitialeUnites: ecart,
          quantiteRestanteUnites: ecart,
          prixAchatUnitaire: Value(dernier?.prixAchatUnitaire ?? 0),
          devise: dernier?.devise ?? Devise.usd,
        ),
      );
      await tracer(lot, 0, ecart);
      return ecart;
    });
  }

  Future<void> supprimer(String id) =>
      attachedDatabase.supprimerLogiquement(lots, id);
}
