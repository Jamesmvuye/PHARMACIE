import 'package:pharmagest/core/database/app_database.dart';

/// Modes « Mobile Money » (référence de transaction exigée).
const modesMobileMoney = {
  ModePaiement.mpesa,
  ModePaiement.orangeMoney,
  ModePaiement.airtelMoney,
};

/// Demande de paiement envoyée à un opérateur.
class DemandePaiement {
  const DemandePaiement({
    required this.mode,
    required this.montant,
    required this.devise,
    this.telephoneClient,
    this.referenceSaisie,
  });

  final ModePaiement mode;

  /// En centimes de [devise].
  final int montant;
  final Devise devise;
  final String? telephoneClient;

  /// V1 : référence de transaction tapée par le caissier (lue sur le SMS
  /// de confirmation du client).
  final String? referenceSaisie;
}

sealed class ResultatPaiement {
  const ResultatPaiement();
}

class PaiementConfirme extends ResultatPaiement {
  const PaiementConfirme(this.reference);
  final String reference;
}

class PaiementRefuse extends ResultatPaiement {
  const PaiementRefuse(this.motif);
  final String motif;
}

/// Point de branchement des API M-Pesa / Orange Money / Airtel Money.
/// V1 : [SaisieManuelleReference] (aucun appel réseau). Plus tard : une
/// implémentation par opérateur (requête de paiement, attente de la
/// confirmation, référence renvoyée par l'API), à enregistrer dans
/// [PasserellesPaiement].
abstract interface class PasserellePaiement {
  /// true = l'opérateur confirme lui-même ; false = saisie manuelle.
  bool get automatique;

  Future<ResultatPaiement> payer(DemandePaiement demande);
}

/// V1 : le caissier tape la référence de la transaction ; elle est
/// obligatoire.
class SaisieManuelleReference implements PasserellePaiement {
  const SaisieManuelleReference();

  @override
  bool get automatique => false;

  @override
  Future<ResultatPaiement> payer(DemandePaiement demande) async {
    final ref = demande.referenceSaisie?.trim() ?? '';
    return ref.isEmpty
        ? const PaiementRefuse('référence manquante')
        : PaiementConfirme(ref);
  }
}

/// Passerelle utilisée pour chaque mode Mobile Money.
class PasserellesPaiement {
  const PasserellesPaiement([this._parMode = const {}]);

  final Map<ModePaiement, PasserellePaiement> _parMode;

  PasserellePaiement pour(ModePaiement mode) =>
      _parMode[mode] ?? const SaisieManuelleReference();
}
