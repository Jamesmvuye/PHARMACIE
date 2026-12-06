import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as chemin;
import 'package:path_provider/path_provider.dart';
import 'package:pharmagest/core/database/daos/achats_dao.dart';
import 'package:pharmagest/core/database/daos/categories_dao.dart';
import 'package:pharmagest/core/database/daos/charges_dao.dart';
import 'package:pharmagest/core/database/daos/clients_dao.dart';
import 'package:pharmagest/core/database/daos/clotures_caisse_dao.dart';
import 'package:pharmagest/core/database/daos/dettes_dao.dart';
import 'package:pharmagest/core/database/daos/fournisseurs_dao.dart';
import 'package:pharmagest/core/database/daos/journal_audit_dao.dart';
import 'package:pharmagest/core/database/daos/lots_dao.dart';
import 'package:pharmagest/core/database/daos/parametres_dao.dart';
import 'package:pharmagest/core/database/daos/produits_dao.dart';
import 'package:pharmagest/core/database/daos/stock_dao.dart';
import 'package:pharmagest/core/database/daos/taux_change_dao.dart';
import 'package:pharmagest/core/database/daos/utilisateurs_dao.dart';
import 'package:pharmagest/core/database/daos/ventes_dao.dart';
import 'package:pharmagest/core/database/enums.dart';
import 'package:pharmagest/core/database/tables.dart';
import 'package:pharmagest/core/licence/jeton_licence.dart';
import 'package:pharmagest/core/utils/texte.dart';
import 'package:pharmagest/features/settings/data/sauvegarde_service.dart'
    show appliquerRestaurationEnAttente;

export 'package:pharmagest/core/database/daos/journal_audit_dao.dart'
    show ActionsAudit;
export 'package:pharmagest/core/database/enums.dart';
export 'package:pharmagest/core/database/tables.dart' show nouvelId;

part 'app_database.g.dart';

