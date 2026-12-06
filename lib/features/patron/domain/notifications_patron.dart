import 'dart:convert';

import 'package:pharmagest/core/database/app_database.dart';

enum TypeNotification { venteAnnulee, ecartCaisse, modificationPrix }

/// Événement qui mérite l'attention du propriétaire à distance. Construit
/// à partir du journal d'audit reçu du serveur : rien de plus à envoyer.
class NotificationPatron {
  const NotificationPatron({
    required this.type,
    required this.entree,
    this.sujet,
    this.motif,
    this.ecartUsd = 0,
    this.ecartCdf = 0,
  });

  final TypeNotification type;
  final EntreeAudit entree;

  /// Numéro de vente ou désignation du produit.
  final String? sujet;

  /// Motif d'annulation.
  final String? motif;
  final int ecartUsd;
  final int ecartCdf;

  DateTime get date => entree.date;
}

Map<String, Object?> _json(String? s) {
  if (s == null) return const {};
  try {
    final v = jsonDecode(s);
    return v is Map<String, Object?> ? v : const {};
  } on FormatException {
    return const {};
  }
}

/// Null : entrée sans intérêt pour le patron (connexion, création…).
/// Une clôture n'est signalée que si la caisse présente un écart.
NotificationPatron? notificationDepuisAudit(EntreeAudit e) {
  final avant = _json(e.ancienneValeur);
  final apres = _json(e.nouvelleValeur);
  switch (e.action) {
    case ActionsAudit.annulation:
      return NotificationPatron(
        type: TypeNotification.venteAnnulee,
        entree: e,
        sujet: apres['numero'] as String? ?? avant['numero'] as String?,
        motif: apres['motif'] as String?,
      );
    case ActionsAudit.clotureCaisse:
      final usd = apres['ecart_usd'] as int? ?? 0;
      final cdf = apres['ecart_cdf'] as int? ?? 0;
      if (usd == 0 && cdf == 0) return null;
      return NotificationPatron(
        type: TypeNotification.ecartCaisse,
        entree: e,
        ecartUsd: usd,
        ecartCdf: cdf,
      );
    case ActionsAudit.modificationPrix:
      return NotificationPatron(
        type: TypeNotification.modificationPrix,
        entree: e,
        sujet: apres['designation'] as String?,
      );
    case ActionsAudit.prixModifieEnCaisse:
      return NotificationPatron(
        type: TypeNotification.modificationPrix,
        entree: e,
        sujet: apres['numero'] as String?,
      );
  }
  return null;
}

/// Plus récentes d'abord.
List<NotificationPatron> notificationsPatron(Iterable<EntreeAudit> entrees) =>
    [for (final e in entrees) ?notificationDepuisAudit(e)]
      ..sort((a, b) => b.date.compareTo(a.date));
