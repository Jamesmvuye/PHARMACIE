import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/features/alerts/domain/regles_alertes.dart';
import 'package:pharmagest/features/finance/presentation/providers.dart';
import 'package:pharmagest/features/settings/presentation/providers.dart';

import '../database/outils_test_db.dart';
import '../outils_app.dart';

void main() {
  late AppDatabase db;

  setUp(() => db = ouvrirBaseDeTest());
  tearDown(() async {
    appliquerSeuilPeremption(moisAlertePeremptionDefaut);
    await db.close();
  });

  testWidgets('accueil : raccourci Nouvelle vente, compteur gratuit, '
      'synchronisation', (tester) async {
    await demarrerConnecte(tester, db);
    await attendre(
      tester,
      find.byKey(const ValueKey('compteur-ventes-gratuites')),
    );
    expect(find.text('0 / 30 ventes ce mois'), findsOneWidget);
    expect(find.byKey(const ValueKey('tableau-ventes-jour')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('tableau-synchronisation')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('raccourci-nouvelle-vente')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('caisse-taux')), findsOneWidget);
    // Pastille du compteur dans l'en-tête de la caisse.
    expect(
      find.byKey(const ValueKey('compteur-ventes-gratuites')),
      findsOneWidget,
    );
  });

  testWidgets('vendeur : arrive à la caisse, compteur visible mais pas '
      'cliquable', (tester) async {
    await demarrerConnecte(tester, db, role: RoleUtilisateur.vendeur);
    await attendre(
      tester,
      find.byKey(const ValueKey('compteur-ventes-gratuites')),
    );
    expect(find.byKey(const ValueKey('caisse-taux')), findsOneWidget);
    expect(find.byKey(const ValueKey('tableau-ventes-jour')), findsNothing);
  });

  testWidgets('Paramètres › Pharmacie : en-tête du reçu enregistré', (
    tester,
  ) async {
    await demarrerConnecte(tester, db);
    await tester.tap(find.text('Paramètres').first);
    await attendre(tester, find.byKey(const ValueKey('parametres-pharmacie')));
    expect(find.byKey(const ValueKey('parametres-sauvegarde')), findsOneWidget);
    expect(find.byKey(const ValueKey('parametres-licence')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('parametres-pharmacie')));
    await attendre(tester, find.byKey(const ValueKey('pharmacie-nom')));
    expect(find.text('Pharmacie Test'), findsOneWidget);
    await tester.enterText(find.byKey(const ValueKey('pharmacie-nom')), '');
    await tester.tap(find.byKey(const ValueKey('pharmacie-enregistrer')));
    await tester.pump();
    expect(find.text('Le nom est obligatoire.'), findsOneWidget);

    await tester.enterText(
      find.byKey(const ValueKey('pharmacie-nom')),
      'Pharmacie de la Paix',
    );
    await tester.enterText(
      find.byKey(const ValueKey('pharmacie-telephone')),
      '+243 81 000 0000',
    );
    await tester.tap(find.byKey(const ValueKey('pharmacie-enregistrer')));
    await attendre(tester, find.text('Modifications enregistrées.'));
    final p = (await tester.runAsync(db.parametresDao.obtenir))!;
    expect(p.nomPharmacie, 'Pharmacie de la Paix');
    expect(p.telephone, '+243 81 000 0000');
  });

  testWidgets('Paramètres › Seuils : péremption à 6 mois', (tester) async {
    await demarrerConnecte(tester, db);
    await tester.tap(find.text('Paramètres').first);
    await attendre(tester, find.byKey(const ValueKey('parametres-seuils')));
    await tester.tap(find.byKey(const ValueKey('parametres-seuils')));
    await attendre(tester, find.byKey(const ValueKey('seuil-mois')));
    await tester.tap(find.byKey(const ValueKey('seuil-mois')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('6 mois').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const ValueKey('seuil-stock')), '10');
    await tester.tap(find.byKey(const ValueKey('seuils-enregistrer')));
    await attendre(tester, find.text('Modifications enregistrées.'));
    expect(moisAlertePeremption, 6);
    final p = (await tester.runAsync(db.parametresDao.obtenir))!;
    expect(p.seuilStockDefaut, 10);
  });

  testWidgets('Paramètres › Langue : choix enregistré sur l\'appareil', (
    tester,
  ) async {
    await demarrerConnecte(tester, db);
    await tester.tap(find.text('Paramètres').first);
    await attendre(tester, find.byKey(const ValueKey('parametres-langue')));
    expect(find.text('Français'), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('parametres-langue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('langue-sw')));
    await attendre(tester, find.text('Kiswahili'));
    expect(
      Localizations.localeOf(
        tester.element(find.byKey(const ValueKey('parametres-langue'))),
      ),
      const Locale('sw'),
    );
    // Lingala : textes système repris du français (pas d'erreur).
    await tester.tap(find.byKey(const ValueKey('parametres-langue')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('langue-ln')));
    await attendre(tester, find.text('Lingála'));
    expect(await tester.runAsync(() => db.lireReglage(cleLangue)), 'ln');
  });

  testWidgets('Paramètres › Licence : clé mal saisie refusée', (tester) async {
    await demarrerConnecte(tester, db);
    await tester.tap(find.text('Paramètres').first);
    await attendre(tester, find.byKey(const ValueKey('parametres-licence')));
    await tester.tap(find.byKey(const ValueKey('parametres-licence')));
    await attendre(tester, find.byKey(const ValueKey('champ-cle-licence')));
    expect(
      find.byKey(const ValueKey('compteur-ventes-gratuites')),
      findsOneWidget,
    );
    await tester.enterText(
      find.byKey(const ValueKey('champ-cle-licence')),
      'ABC',
    );
    await tester.tap(find.byKey(const ValueKey('bouton-activer-licence')));
    await attendre(tester, find.byKey(const ValueKey('erreur-licence')));
    expect(
      find.text('Clé incorrecte. Elle a la forme PHG-XXXX-XXXX-XXXX.'),
      findsOneWidget,
    );
  });

  testWidgets('gérant : ni licence ni sauvegarde', (tester) async {
    await demarrerConnecte(tester, db, role: RoleUtilisateur.gerant);
    await tester.tap(find.text('Paramètres').first);
    await attendre(tester, find.byKey(const ValueKey('parametres-pharmacie')));
    expect(find.byKey(const ValueKey('parametres-licence')), findsNothing);
    expect(find.byKey(const ValueKey('parametres-sauvegarde')), findsNothing);
  });

  testWidgets('Paramètres › Sauvegarde : fichier exporté', (tester) async {
    final enregistres = <(String, int)>[];
    final dossier = Directory.systemTemp.createTempSync('pg_ecran');
    addTearDown(() => dossier.deleteSync(recursive: true));
    await demarrerConnecte(
      tester,
      db,
      overrides: [
        enregistrerFichierProvider.overrideWithValue((nom, octets, _) async {
          enregistres.add((nom, octets.length));
          return true;
        }),
        cheminBaseProvider.overrideWithValue(
          () async => '${dossier.path}/pharmagest.sqlite',
        ),
      ],
    );
    await tester.tap(find.text('Paramètres').first);
    await attendre(tester, find.byKey(const ValueKey('parametres-sauvegarde')));
    await tester.tap(find.byKey(const ValueKey('parametres-sauvegarde')));
    await attendre(tester, find.byKey(const ValueKey('sauvegarde-exporter')));
    await tester.tap(find.byKey(const ValueKey('sauvegarde-exporter')));
    for (var i = 0; i < 50 && enregistres.isEmpty; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 50)),
      );
      await tester.pump();
    }
    await attendre(tester, find.text('Sauvegarde enregistrée.'));
    expect(enregistres.single.$1, endsWith('.pgsauv'));
    expect(enregistres.single.$2, greaterThan(1000));
  });

  testWidgets('catalogue : liste paginée par 50', (tester) async {
    await tester.runAsync(() async {
      await db.batch((b) {
        for (var i = 0; i < 60; i++) {
          b.insert(
            db.produits,
            ProduitsCompanion.insert(
              designation: 'Produit ${i.toString().padLeft(2, '0')}',
              designationNormalisee: Value(
                'produit ${i.toString().padLeft(2, '0')}',
              ),
            ),
          );
        }
      });
    });
    await demarrerConnecte(tester, db);
    await tester.tap(find.text('Produits').first);
    await attendre(tester, find.byKey(const ValueKey('liste-produits')));
    expect(
      find.text('Plus de 50 produits : affinez la recherche ou faites défiler'),
      findsOneWidget,
    );
    // Défilement jusqu'en bas : la page suivante se charge toute seule.
    for (
      var i = 0;
      i < 40 && find.text('60 produits').evaluate().isEmpty;
      i++
    ) {
      await tester.drag(
        find.byKey(const ValueKey('liste-produits')),
        const Offset(0, -500),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 20)),
      );
      await tester.pump();
    }
    await attendre(tester, find.text('60 produits'));
    expect(find.byKey(const ValueKey('chargement-page')), findsNothing);
  });

  test('traductions : swahili et lingala ont toutes les clés du français', () {
    Set<String> cles(String langue) => (jsonDecode(
      File('lib/l10n/app_$langue.arb').readAsStringSync(),
    ) as Map<String, dynamic>).keys.where((k) => !k.startsWith('@')).toSet();
    final fr = cles('fr');
    for (final l in ['sw', 'ln']) {
      expect(cles(l), fr, reason: 'app_$l.arb');
    }
  });
}
