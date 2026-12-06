import 'dart:convert';
import 'dart:math';

import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/exceptions.dart';
import 'package:pharmagest/core/database/tables.dart';
import 'package:pharmagest/core/utils/dates.dart';

part 'ventes_dao.g.dart';

/// Une ligne saisie à la caisse.
class LigneVenteSaisie {
  const LigneVenteSaisie({
    required this.produitId,
    required this.quantite,
    required this.mode,
    required this.prixUnitaire,
  });

  final String produitId;

  /// Nombre de boîtes, de plaquettes ou d'unités selon [mode].
  final int quantite;
  final UniteVente mode;

  /// Prix d'une boîte, d'une plaquette ou d'une unité selon [mode],
  /// en centimes de la devise de la vente.
  final int prixUnitaire;
}

/// Ventes : chaque vente sort le stock des lots (FEFO) dans une transaction.
@DriftAccessor(tables: [Ventes, LignesVente, Lots, Produits, Dettes])
class VentesDao extends DatabaseAccessor<AppDatabase> with _$VentesDaoMixin {
  VentesDao(super.attachedDatabase);

  /// Enregistre une vente. Tout ou rien : si un produit manque de stock,
  /// [StockInsuffisantException] est levée et RIEN n'est écrit.
  /// Version gratuite (licence inactive) : au-delà de
  /// [quotaVentesGratuitParMois] ventes dans le mois, [LicenceRequiseException].
  /// [utilisateurId] : par défaut l'utilisateur connecté.
  Future<Vente> enregistrerVente({
    required List<LigneVenteSaisie> lignes,
    required Devise devise,
    required double tauxDuJour,
    required ModePaiement modePaiement,
    String? clientId,
    String? utilisateurId,
    String? referencePaiement,
    String? nomPatient,
    String? nomPrescripteur,
    DateTime? date,
  }) {
    if (lignes.isEmpty) {
      throw ArgumentError('Une vente doit contenir au moins une ligne.');
    }
    if (modePaiement == ModePaiement.credit && clientId == null) {
      throw ArgumentError('Une vente à crédit exige un client.');
    }
    if (tauxDuJour <= 0) {
      throw ArgumentError('Le taux du jour doit être positif.');
    }
    final quand = date ?? DateTime.now();
    final vendeurId = utilisateurId ?? attachedDatabase.utilisateurCourantId;

    return transaction(() async {
      if (!await attachedDatabase.licenceEstValide()) {
        final n = await nombreVentesEnregistreesDuMois(mois: quand);
        if (n >= quotaVentesGratuitParMois) {
          throw LicenceRequiseException(ventesDuMois: n);
        }
      }
      final venteId = nouvelId();
      final numero = await _prochainNumero(quand);
      final lignesAInserer = <LignesVenteCompanion>[];
      var total = 0;

      for (final saisie in lignes) {
        if (saisie.quantite <= 0 || saisie.prixUnitaire < 0) {
          throw ArgumentError('Quantité ou prix invalide.');
        }
        final produit = await attachedDatabase.produitsDao.parId(
          saisie.produitId,
        );
        if (produit == null) {
          throw ArgumentError('Produit introuvable : ${saisie.produitId}');
        }
        final unitesParMode = switch (saisie.mode) {
          UniteVente.boite => produit.unitesParBoite,
          UniteVente.plaquette =>
            produit.unitesParPlaquette ??
                (throw ArgumentError(
                  '« ${produit.designation} » ne se vend pas à la plaquette.',
                )),
          UniteVente.detail => 1,
        };
        final unites = saisie.quantite * unitesParMode;
        final totalLigne = saisie.quantite * saisie.prixUnitaire;
        total += totalLigne;

        // Lus APRÈS les décréments des lignes précédentes (même transaction) :
        // un même produit sur deux lignes est donc bien compté.
        final lotsDispo = await attachedDatabase.stockDao.lotsDisponibles(
          produit.id,
          aLaDate: quand,
        );
        final disponible = lotsDispo.fold<int>(
          0,
          (s, l) => s + l.quantiteRestanteUnites,
        );
        if (disponible < unites) {
          throw StockInsuffisantException(
            produitId: produit.id,
            designation: produit.designation,
            demandeUnites: unites,
            disponibleUnites: disponible,
          );
        }

        // FEFO : on vide d'abord les lots qui expirent le plus tôt.
        var reste = unites;
        var totalAttribue = 0;
        for (final lot in lotsDispo) {
          if (reste == 0) break;
          final pris = min(reste, lot.quantiteRestanteUnites);
          reste -= pris;
          // Montant réparti au prorata ; le dernier lot prend l'arrondi.
          final part = reste == 0
              ? totalLigne - totalAttribue
              : totalLigne * pris ~/ unites;
          totalAttribue += part;

          await _ajusterLot(lot.id, -pris, motif: 'vente $numero');
          lignesAInserer.add(
            LignesVenteCompanion.insert(
              venteId: venteId,
              produitId: produit.id,
              lotId: lot.id,
              quantiteUnites: pris,
              mode: saisie.mode,
              prixUnitaire: saisie.prixUnitaire,
              totalLigne: part,
              prixAchatUnitaire: lot.prixAchatUnitaire,
            ),
          );
        }
      }

      final vente = await into(ventes).insertReturning(
        VentesCompanion.insert(
          id: Value(venteId),
          numero: numero,
          date: Value(quand),
          utilisateurId: Value(vendeurId),
          clientId: Value(clientId),
          total: total,
          devise: devise,
          tauxDuJour: tauxDuJour,
          modePaiement: modePaiement,
          referencePaiement: Value(referencePaiement),
          nomPatient: Value(nomPatient),
          nomPrescripteur: Value(nomPrescripteur),
        ),
      );
      await batch((b) => b.insertAll(lignesVente, lignesAInserer));

      if (modePaiement == ModePaiement.credit) {
        await into(dettes).insert(
          DettesCompanion.insert(
            clientId: clientId!,
            venteId: Value(venteId),
            montant: total,
            devise: devise,
          ),
        );
      }

      await attachedDatabase.journalAuditDao.enregistrer(
        action: ActionsAudit.creation,
        nomTable: 'ventes',
        enregistrementId: venteId,
        utilisateurId: vendeurId,
        nouvelleValeur: jsonEncode({
          'numero': vente.numero,
          'total': total,
          'devise': devise.code,
          'mode_paiement': modePaiement.code,
          'nom_patient': ?nomPatient,
          'nom_prescripteur': ?nomPrescripteur,
        }),
      );
      return vente;
    });
  }

