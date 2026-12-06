import 'dart:convert';

import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/daos/ventes_dao.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';
import 'package:pharmagest/features/sales/domain/paiement_mobile.dart';
import 'package:pharmagest/features/sales/domain/panier.dart';

enum MotifCaisse {
  panierVide,
  quantiteInvalide,
  prixManquant,
  prixModificationInterdite,
  clientObligatoire,
  referenceObligatoire,
  paiementRefuse,
  tauxManquant,
  annulationInterdite,
  motifAnnulationVide,
  venteDejaAnnulee,
}

/// Vente ou annulation refusée AVANT toute écriture.
class VenteRefuseeException implements Exception {
  const VenteRefuseeException(this.motif, {this.designation, this.detail});
  final MotifCaisse motif;

  /// Produit concerné, le cas échéant.
  final String? designation;
  final String? detail;

  @override
  String toString() => 'VenteRefuseeException($motif, $designation, $detail)';
}

/// Client d'une vente à crédit : existant ou à créer.
sealed class ClientCredit {
  const ClientCredit();
}

class ClientExistant extends ClientCredit {
  const ClientExistant(this.client);
  final Client client;
}

class NouveauClient extends ClientCredit {
  const NouveauClient({required this.nom, this.telephone});
  final String nom;
  final String? telephone;
}

/// Ce que le caissier choisit à l'encaissement.
class Encaissement {
  const Encaissement({
    required this.mode,
    required this.devise,
    this.reference,
    this.client,
    this.nomPatient,
    this.nomPrescripteur,
  });

  final ModePaiement mode;

  /// Devise dans laquelle le client paie (la vente est enregistrée dans
  /// cette devise, au taux du jour).
  final Devise devise;

  /// Référence de transaction Mobile Money (V1 : saisie manuelle).
  final String? reference;

  /// Obligatoire pour une vente à crédit (une dette est créée).
  final ClientCredit? client;
  final String? nomPatient;
  final String? nomPrescripteur;
}

String? _texte(String? s) => s == null || s.trim().isEmpty ? null : s.trim();

/// Logique de la caisse, sans interface.
class CaisseService {
  CaisseService(this._db, {this.passerelles = const PasserellesPaiement()});

  final AppDatabase _db;
  final PasserellesPaiement passerelles;

  /// Taux saisi aujourd'hui (null : à demander avant la première vente).
  Future<double?> tauxDuJour({DateTime? maintenant}) async =>
      (await _db.tauxChangeDao.tauxSaisiLe(maintenant ?? DateTime.now()))
          ?.usdVersCdf;

  /// Dernier taux connu (pour préremplir la saisie du jour).
  Future<double?> dernierTaux() async =>
      (await _db.tauxChangeDao.tauxDuJour())?.usdVersCdf;

  Future<void> definirTauxDuJour(double taux) =>
      _db.tauxChangeDao.definirTaux(taux);

  /// Contrôles faits AVANT d'écrire.
  static void verifier(
    List<LignePanier> lignes,
    Encaissement e, {
    required RoleUtilisateur role,
  }) {
    if (lignes.isEmpty) {
      throw const VenteRefuseeException(MotifCaisse.panierVide);
    }
    for (final l in lignes) {
      final nom = l.produit.designation;
      if (l.quantite <= 0) {
        throw VenteRefuseeException(
          MotifCaisse.quantiteInvalide,
          designation: nom,
        );
      }
      if (l.sansPrix) {
        throw VenteRefuseeException(MotifCaisse.prixManquant, designation: nom);
      }
      if (l.prixModifie && !aLaPermission(role, Permission.modifierPrixVente)) {
        throw VenteRefuseeException(
          MotifCaisse.prixModificationInterdite,
          designation: nom,
        );
      }
    }
    if (e.mode == ModePaiement.credit) {
      final ok = switch (e.client) {
        null => false,
        ClientExistant() => true,
        NouveauClient(:final nom) => nom.trim().isNotEmpty,
      };
      if (!ok) throw const VenteRefuseeException(MotifCaisse.clientObligatoire);
    }
    if (modesMobileMoney.contains(e.mode) && _texte(e.reference) == null) {
      throw const VenteRefuseeException(MotifCaisse.referenceObligatoire);
    }
  }

