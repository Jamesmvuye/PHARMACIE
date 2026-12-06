import 'package:pharmagest/core/sync/serveur_sync.dart';

/// Serveur en mémoire qui applique les MÊMES règles que les déclencheurs
/// Supabase (`supabase/migrations/…_pharmagest_sync.sql`) :
/// - `recu_le` = heure de réception (horloge croissante) ;
/// - la version la plus récente (`updated_at`) gagne ;
/// - `lots.quantite_restante_unites` n'est jamais écrit par un appareil :
///   il vaut la somme des `mouvements_lots` reçus ;
/// - insertion seule (mouvements, clôtures) : un renvoi est ignoré.
class ServeurMemoire implements ServeurSync {
  final Map<String, Map<String, Map<String, Object?>>> tables = {};

  /// Simule l'absence d'internet.
  bool horsLigne = false;

  /// Simule une coupure : après ce nombre de lignes acceptées, la requête
  /// échoue (les lignes déjà acceptées restent enregistrées).
  int? couperApres;

  /// Simule une coupure pendant une réception : après ce nombre de
  /// requêtes de lecture réussies, la suivante échoue.
  int? couperReceptionApres;

  /// Lignes reçues (renvois compris) : mesure du volume envoyé.
  int lignesRecues = 0;
  int requetes = 0;

  int _horloge = 0;
  String _maintenant() =>
      DateTime.utc(2030)
          .add(Duration(milliseconds: ++_horloge))
          .toIso8601String();

  Map<String, Map<String, Object?>> table(String nom) => tables[nom] ??= {};

  int nombre(String nom) => table(nom).length;

  void _verifierReseau() {
    requetes++;
    if (horsLigne) throw const ServeurInjoignable('hors ligne');
  }

  @override
  Future<void> envoyer(
    String nomTable,
    List<Map<String, Object?>> lignes, {
    required bool insertionSeule,
  }) async {
    _verifierReseau();
    final t = table(nomTable);
    for (final l in lignes) {
      if (couperApres != null) {
        if (couperApres == 0) {
          couperApres = null;
          throw const ServeurInjoignable('coupure');
        }
        couperApres = couperApres! - 1;
      }
      lignesRecues++;
      final id = l['id']! as String;
      final existant = t[id];
      if (existant == null) {
        final ligne = {...l, 'recu_le': _maintenant()};
        if (nomTable == 'lots') ligne['quantite_restante_unites'] = 0;
        t[id] = ligne;
        if (nomTable == 'mouvements_lots') {
          final lot = table('lots')[l['lot_id']]!;
          lot['quantite_restante_unites'] =
              (lot['quantite_restante_unites']! as int) + (l['delta']! as int);
          lot['recu_le'] = _maintenant();
          lot['appareil_id'] = l['appareil_id'];
        }
        continue;
      }
      if (insertionSeule) continue;
      final plusAncien = DateTime.parse(l['updated_at']! as String)
          .isBefore(DateTime.parse(existant['updated_at']! as String));
      if (plusAncien) continue; // la version la plus récente gagne
      final ligne = {
        ...l,
        'recu_le': _maintenant(),
        'pharmacie_id': existant['pharmacie_id'],
      };
      if (nomTable == 'lots') {
        ligne['quantite_restante_unites'] =
            existant['quantite_restante_unites'];
      }
      t[id] = ligne;
    }
  }

  @override
  Future<List<Map<String, Object?>>> recevoir(
    String nomTable, {
    required String pharmacieId,
    required Curseur? apres,
    required int limite,
    String? exclureAppareil,
  }) async {
    _verifierReseau();
    if (couperReceptionApres != null) {
      if (couperReceptionApres == 0) {
        couperReceptionApres = null;
        throw const ServeurInjoignable('coupure');
      }
      couperReceptionApres = couperReceptionApres! - 1;
    }
    int comparer(Map<String, Object?> a, Map<String, Object?> b) {
      final r = (a['recu_le']! as String).compareTo(b['recu_le']! as String);
      return r != 0 ? r : (a['id']! as String).compareTo(b['id']! as String);
    }

    final lignes =
        table(nomTable).values
            .where(
              (l) =>
                  l['pharmacie_id'] == pharmacieId &&
                  (exclureAppareil == null ||
                      l['appareil_id'] != exclureAppareil) &&
                  (apres == null ||
                      comparer(l, {'recu_le': apres.recuLe, 'id': apres.id}) >
                          0),
            )
            .toList()
          ..sort(comparer);
    return [for (final l in lignes.take(limite)) Map.of(l)];
  }
}
