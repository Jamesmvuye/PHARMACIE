import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/exceptions.dart';
import 'package:pharmagest/features/products/domain/conditionnement.dart';
import 'package:pharmagest/features/products/presentation/libelles_produits.dart';
import 'package:pharmagest/features/sales/data/caisse_service.dart';
import 'package:pharmagest/features/sales/domain/recu.dart';
import 'package:pharmagest/features/sales/domain/ticket_cloture.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

extension LibellesVentes on AppLocalizations {
  String modePaiement(ModePaiement m) => switch (m) {
    ModePaiement.especes => paiementEspeces,
    ModePaiement.mpesa => paiementMpesa,
    ModePaiement.orangeMoney => paiementOrangeMoney,
    ModePaiement.airtelMoney => paiementAirtelMoney,
    ModePaiement.credit => paiementCredit,
  };

  /// Unité courte pour le reçu : « bte », « plq », ou le nom de l'unité
  /// accordé à [quantite] (« 3 comprimés »).
  String uniteRecu(UniteVente mode, Produit p, int quantite) => switch (mode) {
    UniteVente.boite =>
      p.unitesParBoite > 1 ? recuBoite : pluraliserUnite(p.nomUnite, quantite),
    UniteVente.plaquette => recuPlaquette,
    UniteVente.detail => pluraliserUnite(p.nomUnite, quantite),
  };

  /// « Boîte », « Plaquette », « Détail (comprimé) »
  String modeCaisse(UniteVente mode, Produit p) => switch (mode) {
    UniteVente.boite => uniteBoite,
    UniteVente.plaquette => unitePlaquette,
    UniteVente.detail => caisseDetail(p.nomUnite),
  };

  LibellesRecu get libellesRecu => LibellesRecu(
    vente: recuVente,
    date: recuDate,
    vendeur: recuVendeur,
    client: recuClient,
    total: recuTotal,
    soit: recuSoit,
    taux: recuTaux,
    paiement: recuPaiement,
    reference: recuReference,
    patient: recuPatient,
    prescripteur: recuPrescripteur,
    annulee: recuAnnulee,
    merci: recuMerci,
  );

  LibellesCloture get libellesCloture => LibellesCloture(
    titre: clotureTicketTitre,
    date: recuDate,
    caissier: clotureCaissier,
    periode: clotureTicketPeriode,
    ventes: clotureVentes,
    especes: clotureTicketEspeces,
    ventesEspeces: clotureVentesEspeces,
    remboursements: clotureRemboursements,
    attendu: clotureAttendu,
    compte: clotureTicketCompte,
    ecart: clotureEcart,
    horsCaisse: clotureHorsCaisse,
    credit: paiementCredit,
    modePaiement: modePaiement,
    commentaire: clotureCommentaire,
    signature: clotureSignature,
  );

  String motifCaisse(VenteRefuseeException e) => switch (e.motif) {
    MotifCaisse.panierVide => caissePanierVide,
    MotifCaisse.quantiteInvalide => caisseErreurQuantite(e.designation ?? ''),
    MotifCaisse.prixManquant => caisseErreurPrixManquant(e.designation ?? ''),
    MotifCaisse.prixModificationInterdite => caisseErreurPrixInterdit(
      e.designation ?? '',
    ),
    MotifCaisse.clientObligatoire => caisseErreurClient,
    MotifCaisse.referenceObligatoire => caisseErreurReference,
    MotifCaisse.paiementRefuse => caisseErreurPaiement(e.detail ?? ''),
    MotifCaisse.tauxManquant => caisseErreurTaux,
    MotifCaisse.annulationInterdite => annulationInterdite,
    MotifCaisse.motifAnnulationVide => annulationMotifObligatoire,
    MotifCaisse.venteDejaAnnulee => annulationDejaFaite,
  };

  String stockInsuffisant(StockInsuffisantException e, Produit? p) =>
      caisseStockInsuffisant(
        e.designation,
        p == null ? '${e.disponibleUnites}' : quantite(e.disponibleUnites, p),
      );
}