  /// Annule une vente : les quantités retournent dans leurs lots d'origine
  /// et la dette éventuelle est annulée. [motif] obligatoire, conservé sur
  /// la vente et dans le journal d'audit. (Qui peut annuler : voir
  /// `CaisseService.annuler`.)
  Future<void> annulerVente(
    String venteId, {
    required String motif,
    String? utilisateurId,
  }) {
    if (motif.trim().isEmpty) {
      throw ArgumentError('Le motif d\'annulation est obligatoire.');
    }
    return transaction(() async {
      final vente = await (select(
        ventes,
      )..where((v) => v.id.equals(venteId))).getSingle();
      if (vente.statut == StatutVente.annulee) return;

      final lignes = await lignesDeVente(venteId);
      for (final l in lignes) {
        // Lot retiré (rappel, contrefaçon) : les unités rendues ne
        // redeviennent PAS vendables.
        final lot = await attachedDatabase.lotsDao.parId(l.lotId);
        if (lot?.retireLe != null) continue;
        await _ajusterLot(
          l.lotId,
          l.quantiteUnites,
          motif: 'annulation ${vente.numero}',
        );
      }
      await attachedDatabase.modifier(
        ventes,
        venteId,
        VentesCompanion(
          statut: const Value(StatutVente.annulee),
          motifAnnulation: Value(motif.trim()),
        ),
      );
      final dettesLiees = await (select(
        dettes,
      )..where((d) => d.venteId.equals(venteId))).get();
      for (final d in dettesLiees) {
        await attachedDatabase.modifier(
          dettes,
          d.id,
          const DettesCompanion(statut: Value(StatutDette.annulee)),
        );
      }
      await attachedDatabase.journalAuditDao.enregistrer(
        action: ActionsAudit.annulation,
        nomTable: 'ventes',
        enregistrementId: venteId,
        utilisateurId: utilisateurId,
        ancienneValeur: jsonEncode({
          'numero': vente.numero,
          'statut': vente.statut.code,
        }),
        nouvelleValeur: jsonEncode({
          'numero': vente.numero,
          'statut': StatutVente.annulee.code,
          'motif': motif.trim(),
        }),
      );
    });
  }

