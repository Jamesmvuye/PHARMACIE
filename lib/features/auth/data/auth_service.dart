import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/pin_hasher.dart';
import 'package:pharmagest/features/auth/domain/erreurs_auth.dart';

/// Résultat d'une tentative de connexion.
sealed class ResultatConnexion {
  const ResultatConnexion();
}

class ConnexionReussie extends ResultatConnexion {
  const ConnexionReussie(this.utilisateur);
  final Utilisateur utilisateur;
}

class PinIncorrect extends ResultatConnexion {
  const PinIncorrect(this.essaisRestants);
  final int essaisRestants;
}

class CompteBloque extends ResultatConnexion {
  const CompteBloque(this.attente);
  final Duration attente;
}

class UtilisateurIndisponible extends ResultatConnexion {
  const UtilisateurIndisponible();
}

/// Premier lancement et connexion par PIN, 100 % hors ligne.
class AuthService {
  AuthService(this.db, {DateTime Function()? horloge})
    : _maintenant = horloge ?? DateTime.now;

  final AppDatabase db;
  final DateTime Function() _maintenant;

  /// Après [essaisMax] PIN faux, le compte est bloqué [dureeBlocage]
  /// (sur cet appareil, en mémoire) pour freiner les essais au hasard.
  static const int essaisMax = 5;
  static const Duration dureeBlocage = Duration(seconds: 30);

  final Map<String, int> _echecs = {};
  final Map<String, DateTime> _bloqueJusqua = {};

  /// Vrai si la pharmacie et au moins un utilisateur existent.
  Future<bool> estConfigure() async {
    final parametres = await db.parametresDao.obtenir();
    if (parametres == null) return false;
    return (await db.utilisateursDao.listerTous()).isNotEmpty;
  }

  /// Premier lancement : crée la pharmacie et le compte propriétaire.
  Future<Utilisateur> creerProprietaire({
    required String nomPharmacie,
    required String nom,
    required String pin,
  }) async {
    PinHasher.validerFormat(pin);
    if (nomPharmacie.trim().isEmpty || nom.trim().isEmpty) {
      throw ArgumentError('Nom obligatoire.');
    }
    return db.transaction(() async {
      if (await estConfigure()) {
        throw const ActionRefuseeException(MotifRefus.dejaConfigure);
      }
      await db.parametresDao.enregistrer(nomPharmacie: nomPharmacie.trim());
      return db.utilisateursDao.creer(
        nom: nom,
        pin: pin,
        role: RoleUtilisateur.proprietaire,
      );
    });
  }

  Future<ResultatConnexion> connecter(String utilisateurId, String pin) async {
    final maintenant = _maintenant();
    final bloque = _bloqueJusqua[utilisateurId];
    if (bloque != null && bloque.isAfter(maintenant)) {
      return CompteBloque(bloque.difference(maintenant));
    }

    final utilisateur = await db.utilisateursDao.parId(utilisateurId);
    if (utilisateur == null || !utilisateur.actif) {
      return const UtilisateurIndisponible();
    }

    if (await db.utilisateursDao.verifierPin(utilisateurId, pin)) {
      _echecs.remove(utilisateurId);
      _bloqueJusqua.remove(utilisateurId);
      await db.journalAuditDao.enregistrer(
        action: ActionsAudit.connexion,
        nomTable: 'utilisateurs',
        enregistrementId: utilisateurId,
        utilisateurId: utilisateurId,
      );
      return ConnexionReussie(utilisateur);
    }

    final echecs = (_echecs[utilisateurId] ?? 0) + 1;
    if (echecs >= essaisMax) {
      _echecs.remove(utilisateurId);
      _bloqueJusqua[utilisateurId] = maintenant.add(dureeBlocage);
      return const CompteBloque(dureeBlocage);
    }
    _echecs[utilisateurId] = echecs;
    return PinIncorrect(essaisMax - echecs);
  }
}
