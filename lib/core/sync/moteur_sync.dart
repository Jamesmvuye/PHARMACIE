import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/sync/serveur_sync.dart';
import 'package:pharmagest/core/sync/tables_sync.dart';

class ResultatSync {
  const ResultatSync({this.envoyes = 0, this.recus = 0, this.conflits = 0});
  final int envoyes;
  final int recus;

  /// Lignes reçues impossibles à appliquer localement (contrainte
  /// d'unicité : même code-barres créé sur deux appareils…). Ignorées.
  final int conflits;

  ResultatSync operator +(ResultatSync o) => ResultatSync(
    envoyes: envoyes + o.envoyes,
    recus: recus + o.recus,
    conflits: conflits + o.conflits,
  );
}

String _cleCurseur(String table) => 'sync.curseur.$table';

/// Moteur de synchronisation OFFLINE-FIRST.
///
/// - **Envoi** : chaque écriture locale met `synced = false` (DAO,
///   `db.modifier`, `supprimerLogiquement`, valeurs par défaut). Les lignes
///   non synchronisées partent par paquets de [taillePaquet], table par
///   table dans l'ordre des dépendances. Une ligne n'est marquée
///   `synced = true` qu'APRÈS l'accusé du serveur, et seulement si elle n'a
///   pas changé entre-temps (`updated_at` identique). Une coupure au milieu
///   ⇒ le paquet est renvoyé au prochain essai ; le serveur l'accepte sans
///   doublon (même `id` ⇒ mise à jour ; mouvements de lots ⇒ ignorés).
/// - **Réception** : lignes reçues par le serveur depuis le dernier curseur
///   (par table). Chaque page est appliquée et le curseur avancé dans la
///   MÊME transaction ⇒ reprise exacte après coupure.
/// - **Conflits** : la version la plus récente (`updated_at`) gagne, ici
///   comme sur le serveur. Exception : le STOCK. Le reste d'un lot n'est
///   jamais écrasé : le serveur le recalcule en additionnant les
///   mouvements de tous les appareils, et l'appareil y ajoute ses propres
///   mouvements pas encore envoyés.
class MoteurSync {
  MoteurSync(
    this._db,
    this._serveur, {
    required this.pharmacieId,
    required this.appareilId,
    this.lectureSeule = false,
    this.taillePaquet = 100,
    this.margeLecture = const Duration(seconds: 10),
  });

  final AppDatabase _db;
  final ServeurSync _serveur;
  final String pharmacieId;
  final String appareilId;

  /// Mode « Patron à distance » : réception uniquement.
  final bool lectureSeule;
  final int taillePaquet;

  /// Relecture au début de chaque réception (voir [Curseur.reculer]).
  final Duration margeLecture;

  /// Nombre de lignes locales en attente d'envoi.
  Future<int> enAttente() async {
    var n = 0;
    for (final t in tablesSynchronisees(_db)) {
      final r = await _db
          .customSelect(
            'SELECT COUNT(*) AS n FROM ${t.actualTableName} WHERE synced = 0',
          )
          .getSingle();
      n += r.read<int>('n');
    }
    return n;
  }

  /// Réception puis envoi. Lève [ServeurInjoignable] / [ServeurRefus] :
  /// tout ce qui a été appliqué ou accusé avant l'erreur reste acquis.
  Future<ResultatSync> synchroniser() async {
    final recu = await recevoir();
    if (lectureSeule) return recu;
    return recu + await envoyer();
  }

  // ─────────────────────────────── Envoi ───────────────────────────────

  Future<ResultatSync> envoyer() async {
    var total = 0;
    for (final table in tablesSynchronisees(_db)) {
      final nom = table.actualTableName;
      while (true) {
        final lignes = await _db
            .customSelect(
              'SELECT * FROM $nom WHERE synced = 0 '
              'ORDER BY updated_at, id LIMIT ?',
              variables: [Variable<int>(taillePaquet)],
            )
            .get();
        if (lignes.isEmpty) break;
        await _serveur.envoyer(nom, [
          for (final l in lignes)
            {
              ...versServeur(table, l.data),
              'pharmacie_id': pharmacieId,
              'appareil_id': appareilId,
            },
        ], insertionSeule: tablesInsertionSeule.contains(nom));
        await _db.transaction(() async {
          for (final l in lignes) {
            await _db.customStatement(
              'UPDATE $nom SET synced = 1 WHERE id = ? AND updated_at = ?',
              [l.data['id'], l.data['updated_at']],
            );
          }
        });
        total += lignes.length;
        if (lignes.length < taillePaquet) break;
      }
    }
    return ResultatSync(envoyes: total);
  }

  // ───────────────────────────── Réception ─────────────────────────────

  Future<ResultatSync> recevoir() async {
    final modifiees = <TableInfo<Table, dynamic>>{};
    try {
      return await _recevoir(modifiees);
    } finally {
      // Écritures SQL brutes : prévenir les écrans ouverts (flux Drift).
      if (modifiees.isNotEmpty) {
        _db.notifyUpdates({for (final t in modifiees) TableUpdate.onTable(t)});
      }
    }
  }

