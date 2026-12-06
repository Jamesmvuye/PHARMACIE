import 'dart:convert';

import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/auth/domain/erreurs_auth.dart';
import 'package:pharmagest/features/auth/domain/permissions.dart';

/// Paramètres › Informations de la pharmacie et Seuils d'alerte.
/// Ces données sont synchronisées : tous les appareils de la pharmacie
/// impriment le même en-tête de reçu et signalent les mêmes alertes.
class ParametresService {
  ParametresService(this._db);
  final AppDatabase _db;

  void _verifier(Utilisateur acteur) {
    if (!aLaPermission(acteur.role, Permission.parametres)) {
      throw const ActionRefuseeException(MotifRefus.permission);
    }
  }

  Future<ParametresPharmacie?> lire() => _db.parametresDao.obtenir();

  /// Nom, adresse et téléphone : l'en-tête des reçus.
  Future<void> enregistrerPharmacie({
    required String nom,
    String? adresse,
    String? telephone,
    required Utilisateur acteur,
  }) async {
    _verifier(acteur);
    final n = nom.trim();
    if (n.isEmpty) throw ArgumentError.value(nom, 'nom', 'obligatoire');
    String? nettoyer(String? s) =>
        s == null || s.trim().isEmpty ? null : s.trim();
    await _db.transaction(() async {
      final avant = await _db.parametresDao.obtenir();
      await _db.parametresDao.enregistrer(
        nomPharmacie: n,
        adresse: nettoyer(adresse),
        telephone: nettoyer(telephone),
      );
      final apres = await _db.parametresDao.obtenir();
      await _db.journalAuditDao.enregistrer(
        action: ActionsAudit.modificationParametres,
        nomTable: 'parametres',
        enregistrementId: apres?.id,
        utilisateurId: acteur.id,
        ancienneValeur: avant == null
            ? null
            : jsonEncode({
                'nom': avant.nomPharmacie,
                'adresse': avant.adresse,
                'telephone': avant.telephone,
              }),
        nouvelleValeur: jsonEncode({
          'nom': n,
          'adresse': nettoyer(adresse),
          'telephone': nettoyer(telephone),
        }),
      );
    });
  }

  /// [moisPeremption] : 1 à 24 mois ; [seuilStock] : seuil proposé pour
  /// les nouveaux produits (chaque produit garde le sien).
  Future<void> enregistrerSeuils({
    required int moisPeremption,
    required int seuilStock,
    required Utilisateur acteur,
  }) async {
    _verifier(acteur);
    await _db.transaction(() async {
      final avant = await _db.parametresDao.obtenir();
      await _db.parametresDao.definirSeuils(
        moisAlertePeremption: moisPeremption,
        seuilStockDefaut: seuilStock,
      );
      await _db.journalAuditDao.enregistrer(
        action: ActionsAudit.modificationParametres,
        nomTable: 'parametres',
        enregistrementId: avant?.id,
        utilisateurId: acteur.id,
        ancienneValeur: jsonEncode({
          'mois_alerte_peremption': avant?.moisAlertePeremption,
          'seuil_stock_defaut': avant?.seuilStockDefaut,
        }),
        nouvelleValeur: jsonEncode({
          'mois_alerte_peremption': moisPeremption,
          'seuil_stock_defaut': seuilStock,
        }),
      );
    });
    appliquerSeuilPeremption(moisPeremption);
  }
}
