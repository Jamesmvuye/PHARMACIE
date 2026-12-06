import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/database/tables.dart';

part 'achats_dao.g.dart';

/// Une ligne saisie lors d'une réception de marchandise.
class LigneAchatSaisie {
  const LigneAchatSaisie({
    required this.produitId,
    required this.quantiteUnites,
    required this.prixAchatUnitaire,
    required this.dateExpiration,
    this.numeroLot,
    this.devise,
    this.totalLigne,
  });

  final String produitId;

  /// En unités de base (l'écran convertit les boîtes).
  final int quantiteUnites;

  /// Prix d'une unité de base, en centimes de la devise de la ligne
  /// (arrondi si le prix a été saisi par boîte).
  final int prixAchatUnitaire;
  final DateTime dateExpiration;
  final String? numeroLot;

  /// Devise de la ligne ; null = devise par défaut de l'achat.
  final Devise? devise;

  /// Montant exact de la ligne (ex. 3 boîtes × 3,50 $) ; null =
  /// quantité × prix unitaire.
  final int? totalLigne;

  int get montant => totalLigne ?? quantiteUnites * prixAchatUnitaire;
}

/// Achats : chaque ligne crée un LOT, c'est ainsi que le stock augmente.
@DriftAccessor(tables: [Achats, LignesAchat])
class AchatsDao extends DatabaseAccessor<AppDatabase> with _$AchatsDaoMixin {
  AchatsDao(super.attachedDatabase);

  /// Enregistre l'achat, ses lignes et un lot par ligne, en UNE transaction :
  /// si une ligne échoue, rien n'est enregistré (ni achat, ni lot).
  /// [devise] = devise des lignes qui n'en précisent pas.
  /// [utilisateurId] : par défaut l'utilisateur connecté.
  Future<Achat> enregistrerAchat({
    required Devise devise,
    required List<LigneAchatSaisie> lignes,
    String? fournisseurId,
    String? utilisateurId,
    String? commentaire,
    DateTime? date,
  }) {
    if (lignes.isEmpty) {
      throw ArgumentError('Un achat doit contenir au moins une ligne.');
    }
    return transaction(() async {
      int total(Devise d) => lignes
          .where((l) => (l.devise ?? devise) == d)
          .fold(0, (s, l) => s + l.montant);
      final achat = await into(achats).insertReturning(
        AchatsCompanion.insert(
          fournisseurId: Value(fournisseurId),
          date: Value.absentIfNull(date),
          utilisateurId: Value(
            utilisateurId ?? attachedDatabase.utilisateurCourantId,
          ),
          commentaire: Value(commentaire),
          totalUsd: Value(total(Devise.usd)),
          totalCdf: Value(total(Devise.cdf)),
        ),
      );
      for (final l in lignes) {
        final d = l.devise ?? devise;
        final lot = await attachedDatabase.lotsDao.ajouterLot(
          produitId: l.produitId,
          dateExpiration: l.dateExpiration,
          quantiteUnites: l.quantiteUnites,
          prixAchatUnitaire: l.prixAchatUnitaire,
          devise: d,
          numeroLot: l.numeroLot,
        );
        await into(lignesAchat).insert(
          LignesAchatCompanion.insert(
            achatId: achat.id,
            produitId: l.produitId,
            lotId: lot.id,
            quantite: l.quantiteUnites,
            prixAchat: l.prixAchatUnitaire,
            totalLigne: Value(l.montant),
            devise: Value(d),
          ),
        );
      }
      return achat;
    });
  }

  Future<List<LigneAchat>> lignesDeAchat(String achatId) => (select(
    lignesAchat,
  )..where((l) => l.achatId.equals(achatId) & l.deleted.equals(false))).get();

  /// La ligne d'achat qui a créé ce lot (null pour un stock initial).
  Future<LigneAchat?> ligneDuLot(String lotId) =>
      (select(lignesAchat)
            ..where((l) => l.lotId.equals(lotId) & l.deleted.equals(false))
            ..limit(1))
          .getSingleOrNull();

  Future<Achat?> parId(String id) =>
      (select(achats)..where((a) => a.id.equals(id))).getSingleOrNull();
}