  /// Enregistre la vente : le stock DIMINUE (FEFO), le prix d'achat de
  /// chaque lot est copié sur les lignes, une dette est créée si crédit.
  /// Tout ou rien. Lève [VenteRefuseeException], `StockInsuffisantException`
  /// ou `LicenceRequiseException`.
  Future<Vente> valider({
    required List<LignePanier> lignes,
    required Encaissement encaissement,
    required double taux,
    required Utilisateur vendeur,
  }) async {
    if (taux <= 0) throw const VenteRefuseeException(MotifCaisse.tauxManquant);
    verifier(lignes, encaissement, role: vendeur.role);
    final e = encaissement;

    // Mobile Money : V1 = référence saisie ; plus tard, appel de l'API.
    String? reference = _texte(e.reference);
    if (modesMobileMoney.contains(e.mode)) {
      final total = lignes.fold(0, (s, l) => s + l.totalDans(e.devise, taux));
      final r = await passerelles
          .pour(e.mode)
          .payer(
            DemandePaiement(
              mode: e.mode,
              montant: total,
              devise: e.devise,
              referenceSaisie: reference,
            ),
          );
      switch (r) {
        case PaiementConfirme(reference: final ref):
          reference = ref;
        case PaiementRefuse(:final motif):
          throw VenteRefuseeException(
            MotifCaisse.paiementRefuse,
            detail: motif,
          );
      }
    }

    return _db.transaction(() async {
      String? clientId;
      if (e.mode == ModePaiement.credit) {
        clientId = switch (e.client!) {
          ClientExistant(:final client) => client.id,
          NouveauClient(:final nom, :final telephone) =>
            (await _db.clientsDao.ajouter(
              nom: nom.trim(),
              telephone: _texte(telephone),
            )).id,
        };
      }
      final vente = await _db.ventesDao.enregistrerVente(
        lignes: [
          for (final l in lignes)
            LigneVenteSaisie(
              produitId: l.produit.id,
              quantite: l.quantite,
              mode: l.mode,
              prixUnitaire: l.prixDans(e.devise, taux),
            ),
        ],
        devise: e.devise,
        tauxDuJour: taux,
        modePaiement: e.mode,
        clientId: clientId,
        utilisateurId: vendeur.id,
        referencePaiement: reference,
        nomPatient: _texte(e.nomPatient),
        nomPrescripteur: _texte(e.nomPrescripteur),
      );
      // Prix changé au comptoir : tracé (prix catalogue → prix appliqué).
      for (final l in lignes.where((l) => l.prixModifie)) {
        await _db.journalAuditDao.enregistrer(
          action: ActionsAudit.prixModifieEnCaisse,
          nomTable: 'ventes',
          enregistrementId: vente.id,
          utilisateurId: vendeur.id,
          ancienneValeur: jsonEncode({
            'produit_id': l.produit.id,
            'mode': l.mode.code,
            'prix': prixCatalogue(l.produit, l.mode) ?? 0,
            'devise': l.produit.devise.code,
          }),
          nouvelleValeur: jsonEncode({
            'numero': vente.numero,
            'produit_id': l.produit.id,
            'mode': l.mode.code,
            'prix': l.prixUnitaire,
            'devise': l.devisePrix.code,
          }),
        );
      }
      return vente;
    });
  }

  /// Annulation : PROPRIÉTAIRE ou GÉRANT uniquement, motif obligatoire.
  /// Le stock retourne dans les lots d'origine ; journal d'audit.
  Future<void> annuler({
    required String venteId,
    required String motif,
    required Utilisateur acteur,
  }) async {
    if (!aLaPermission(acteur.role, Permission.annulerVente)) {
      throw const VenteRefuseeException(MotifCaisse.annulationInterdite);
    }
    if (motif.trim().isEmpty) {
      throw const VenteRefuseeException(MotifCaisse.motifAnnulationVide);
    }
    final vente = await _db.ventesDao.parId(venteId);
    if (vente == null || vente.statut == StatutVente.annulee) {
      throw const VenteRefuseeException(MotifCaisse.venteDejaAnnulee);
    }
    await _db.ventesDao.annulerVente(
      venteId,
      motif: motif,
      utilisateurId: acteur.id,
    );
  }
}
