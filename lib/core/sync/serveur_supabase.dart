import 'dart:async';
import 'dart:io';

import 'package:pharmagest/core/sync/serveur_sync.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// [ServeurSync] sur Supabase (PostgREST). Les règles (la version la plus
/// récente gagne, reste des lots = somme des mouvements, insertion seule…)
/// sont appliquées PAR LE SERVEUR, dans les déclencheurs SQL de
/// `supabase/migrations/…_pharmagest_sync.sql` ; la sécurité par la Row
/// Level Security (chaque pharmacie ne voit que ses lignes).
class ServeurSupabase implements ServeurSync {
  ServeurSupabase(this._client, {this.delai = const Duration(seconds: 30)});

  final SupabaseClient _client;
  final Duration delai;

  @override
  Future<void> envoyer(
    String table,
    List<Map<String, Object?>> lignes, {
    required bool insertionSeule,
  }) => _appel(
    () => _client
        .from(table)
        .upsert(lignes, onConflict: 'id', ignoreDuplicates: insertionSeule),
  );

  @override
  Future<List<Map<String, Object?>>> recevoir(
    String table, {
    required String pharmacieId,
    required Curseur? apres,
    required int limite,
    String? exclureAppareil,
  }) => _appel(() async {
    var requete = _client.from(table).select().eq('pharmacie_id', pharmacieId);
    if (apres != null) {
      // Guillemets : l'horodatage contient « . » et « : ».
      final t = '"${apres.recuLe}"';
      requete = requete.or(
        'recu_le.gt.$t,and(recu_le.eq.$t,id.gt."${apres.id}")',
      );
    }
    if (exclureAppareil != null) {
      // Toute ligne du serveur a un auteur (`appareil_id` posé à l'envoi).
      requete = requete.neq('appareil_id', exclureAppareil);
    }
    final lignes = await requete
        .order('recu_le', ascending: true)
        .order('id', ascending: true)
        .limit(limite);
    return [for (final l in lignes) Map<String, Object?>.from(l)];
  });

  Future<T> _appel<T>(Future<T> Function() f) async {
    try {
      return await f().timeout(delai);
    } on SocketException catch (e) {
      throw ServeurInjoignable(e);
    } on TimeoutException catch (e) {
      throw ServeurInjoignable(e);
    } on HttpException catch (e) {
      throw ServeurInjoignable(e);
    } on AuthException catch (e) {
      throw ServeurRefus(e.message);
    } on PostgrestException catch (e) {
      throw ServeurRefus('${e.code ?? ''} ${e.message}'.trim());
    } on ServeurInjoignable {
      rethrow;
    } on ServeurRefus {
      rethrow;
    } on Exception catch (e) {
      // `ClientException` du package http (connexion coupée en cours de
      // route) et autres erreurs de transport : on réessaiera.
      throw ServeurInjoignable(e);
    }
  }
}
