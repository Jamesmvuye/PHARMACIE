import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/app.dart';
import 'package:pharmagest/core/database/app_database.dart';

/// Laisse la base répondre (vraies attentes asynchrones) jusqu'à ce que
/// [cible] apparaisse.
Future<void> attendre(WidgetTester tester, Finder cible) async {
  for (var i = 0; i < 50 && cible.evaluate().isEmpty; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump();
  }
  await tester.pumpAndSettle();
  if (cible.evaluate().isEmpty) {
    final textes = find
        .byType(Text)
        .evaluate()
        .map((e) => (e.widget as Text).data)
        .whereType<String>();
    fail('Introuvable : $cible\nÀ l\'écran : ${textes.join(' | ')}');
  }
}

/// Fait défiler la fiche produit (liste paresseuse) jusqu'à [cle].
/// Vers le haut si [versLeHaut].
Future<void> defilerJusqua(
  WidgetTester tester,
  String cle, {
  bool versLeHaut = false,
  String liste = 'fiche-liste',
}) async {
  final cible = find.byKey(ValueKey(cle));
  final defilable = find.descendant(
    of: find.byKey(ValueKey(liste)),
    matching: find.byType(Scrollable),
  );
  await tester.scrollUntilVisible(
    cible,
    versLeHaut ? -200 : 200,
    scrollable: defilable.first,
    maxScrolls: 100,
  );
  await tester.pumpAndSettle();
}

/// Démarre l'application (grand écran) avec une pharmacie configurée et
/// connecte un utilisateur « Test » (PIN 1234) du [role] demandé.
Future<void> demarrerConnecte(
  WidgetTester tester,
  AppDatabase db, {
  RoleUtilisateur role = RoleUtilisateur.proprietaire,
  Size taille = const Size(1280, 900),
  List overrides = const [],
}) async {
  tester.view.physicalSize = taille;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.runAsync(() async {
    await db.parametresDao.enregistrer(nomPharmacie: 'Pharmacie Test');
    await db.utilisateursDao.creer(nom: 'Test', pin: '1234', role: role);
  });

  await tester.pumpWidget(
    ProviderScope(
      overrides: [appDatabaseProvider.overrideWithValue(db), ...overrides],
      child: const PharmaGestApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const ValueKey('utilisateur-Test')));
  await tester.pumpAndSettle();
  await tester.enterText(
    find.byKey(const ValueKey('champ-pin-connexion')),
    '1234',
  );
  await tester.tap(find.byKey(const ValueKey('bouton-connexion')));
  await tester.pumpAndSettle();
}