  Future<ResultatSync> _recevoir(
    Set<TableInfo<Table, dynamic>> modifiees,
  ) async {
    var recus = 0;
    var conflits = 0;
    for (final table in tablesSynchronisees(_db)) {
      final nom = table.actualTableName;
      var curseur = Curseur.depuisJson(switch (await _db.lireReglage(
        _cleCurseur(nom),
      )) {
        null => null,
        final s => jsonDecode(s) as Map<String, Object?>,
      })?.reculer(margeLecture);
      while (true) {
        final page = await _serveur.recevoir(
          nom,
          pharmacieId: pharmacieId,
          apres: curseur,
          limite: taillePaquet,
          // Le reste d'un lot peut avoir changé à cause d'un autre appareil
          // même si j'ai été le dernier à modifier la ligne.
          exclureAppareil: nom == 'lots' ? null : appareilId,
        );
        if (page.isEmpty) break;
        final dernier = page.last;
        final suivant = Curseur(
          dernier['recu_le']! as String,
          dernier['id']! as String,
        );
        await _db.transaction(() async {
          await _db.ecrireReglage(cleApplicationSync, '1');
          for (final json in page) {
            try {
              await _appliquer(table, json);
              recus++;
            } on Exception catch (e) {
              // Contrainte locale (unicité…) : on n'arrête pas la
              // synchronisation pour une ligne.
              conflits++;
              debugPrint('Sync : ligne $nom ${json['id']} ignorée : $e');
            }
          }
          await _db.ecrireReglage(
            _cleCurseur(nom),
            jsonEncode(suivant.versJson()),
          );
          await _db.ecrireReglage(cleApplicationSync, null);
        });
        modifiees.add(table);
        curseur = suivant;
        if (page.length < taillePaquet) break;
      }
    }
    return ResultatSync(recus: recus, conflits: conflits);
  }

  Future<void> _appliquer(
    TableInfo<Table, dynamic> table,
    Map<String, Object?> json,
  ) async {
    final nom = table.actualTableName;
    final ligne = versLocal(table, json);
    final id = ligne['id']! as String;

    if (nom == 'mouvements_lots') {
      // Historique : n'agit pas sur le reste du lot (déjà inclus dans le
      // reste calculé par le serveur).
      await _inserer(nom, ligne, ignorer: true);
      return;
    }

    final existant = await _db
        .customSelect(
          'SELECT updated_at, synced FROM $nom WHERE id = ?',
          variables: [Variable<String>(id)],
        )
        .getSingleOrNull();

    if (nom == 'lots') {
      // Reste = somme des mouvements connus du serveur + mes mouvements pas
      // encore envoyés. Jamais négatif localement (le serveur garde la
      // vraie somme, un négatif y signale des ventes concurrentes).
      final enAttente = await _db
          .customSelect(
            'SELECT COALESCE(SUM(delta), 0) AS s FROM mouvements_lots '
            'WHERE lot_id = ? AND synced = 0',
            variables: [Variable<String>(id)],
          )
          .getSingle();
      final reste =
          (ligne['quantite_restante_unites'] as int? ?? 0) +
          enAttente.read<int>('s');
      ligne['quantite_restante_unites'] = reste < 0 ? 0 : reste;
    }

    if (existant == null) {
      await _inserer(nom, ligne);
      return;
    }
    if (nom == 'clotures_caisse') return; // figée : jamais réécrite

    final localPlusRecent =
        !existant.read<bool>('synced') &&
        existant.read<int>('updated_at') > (ligne['updated_at']! as int);
    if (localPlusRecent) {
      // Ma version gagne (elle partira au prochain envoi)… mais le reste
      // d'un lot suit toujours les mouvements.
      if (nom == 'lots') {
        await _db.customStatement(
          'UPDATE lots SET quantite_restante_unites = ? WHERE id = ?',
          [ligne['quantite_restante_unites'], id],
        );
      }
      return;
    }
    final colonnes = ligne.keys.where((c) => c != 'id').toList();
    await _db.customStatement(
      'UPDATE $nom SET ${colonnes.map((c) => '$c = ?').join(', ')}, '
      'synced = 1 WHERE id = ?',
      [for (final c in colonnes) ligne[c], id],
    );
  }

  Future<void> _inserer(
    String nom,
    Map<String, Object?> ligne, {
    bool ignorer = false,
  }) {
    final colonnes = [...ligne.keys, 'synced'];
    return _db.customStatement(
      'INSERT ${ignorer ? 'OR IGNORE ' : ''}INTO $nom '
      '(${colonnes.join(', ')}) '
      'VALUES (${List.filled(colonnes.length, '?').join(', ')})',
      [...ligne.values, 1],
    );
  }
}
