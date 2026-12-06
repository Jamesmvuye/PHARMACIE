import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/app.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/sync/sync_controller.dart';

import '../database/outils_test_db.dart';
import '../outils_app.dart';
import 'compte_memoire.dart';

void main() {
  testWidgets('Patron à distance : connexion depuis un téléphone neuf, '
      'tableau en lecture seule, notifications', (tester) async {
    tester.view.physicalSize = const Size(500, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final compte = CompteMemoire();
    final pharmacie = ouvrirBaseDeTest();
    final telephone = ouvrirBaseDeTest();
    addTearDown(() async {
      await compte.fermer();
      await pharmacie.close();
      await telephone.close();
    });

    // La pharmacie a vendu, annulé une vente, et elle est sauvegardée.
    await tester.runAsync(() async {
      await pharmacie.parametresDao.enregistrer(
        nomPharmacie: 'Pharmacie du Lac',
      );
      final pat = await pharmacie.utilisateursDao.creer(
        nom: 'Pat',
        pin: '1234',
        role: RoleUtilisateur.proprietaire,
      );
      pharmacie.utilisateurCourantId = pat.id;
      final para = await creerParacetamol(pharmacie);
      await creerLot(
        pharmacie,
        para.id,
        unites: 100,
        expiration: dansNJours(400),
      );
      await vendre(pharmacie, para.id, quantite: 2);
      final v = await vendre(pharmacie, para.id, quantite: 1);
      await pharmacie.ventesDao.annulerVente(v.id, motif: 'Client parti');
      await compte.publier(pharmacie);
    });

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(telephone),
          compteDistantProvider.overrideWithValue(compte),
        ],
        child: const PharmaGestApp(),
      ),
    );
    await attendre(tester, find.byKey(const ValueKey('bouton-patron')));
    await tester.tap(find.byKey(const ValueKey('bouton-patron')));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const ValueKey('champ-email')),
      'patron@exemple.cd',
    );
    await tester.enterText(
      find.byKey(const ValueKey('champ-mot-de-passe')),
      'mauvais',
    );
    await tester.tap(find.byKey(const ValueKey('bouton-se-connecter')));
    await attendre(tester, find.byKey(const ValueKey('erreur-compte')));
    expect(find.text('E-mail ou mot de passe incorrect.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('champ-mot-de-passe')),
      'secret123',
    );
    await tester.tap(find.byKey(const ValueKey('bouton-se-connecter')));
    await attendre(tester, find.byKey(const ValueKey('bouton-recuperer')));
    expect(find.text('Pharmacie du Lac'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('bouton-recuperer')));

    // Tableau du patron, sans connexion par PIN.
    await attendre(tester, find.byKey(const ValueKey('patron-ventes-jour')));
    expect(find.text('Pharmacie du Lac'), findsOneWidget);
    expect(find.text('1 vente'), findsOneWidget);
    expect(find.text('1 vente annulée'), findsOneWidget);
    expect(find.text('1 nouvelle alerte'), findsOneWidget);
    expect(find.text('Vente annulée'), findsOneWidget);
    expect(find.textContaining('Motif : Client parti'), findsOneWidget);
    await attendre(tester, find.textContaining('À jour'));
    // Lecture seule : aucune entrée du menu de la pharmacie.
    expect(find.byKey(const ValueKey('menu-/sales')), findsNothing);

    // Une nouvelle annulation arrive en temps réel : notification.
    await tester.runAsync(() async {
      final para = (await pharmacie.produitsDao.rechercher('')).single;
      final v = await vendre(pharmacie, para.id, quantite: 1);
      await pharmacie.ventesDao.annulerVente(v.id, motif: 'Doublon');
      await compte.publier(pharmacie);
      compte.signalerChangement();
    });
    await attendre(tester, find.text('2 nouvelles alertes'));
    expect(find.text('Nouvelle alerte : Vente annulée'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('patron-marquer-lu')));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump(const Duration(seconds: 10));
    await attendre(tester, find.byKey(const ValueKey('patron-notifications')));
    expect(find.text('2 nouvelles alertes'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Paramètres : le propriétaire lie la pharmacie à son compte, '
      'la sauvegarde part, l\'indicateur affiche « À jour »', (tester) async {
    final compte = CompteMemoire();
    final db = ouvrirBaseDeTest();
    addTearDown(() async {
      await compte.fermer();
      await db.close();
    });
    await demarrerConnecte(
      tester,
      db,
      overrides: [compteDistantProvider.overrideWithValue(compte)],
    );
    expect(find.byKey(const ValueKey('indicateur-sync')), findsNothing);

    await tester.tap(find.byKey(const ValueKey('menu-/settings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('parametres-synchronisation')));
    await attendre(tester, find.byKey(const ValueKey('champ-email')));
    await tester.enterText(
      find.byKey(const ValueKey('champ-email')),
      'pat@exemple.cd',
    );
    await tester.enterText(
      find.byKey(const ValueKey('champ-mot-de-passe')),
      'secret123',
    );
    await tester.tap(
      find.byKey(const ValueKey('bouton-creer-compte-en-ligne')),
    );
    await attendre(tester, find.byKey(const ValueKey('synchro-lier')));
    await tester.tap(find.byKey(const ValueKey('synchro-lier')));
    await attendre(tester, find.byKey(const ValueKey('synchro-liee')));
    await attendre(tester, find.textContaining('À jour'));

    expect(compte.pharmacies, hasLength(1));
    expect(compte.serveur.nombre('parametres'), 1);
    expect(compte.serveur.nombre('utilisateurs'), 1);
    expect(find.byKey(const ValueKey('indicateur-sync')), findsWidgets);

    // Hors ligne : l'indicateur le dit, rien n'est perdu.
    compte.serveur.horsLigne = true;
    await tester.tap(find.byKey(const ValueKey('synchro-maintenant')));
    await attendre(tester, find.textContaining('Hors ligne'));

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
