import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';

/// Un client qui doit de l'argent (une ligne par client).
class ClientDebiteur {
  const ClientDebiteur({
    required this.client,
    required this.resteParDevise,
    required this.nombreDettes,
    required this.plusAncienne,
  });

  final Client client;

  /// Reste à payer, en centimes, par devise (devises à 0 absentes).
  final Map<Devise, int> resteParDevise;
  final int nombreDettes;
  final DateTime plusAncienne;
}

/// Une dette avec sa vente d'origine.
class DetteDetaillee {
  const DetteDetaillee({required this.dette, this.vente});
  final Dette dette;
  final Vente? vente;

  int get reste => dette.montant - dette.montantPaye;
}

/// Un remboursement avec le nom de qui l'a encaissé.
class PaiementDetaille {
  const PaiementDetaille({
    required this.paiement,
    required this.devise,
    this.numeroVente,
    this.encaissePar,
  });
  final PaiementDette paiement;
  final Devise devise;
  final String? numeroVente;
  final String? encaissePar;
}

class HistoriqueClient {
  const HistoriqueClient({
    required this.client,
    required this.dettes,
    required this.paiements,
  });
  final Client client;

  /// Plus récentes d'abord.
  final List<DetteDetaillee> dettes;
  final List<PaiementDetaille> paiements;

  Map<Devise, int> get resteParDevise => {
    for (final d in Devise.values)
      d: dettes
          .where(
            (x) => x.dette.devise == d && x.dette.statut == StatutDette.enCours,
          )
          .fold(0, (s, x) => s + x.reste),
  };
}

class RemboursementInvalideException implements Exception {
  const RemboursementInvalideException({required this.resteDu});

  /// Total encore dû dans la devise choisie (0 = rien à rembourser).
  final int resteDu;
}

/// Module Dettes : clients débiteurs, remboursements partiels, historique.
class DettesService {
  DettesService(this._db);
  final AppDatabase _db;

  /// Clients ayant au moins une dette en cours, ceux qui doivent depuis le
  /// plus longtemps d'abord.
  Future<List<ClientDebiteur>> clientsDebiteurs() async {
    final lignes = await _db
        .customSelect(
          '''
SELECT d.client_id, d.devise,
       SUM(d.montant - d.montant_paye) AS reste,
       COUNT(*) AS n, MIN(d.created_at) AS premiere
  FROM dettes d
 WHERE d.deleted = 0 AND d.statut = 'en_cours'
 GROUP BY d.client_id, d.devise''',
          readsFrom: {_db.dettes},
        )
        .get();
    final parClient = <String, List<QueryRow>>{};
    for (final l in lignes) {
      parClient.putIfAbsent(l.read<String>('client_id'), () => []).add(l);
    }
    final clients = {
      for (final c in await (_db.select(
        _db.clients,
      )..where((c) => c.id.isIn(parClient.keys))).get())
        c.id: c,
    };
    final resultat = [
      for (final e in parClient.entries)
        if (clients[e.key] case final client?)
          ClientDebiteur(
            client: client,
            resteParDevise: {
              for (final l in e.value)
                if (l.read<int>('reste') > 0)
                  Devise.values.firstWhere(
                    (d) => d.code == l.read<String>('devise'),
                  ): l.read<int>(
                    'reste',
                  ),
            },
            nombreDettes: e.value.fold(0, (s, l) => s + l.read<int>('n')),
            plusAncienne: e.value
                .map((l) => l.read<DateTime>('premiere'))
                .reduce((a, b) => a.isBefore(b) ? a : b),
          ),
    ]..sort((a, b) => a.plusAncienne.compareTo(b.plusAncienne));
    return resultat;
  }

  /// Toutes les dettes (payées, en cours, annulées) et tous les
  /// remboursements d'un client.
  Future<HistoriqueClient?> historique(String clientId) async {
    final client = await (_db.select(
      _db.clients,
    )..where((c) => c.id.equals(clientId))).getSingleOrNull();
    if (client == null) return null;
    final dettes =
        await (_db.select(_db.dettes)
              ..where(
                (d) => d.clientId.equals(clientId) & d.deleted.equals(false),
              )
              ..orderBy([
                (d) => OrderingTerm.desc(d.createdAt),
                (d) => OrderingTerm.desc(d.id), // UUID v7 : même seconde
              ]))
            .get();
    final ventesIds = dettes.map((d) => d.venteId).whereType<String>();
    final ventes = {
      for (final v in await (_db.select(
        _db.ventes,
      )..where((v) => v.id.isIn(ventesIds))).get())
        v.id: v,
    };
    final detteParId = {for (final d in dettes) d.id: d};
    final paiements =
        await (_db.select(_db.paiementsDette)
              ..where(
                (p) =>
                    p.detteId.isIn(detteParId.keys) & p.deleted.equals(false),
              )
              ..orderBy([
                (p) => OrderingTerm.desc(p.date),
                (p) => OrderingTerm.desc(p.id),
              ]))
            .get();
    final utilisateurs = {
      for (final u in await _db.utilisateursDao.listerTous()) u.id: u.nom,
    };
    return HistoriqueClient(
      client: client,
      dettes: [
        for (final d in dettes)
          DetteDetaillee(dette: d, vente: ventes[d.venteId]),
      ],
      paiements: [
        for (final p in paiements)
          PaiementDetaille(
            paiement: p,
            devise: detteParId[p.detteId]!.devise,
            numeroVente: ventes[detteParId[p.detteId]!.venteId]?.numero,
            encaissePar: utilisateurs[p.utilisateurId],
          ),
      ],
    );
  }

  /// Remboursement (éventuellement PARTIEL) dans [devise] : réparti sur
  /// les dettes en cours du client, la plus ancienne d'abord. Une seule
  /// transaction. Retourne le reste dû dans cette devise après paiement.
  Future<int> rembourser({
    required String clientId,
    required int montant,
    required Devise devise,
    ModePaiement mode = ModePaiement.especes,
    String? reference,
  }) {
    return _db.transaction(() async {
      final dettes =
          (await _db.dettesDao.dettesEnCours(clientId: clientId))
              .where((d) => d.devise == devise)
              .toList()
            // created_at est à la seconde : l'id (UUID v7, chronologique)
            // départage deux dettes de la même seconde.
            ..sort((a, b) {
              final c = a.createdAt.compareTo(b.createdAt);
              return c != 0 ? c : a.id.compareTo(b.id);
            });
      final du = dettes.fold(0, (s, d) => s + d.montant - d.montantPaye);
      if (montant <= 0 || montant > du) {
        throw RemboursementInvalideException(resteDu: du);
      }
      var reste = montant;
      for (final d in dettes) {
        if (reste == 0) break;
        final part = (d.montant - d.montantPaye).clamp(0, reste);
        if (part == 0) continue;
        await _db.dettesDao.enregistrerPaiement(
          detteId: d.id,
          montant: part,
          modePaiement: mode,
          referencePaiement: reference == null || reference.trim().isEmpty
              ? null
              : reference.trim(),
        );
        reste -= part;
      }
      return du - montant;
    });
  }
}
