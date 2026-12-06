import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/app.dart';
import 'package:pharmagest/core/database/app_database.dart';

import 'database/outils_test_db.dart';

const _menusComplets = [
  '/dashboard',
  '/sales',
  '/purchases',
  '/products',
  '/inventory',
  '/finance',
  '/alerts',
  '/settings',
];

void main() {
  testWidgets(
    'premier lancement → propriétaire → ajout d\'un vendeur → connexion vendeur',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final db = ouvrirBaseDeTest();
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
          child: const PharmaGestApp(),
        ),
      );
      await tester.pumpAndSettle();

      // 1. Premier lancement.
      expect(find.text('Bienvenue dans PharmaGest'), findsOneWidget);
      await tester.enterText(
        find.byKey(const ValueKey('champ-nom-pharmacie')),
        'Pharmacie Tujenge',
      );
      await tester.enterText(find.byKey(const ValueKey('champ-nom')), 'Alice');
      await tester.enterText(find.byKey(const ValueKey('champ-pin')), '2580');
      await tester.enterText(
        find.byKey(const ValueKey('champ-pin-confirmation')),
        '2580',
      );
      await tester.tap(find.byKey(const ValueKey('bouton-creer-compte')));
      await tester.pumpAndSettle();

      // 2. Le propriétaire voit les 8 menus.
      for (final m in _menusComplets) {
        expect(find.byKey(ValueKey('menu-$m')), findsOneWidget, reason: m);
      }

      // 3. Ajout d'un vendeur.
      await tester.tap(find.byKey(const ValueKey('menu-/settings')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('parametres-employes')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('bouton-ajouter-employe')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const ValueKey('ajout-nom')), 'Jean');
      await tester.enterText(find.byKey(const ValueKey('ajout-pin')), '1234');
      await tester.enterText(
        find.byKey(const ValueKey('ajout-pin-confirmation')),
        '1234',
      );
      await tester.tap(find.byKey(const ValueKey('ajout-valider')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('employe-Jean')), findsOneWidget);
      expect(find.text('Vendeur'), findsWidgets);

      // 4. Changement d'utilisateur.
      await tester.tap(find.byKey(const ValueKey('bouton-deconnexion')));
      await tester.pumpAndSettle();
      expect(find.text('Qui êtes-vous ?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('utilisateur-Jean')));
      await tester.pumpAndSettle();

      // PIN faux.
      await tester.enterText(
        find.byKey(const ValueKey('champ-pin-connexion')),
        '9999',
      );
      await tester.tap(find.byKey(const ValueKey('bouton-connexion')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('erreur-connexion')), findsOneWidget);

      // PIN correct.
      await tester.enterText(
        find.byKey(const ValueKey('champ-pin-connexion')),
        '1234',
      );
      await tester.tap(find.byKey(const ValueKey('bouton-connexion')));
      await tester.pumpAndSettle();

      // 5. Le vendeur ne voit que « Ventes ».
      expect(find.byKey(const ValueKey('menu-/sales')), findsOneWidget);
      for (final m in _menusComplets.where((m) => m != '/sales')) {
        expect(find.byKey(ValueKey('menu-$m')), findsNothing, reason: m);
      }
      expect(find.text('Jean'), findsOneWidget);
    },
  );
}