/// Base SQLite locale : source de vérité en mode offline-first.
@DriftDatabase(
  tables: [
    Categories,
    Produits,
    Fournisseurs,
    Clients,
    Lots,
    MouvementsLots,
    Achats,
    LignesAchat,
    Ventes,
    LignesVente,
    Dettes,
    PaiementsDette,
    Charges,
    TauxChange,
    CloturesCaisse,
    Utilisateurs,
    JournalAudit,
    Parametres,
    ReglagesAppareil,
  ],
  daos: [
    CategoriesDao,
    ProduitsDao,
    FournisseursDao,
    ClientsDao,
    LotsDao,
    StockDao,
    AchatsDao,
    VentesDao,
    DettesDao,
    ChargesDao,
    TauxChangeDao,
    CloturesCaisseDao,
    UtilisateursDao,
    JournalAuditDao,
    ParametresDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'pharmagest',
              native: DriftNativeOptions(
                // Même emplacement que celui par défaut de drift_flutter ;
                // une restauration manuelle en attente est appliquée ici,
                // juste avant l'ouverture.
                databasePath: () async {
                  final fichier = await cheminBaseDonnees();
                  appliquerRestaurationEnAttente(fichier);
                  return fichier;
                },
              ),
              // Navigateur : SQLite compilé en WebAssembly, données gardées
              // dans le stockage du navigateur (OPFS ou IndexedDB).
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  /// À incrémenter à chaque changement de schéma, avec une étape de
  /// migration dans [migration].
  @override
  int get schemaVersion => 7;

  /// Une clôture de caisse enregistrée ne peut plus être modifiée ni
  /// supprimée, même par erreur de programmation (sauf `synced` /
  /// `updated_at`, réservés à la synchronisation).
  Future<void> _creerDeclencheursClotures() async {
    await customStatement(
      'CREATE TRIGGER IF NOT EXISTS clotures_caisse_figees_maj '
      'BEFORE UPDATE OF ${colonnesClotureFigees.join(', ')} '
      'ON clotures_caisse BEGIN '
      "SELECT RAISE(ABORT, 'cloture_caisse_figee'); END",
    );
    await customStatement(
      'CREATE TRIGGER IF NOT EXISTS clotures_caisse_figees_suppr '
      'BEFORE DELETE ON clotures_caisse BEGIN '
      "SELECT RAISE(ABORT, 'cloture_caisse_figee'); END",
    );
  }

  /// Chaque changement de lots.quantite_restante_unites (création, vente,
  /// annulation, retrait, correction) est inscrit dans mouvements_lots
  /// (delta), sauf quand la synchronisation applique des données reçues du
  /// serveur (réglage [cleApplicationSync] présent pendant la transaction).
  Future<void> _creerDeclencheursMouvements() async {
    const maintenant = "CAST(strftime('%s','now') AS INTEGER)";
    const horsSync =
        'NOT EXISTS (SELECT 1 FROM reglages_appareil '
        "WHERE cle = '$cleApplicationSync')";
    String inserer(String delta) =>
        'INSERT INTO mouvements_lots '
        '(id, created_at, updated_at, deleted, synced, lot_id, delta, date) '
        'VALUES (lower(hex(randomblob(16))), $maintenant, $maintenant, 0, 0, '
        'NEW.id, $delta, $maintenant);';
    await customStatement(
      'CREATE TRIGGER IF NOT EXISTS lots_mouvement_creation '
      'AFTER INSERT ON lots '
      'WHEN NEW.quantite_restante_unites <> 0 AND $horsSync BEGIN '
      '${inserer('NEW.quantite_restante_unites')} END',
    );
    await customStatement(
      'CREATE TRIGGER IF NOT EXISTS lots_mouvement_maj '
      'AFTER UPDATE OF quantite_restante_unites ON lots '
      'WHEN NEW.quantite_restante_unites <> OLD.quantite_restante_unites '
      'AND $horsSync BEGIN '
      '${inserer('NEW.quantite_restante_unites - OLD.quantite_restante_unites')} END',
    );
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await _creerDeclencheursClotures();
      await _creerDeclencheursMouvements();
    },
    onUpgrade: (m, from, to) async {
      // Recréer une table (alterTable) exige des clés étrangères inactives.
      await customStatement('PRAGMA foreign_keys = OFF');
      if (from < 2) {
        // v2 : conditionnement (plaquettes, nom de l'unité) + recherche
        // rapide sans accents.
        await m.addColumn(produits, produits.designationNormalisee);
        await m.addColumn(produits, produits.nomUnite);
        await m.addColumn(produits, produits.unitesParPlaquette);
        await m.addColumn(produits, produits.prixVentePlaquette);
        await m.createIndex(idxProduitsDesignationNormalisee);
        final existants = await customSelect(
          'SELECT id, designation FROM produits',
        ).get();
        for (final ligne in existants) {
          await customUpdate(
            'UPDATE produits SET designation_normalisee = ? WHERE id = ?',
            variables: [
              Variable<String>(
                normaliserRecherche(ligne.read<String>('designation')),
              ),
              Variable<String>(ligne.read<String>('id')),
            ],
          );
        }
      }
      if (from < 3) {
        // v3 : achats multi-devises, montant exact par ligne, retrait de lot.
        await m.addColumn(lots, lots.motifRetrait);
        await m.addColumn(lots, lots.retireLe);
        await m.addColumn(lignesAchat, lignesAchat.totalLigne);
        await m.addColumn(lignesAchat, lignesAchat.devise);
        await customStatement(
          'UPDATE lignes_achat SET total_ligne = quantite * prix_achat, '
          'devise = COALESCE((SELECT a.devise FROM achats a '
          'WHERE a.id = lignes_achat.achat_id), \'USD\')',
        );
        await m.alterTable(
          TableMigration(
            achats,
            newColumns: [achats.totalUsd, achats.totalCdf],
            columnTransformer: {
              achats.totalUsd: const CustomExpression<int>(
                "CASE WHEN devise = 'USD' THEN total ELSE 0 END",
              ),
              achats.totalCdf: const CustomExpression<int>(
                "CASE WHEN devise = 'CDF' THEN total ELSE 0 END",
              ),
            },
          ),
        );
      }
      if (from < 4) {
        // v4 : caisse (ordonnance, motif d'annulation) + réglages locaux.
        await m.addColumn(ventes, ventes.nomPatient);
        await m.addColumn(ventes, ventes.nomPrescripteur);
        await m.addColumn(ventes, ventes.motifAnnulation);
        await m.createTable(reglagesAppareil);
      }
      if (from < 5) {
        // v5 : clôture de caisse (période, détail figé) rendue immuable.
        await m.addColumn(cloturesCaisse, cloturesCaisse.debut);
        await m.addColumn(cloturesCaisse, cloturesCaisse.details);
        await _creerDeclencheursClotures();
      }
      if (from < 6) {
        // v6 : synchronisation. Mouvements de lots (le stock s'additionne
        // entre appareils) ; le reste actuel de chaque lot devient son
        // mouvement initial.
        await m.createTable(mouvementsLots);
        await m.createIndex(idxMouvementsLotsLot);
        await customStatement(
          'INSERT INTO mouvements_lots '
          '(id, created_at, updated_at, deleted, synced, lot_id, delta, date) '
          'SELECT lower(hex(randomblob(16))), created_at, updated_at, 0, 0, '
          'id, quantite_restante_unites, created_at FROM lots '
          'WHERE quantite_restante_unites <> 0',
        );
        await _creerDeclencheursMouvements();
      }
      if (from < 7) {
        // v7 : seuils d'alerte réglables (Paramètres).
        await m.addColumn(parametres, parametres.moisAlertePeremption);
        await m.addColumn(parametres, parametres.seuilStockDefaut);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Met à jour un enregistrement et le marque « à synchroniser »
  /// (updated_at = maintenant, synced = false).
  Future<void> modifier<T extends Table, D>(
    TableInfo<T, D> table,
    String id,
    Insertable<D> changements,
  ) {
    return transaction(() async {
      await (update(
        table,
      )..where((t) => (t as ColonnesSync).id.equals(id))).write(changements);
      await _marquerASynchroniser(table, id);
    });
  }

  /// Réglage propre à cet appareil (jamais synchronisé).
  Future<String?> lireReglage(String cle) async => (await (select(
    reglagesAppareil,
  )..where((r) => r.cle.equals(cle))).getSingleOrNull())?.valeur;

  Future<void> ecrireReglage(String cle, String? valeur) async {
    if (valeur == null) {
      await (delete(reglagesAppareil)..where((r) => r.cle.equals(cle))).go();
    } else {
      await into(reglagesAppareil).insertOnConflictUpdate(
        ReglagesAppareilCompanion.insert(cle: cle, valeur: valeur),
      );
    }
  }

  /// Identifiant unique de cet appareil (synchronisation), créé au besoin.
  Future<String> appareilId() async {
    final existant = await lireReglage(cleAppareilId);
    if (existant != null) return existant;
    final id = nouvelId();
    await ecrireReglage(cleAppareilId, id);
    return id;
  }

  /// Code court de l'appareil (4 caractères) inséré dans les numéros de
  /// vente : deux appareils qui vendent hors ligne n'ont jamais le même
  /// numéro (V20261205-K7Q2-0001).
  Future<String> codeAppareil() async {
    final existant = await lireReglage(cleAppareilCode);
    if (existant != null) return existant;
    const alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final hasard = nouvelId().replaceAll('-', '');
    final code = [
      for (var i = 0; i < 4; i++)
        alphabet[int.parse(
              hasard.substring(
                hasard.length - 2 * (i + 1),
                hasard.length - 2 * i,
              ),
              radix: 16,
            ) %
            alphabet.length],
    ].join();
    await ecrireReglage(cleAppareilCode, code);
    return code;
  }

  /// Utilisateur connecté (fixé par la session). Sert d'auteur par défaut
  /// aux entrées du journal d'audit ; null = action du système.
  String? utilisateurCourantId;

  /// Contrôle d'authenticité de la licence enregistrée (signature du
  /// serveur, voir `VerificateurLicence`). Fixé par [appDatabaseProvider]
  /// dans l'application ; null (tests) = le drapeau `licence_active` suffit.
  Future<bool> Function(ParametresPharmacie p)? controleLicence;

  /// Licence payante valable : ventes illimitées.
  Future<bool> licenceEstValide() async {
    final p = await parametresDao.obtenir();
    if (p == null || !p.licenceActive) return false;
    final controle = controleLicence;
    return controle == null || await controle(p);
  }

  /// Suppression LOGIQUE : la ligne reste en base (deleted = true) pour que
  /// la suppression soit propagée au serveur lors de la synchronisation.
  /// Chaque suppression est tracée dans le journal d'audit avec l'ancienne
  /// valeur complète.
  Future<void> supprimerLogiquement(
    TableInfo<Table, dynamic> table,
    String id,
  ) {
    return transaction(() async {
      final avant = await _instantane(table, id);
      await customUpdate(
        'UPDATE ${table.actualTableName} '
        'SET deleted = 1, synced = 0, updated_at = ? WHERE id = ?',
        variables: [Variable<DateTime>(DateTime.now()), Variable<String>(id)],
        updates: {table},
        updateKind: UpdateKind.update,
      );
      await journalAuditDao.enregistrer(
        action: ActionsAudit.suppression,
        nomTable: table.actualTableName,
        enregistrementId: id,
        ancienneValeur: avant,
      );
    });
  }

  /// Ligne brute au format JSON (sans le hash du PIN), pour l'audit.
  Future<String?> _instantane(
    TableInfo<Table, dynamic> table,
    String id,
  ) async {
    final ligne = await customSelect(
      'SELECT * FROM ${table.actualTableName} WHERE id = ?',
      variables: [Variable<String>(id)],
    ).getSingleOrNull();
    if (ligne == null) return null;
    final donnees = Map<String, Object?>.of(ligne.data)
      ..remove('code_pin_hache');
    return jsonEncode(donnees);
  }

  Future<void> _marquerASynchroniser(
    TableInfo<Table, dynamic> table,
    String id,
  ) {
    return customUpdate(
      'UPDATE ${table.actualTableName} '
      'SET synced = 0, updated_at = ? WHERE id = ?',
      variables: [Variable<DateTime>(DateTime.now()), Variable<String>(id)],
      updates: {table},
      updateKind: UpdateKind.update,
    );
  }
}

/// Réglage présent UNIQUEMENT pendant que la synchronisation applique des
/// données reçues : les déclencheurs de mouvements de lots l'ignorent.
const cleApplicationSync = 'sync.application';

/// Fichier de la base locale (dossier Documents de l'application).
Future<String> cheminBaseDonnees() async => chemin.join(
  (await getApplicationDocumentsDirectory()).path,
  'pharmagest.sqlite',
);

const cleAppareilId = 'appareil.id';
const cleAppareilCode = 'appareil.code';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final verificateur = VerificateurLicence.depuisConfig();
  final db = AppDatabase()
    ..controleLicence = (p) async =>
        p.licenceCle != null &&
        await verificateur.verifier(p.licenceCle!, pharmacieId: p.id) != null;
  ref.onDispose(db.close);
  return db;
});
