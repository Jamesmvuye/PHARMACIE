import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/dates.dart';
import 'package:pharmagest/features/alerts/data/alertes_service.dart';
import 'package:pharmagest/features/finance/data/finance_service.dart';
import 'package:pharmagest/features/finance/domain/rapport_financier.dart';
import 'package:pharmagest/features/patron/domain/notifications_patron.dart';

/// Réglage de l'appareil : date de la dernière notification vue.
const clePatronVu = 'patron.vu';

/// Notifications cherchées sur cette période.
const joursNotifications = 7;

/// Tableau de bord « Patron à distance », calculé sur les données reçues
/// du serveur (les mêmes calculs que dans la pharmacie).
class TableauPatron {
  const TableauPatron({
    required this.nomPharmacie,
    required this.nombreVentesJour,
    required this.nombreAnnuleesJour,
    required this.encaissements,
    required this.jour,
    required this.mois,
    required this.alertes,
    required this.dernieresActions,
    required this.noms,
    required this.notifications,
    required this.vuJusqua,
  });

  final String? nomPharmacie;
  final int nombreVentesJour;
  final int nombreAnnuleesJour;

  /// Ventes du jour + remboursements de dettes, par mode puis par devise
  /// (centimes). `credit` = vendu à crédit (pas encore encaissé).
  final Map<ModePaiement, Map<Devise, int>> encaissements;
  final RapportFinancier jour;
  final RapportFinancier mois;
  final Alertes alertes;
  final List<EntreeAudit> dernieresActions;

  /// Nom des utilisateurs (auteurs des actions).
  final Map<String, String> noms;
  final List<NotificationPatron> notifications;
  final DateTime? vuJusqua;

  List<NotificationPatron> get nouvelles => [
    for (final n in notifications)
      if (vuJusqua == null || n.date.isAfter(vuJusqua!)) n,
  ];
}

class PatronService {
  PatronService(this._db);
  final AppDatabase _db;

  Future<TableauPatron> tableau({DateTime? maintenant}) async {
    final now = maintenant ?? DateTime.now();
    final debut = debutDuJour(now);
    final fin = debutDuJourSuivant(now);
    final finance = FinanceService(_db);

    final encaissements = <ModePaiement, Map<Devise, int>>{};
    void ajouter(String mode, String devise, int montant) {
      final m = ModePaiement.values.firstWhere((x) => x.code == mode);
      final d = Devise.values.firstWhere((x) => x.code == devise);
      final parDevise = encaissements.putIfAbsent(m, () => {});
      parDevise[d] = (parDevise[d] ?? 0) + montant;
    }

    final variables = [Variable<DateTime>(debut), Variable<DateTime>(fin)];
    final ventes = await _db.customSelect('''
SELECT statut, mode_paiement, devise, SUM(total) AS s, COUNT(*) AS n
  FROM ventes
 WHERE deleted = 0 AND date >= ? AND date < ?
 GROUP BY statut, mode_paiement, devise''', variables: variables).get();
    var nombre = 0;
    var annulees = 0;
    for (final v in ventes) {
      if (v.read<String>('statut') == StatutVente.annulee.code) {
        annulees += v.read<int>('n');
        continue;
      }
      nombre += v.read<int>('n');
      ajouter(
        v.read<String>('mode_paiement'),
        v.read<String>('devise'),
        v.read<int>('s'),
      );
    }
    final remboursements = await _db.customSelect('''
SELECT p.mode_paiement, d.devise, SUM(p.montant) AS s
  FROM paiements_dette p
  JOIN dettes d ON d.id = p.dette_id
 WHERE p.deleted = 0 AND p.date >= ? AND p.date < ?
 GROUP BY p.mode_paiement, d.devise''', variables: variables).get();
    for (final r in remboursements) {
      ajouter(
        r.read<String>('mode_paiement'),
        r.read<String>('devise'),
        r.read<int>('s'),
      );
    }

    final audit = await _db.journalAuditDao.rechercher(
      du: debut.subtract(const Duration(days: joursNotifications)),
      limite: 1000,
    );
    final vu = await _db.lireReglage(clePatronVu);

    return TableauPatron(
      nomPharmacie: (await _db.parametresDao.obtenir())?.nomPharmacie,
      nombreVentesJour: nombre,
      nombreAnnuleesJour: annulees,
      encaissements: encaissements,
      jour: await finance.rapport(PeriodeRapport.jour, now, maintenant: now),
      mois: await finance.rapport(PeriodeRapport.mois, now, maintenant: now),
      alertes: await AlertesService(_db).calculer(maintenant: now),
      dernieresActions: audit.take(15).toList(),
      noms: {
        for (final u in await _db.utilisateursDao.listerTous()) u.id: u.nom,
      },
      notifications: notificationsPatron(audit),
      vuJusqua: vu == null ? null : DateTime.tryParse(vu),
    );
  }

  /// Toutes les notifications jusqu'à [date] sont lues.
  Future<void> marquerVu(DateTime date) =>
      _db.ecrireReglage(clePatronVu, date.toIso8601String());
}
