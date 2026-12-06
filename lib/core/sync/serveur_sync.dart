/// Position de lecture dans une table du serveur : les lignes sont lues dans
/// l'ordre (recu_le, id), où `recu_le` est l'heure de RÉCEPTION par le
/// serveur (et non l'heure de l'appareil) : une ligne envoyée tard par un
/// appareil resté hors ligne n'est jamais « derrière » le curseur.
class Curseur {
  const Curseur(this.recuLe, this.id);
  final String recuLe;
  final String id;

  Map<String, String> versJson() => {'recu_le': recuLe, 'id': id};

  /// Curseur reculé de [marge] : relit les dernières lignes reçues. Une
  /// transaction lente du serveur peut valider une ligne horodatée AVANT
  /// la dernière ligne déjà lue ; la relecture la rattrape (appliquer deux
  /// fois la même ligne ne change rien).
  Curseur reculer(Duration marge) => Curseur(
    DateTime.parse(recuLe).toUtc().subtract(marge).toIso8601String(),
    '',
  );
  static Curseur? depuisJson(Map<String, Object?>? j) =>
      j == null ? null : Curseur(j['recu_le']! as String, j['id']! as String);
}

/// Le serveur ne répond pas (pas d'internet, coupure, délai dépassé) :
/// rien n'est perdu, on réessaiera.
class ServeurInjoignable implements Exception {
  const ServeurInjoignable([this.cause]);
  final Object? cause;
  @override
  String toString() => 'ServeurInjoignable($cause)';
}

/// Le serveur refuse (session expirée, droits insuffisants…).
class ServeurRefus implements Exception {
  const ServeurRefus(this.message);
  final String message;
  @override
  String toString() => 'ServeurRefus($message)';
}

/// Ce dont le moteur de synchronisation a besoin côté serveur. Implémenté
/// par Supabase (`ServeurSupabase`) et, dans les tests, par un serveur en
/// mémoire qui reproduit les mêmes règles.
abstract interface class ServeurSync {
  /// Envoie des lignes de [table] (déjà au format serveur, avec
  /// `pharmacie_id` et `appareil_id`). Idempotent : renvoyer une ligne déjà
  /// reçue ne crée jamais de doublon. [insertionSeule] : une ligne déjà
  /// présente est ignorée (mouvements de lots, clôtures).
  Future<void> envoyer(
    String table,
    List<Map<String, Object?>> lignes, {
    required bool insertionSeule,
  });

  /// Lignes de [table] reçues par le serveur après [apres] (null = depuis
  /// le début), dans l'ordre (recu_le, id), au plus [limite]. Les lignes
  /// dont le dernier auteur est [exclureAppareil] sont omises (inutile de
  /// retélécharger ce qu'on a soi-même envoyé).
  Future<List<Map<String, Object?>>> recevoir(
    String table, {
    required String pharmacieId,
    required Curseur? apres,
    required int limite,
    String? exclureAppareil,
  });
}
