import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/utils/monnaie.dart';
import 'package:pharmagest/features/purchases/data/achats_service.dart';
import 'package:pharmagest/features/purchases/domain/brouillon_achat.dart';
import 'package:pharmagest/l10n/app_localizations.dart';

String _deux(int n) => n.toString().padLeft(2, '0');

/// « 04/12/2026 14:05 »
String formaterDateHeure(DateTime d) =>
    '${_deux(d.day)}/${_deux(d.month)}/${d.year} '
    '${_deux(d.hour)}:${_deux(d.minute)}';

/// « 7,00 $ + 15 000 FC » (les devises à zéro sont omises).
String formaterTotaux(Map<Devise, int> totaux) {
  final parts = [
    for (final d in Devise.values)
      if ((totaux[d] ?? 0) != 0) formaterMontant(totaux[d]!, d),
  ];
  return parts.isEmpty ? formaterMontant(0, Devise.usd) : parts.join(' + ');
}

Map<Devise, int> totauxDesLignes(List<LigneBrouillon> lignes) => {
  for (final d in Devise.values)
    d: lignes.where((l) => l.devise == d).fold(0, (s, l) => s + l.total),
};

extension LibellesAchats on AppLocalizations {
  String motifAchat(AchatInvalideException e) {
    final texte = switch (e.motif) {
      MotifAchat.aucuneLigne => erreurAchatAucuneLigne,
      MotifAchat.quantiteInvalide => erreurAchatQuantite,
      MotifAchat.prixInvalide => erreurAchatPrix,
      MotifAchat.dateExpirationPassee => erreurAchatPerime,
      MotifAchat.nomFournisseurVide => erreurAchatNomFournisseur,
      MotifAchat.designationVide => erreurDesignationVide,
    };
    return e.ligne == null ? texte : achatErreurLigne(e.ligne!, texte);
  }
}