  Future<Vente?> parId(String id) =>
      (select(ventes)..where((v) => v.id.equals(id))).getSingleOrNull();

  /// Ventes du jour [jour] (toutes, y compris annulées), plus récentes
  /// d'abord.
  Future<List<Vente>> ventesDuJour(DateTime jour) =>
      (select(ventes)
            ..where(
              (v) =>
                  v.deleted.equals(false) &
                  v.date.isBiggerOrEqualValue(debutDuJour(jour)) &
                  v.date.isSmallerThanValue(debutDuJourSuivant(jour)),
            )
            ..orderBy([(v) => OrderingTerm.desc(v.date)]))
          .get();

  /// Ventes ENREGISTRÉES dans le mois (annulées comprises) : c'est ce
  /// nombre qui compte pour le quota de la version gratuite (annuler une
  /// vente ne rend pas de « crédit » de ventes).
  Future<int> nombreVentesEnregistreesDuMois({DateTime? mois}) async {
    final m = mois ?? DateTime.now();
    final compte = ventes.id.count();
    final requete = selectOnly(ventes)
      ..addColumns([compte])
      ..where(
        ventes.deleted.equals(false) &
            ventes.date.isBiggerOrEqualValue(debutDuMois(m)) &
            ventes.date.isSmallerThanValue(debutDuMoisSuivant(m)),
      );
    return (await requete.getSingle()).read(compte) ?? 0;
  }

  Future<List<LigneVente>> lignesDeVente(String venteId) => (select(
    lignesVente,
  )..where((l) => l.venteId.equals(venteId) & l.deleted.equals(false))).get();

  /// Nombre de ventes validées du mois de [mois] (quota version gratuite).
  Future<int> nombreVentesDuMois({DateTime? mois}) async {
    final m = mois ?? DateTime.now();
    final compte = ventes.id.count();
    final requete = selectOnly(ventes)
      ..addColumns([compte])
      ..where(
        ventes.deleted.equals(false) &
            ventes.statut.equals(StatutVente.validee.code) &
            ventes.date.isBiggerOrEqualValue(debutDuMois(m)) &
            ventes.date.isSmallerThanValue(debutDuMoisSuivant(m)),
      );
    return (await requete.getSingle()).read(compte) ?? 0;
  }

  /// Ajoute [delta] unités (négatif = sortie) au lot, le marque à
  /// synchroniser et trace le mouvement dans le journal d'audit.
  /// La contrainte CHECK empêche tout stock négatif.
  Future<void> _ajusterLot(
    String lotId,
    int delta, {
    required String motif,
  }) async {
    final avant = await (select(
      lots,
    )..where((l) => l.id.equals(lotId))).getSingle();
    await customUpdate(
      'UPDATE lots SET quantite_restante_unites = quantite_restante_unites + ?, '
      'synced = 0, updated_at = ? WHERE id = ?',
      variables: [
        Variable<int>(delta),
        Variable<DateTime>(DateTime.now()),
        Variable<String>(lotId),
      ],
      updates: {lots},
      updateKind: UpdateKind.update,
    );
    await attachedDatabase.journalAuditDao.enregistrer(
      action: ActionsAudit.modificationStock,
      nomTable: 'lots',
      enregistrementId: lotId,
      ancienneValeur: jsonEncode({
        'produit_id': avant.produitId,
        'quantite_restante_unites': avant.quantiteRestanteUnites,
      }),
      nouvelleValeur: jsonEncode({
        'produit_id': avant.produitId,
        'quantite_restante_unites': avant.quantiteRestanteUnites + delta,
        'motif': motif,
      }),
    );
  }

  /// Numéro lisible : V20261204-K7Q2-0001 (date, code de l'appareil,
  /// séquence du jour sur CET appareil) : unique même si plusieurs
  /// appareils vendent hors ligne.
  Future<String> _prochainNumero(DateTime d) async {
    String deux(int n) => n.toString().padLeft(2, '0');
    final code = await attachedDatabase.codeAppareil();
    final prefixe = 'V${d.year}${deux(d.month)}${deux(d.day)}-$code-';
    final compte = ventes.id.count();
    final requete = selectOnly(ventes)
      ..addColumns([compte])
      ..where(ventes.numero.like('$prefixe%'));
    final n = (await requete.getSingle()).read(compte) ?? 0;
    return '$prefixe${(n + 1).toString().padLeft(4, '0')}';
  }
}
