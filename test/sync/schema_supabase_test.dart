import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pharmagest/core/sync/schema_supabase.dart';
import 'package:pharmagest/core/sync/tables_sync.dart';

import '../database/outils_test_db.dart';

const _fichier = 'supabase/migrations/20261205000000_pharmagest_sync.sql';

void main() {
  test('la migration Supabase est à jour avec le schéma local '
      '(régénérer : --update-goldens)', () async {
    final db = ouvrirBaseDeTest();
    addTearDown(db.close);
    final sql = genererSqlSupabase(db);
    final fichier = File(_fichier);
    if (autoUpdateGoldenFiles || !fichier.existsSync()) {
      fichier
        ..createSync(recursive: true)
        ..writeAsStringSync(sql);
    }
    expect(
      fichier.readAsStringSync().replaceAll('\r\n', '\n'),
      sql,
      reason:
          'Schéma local modifié : relancer avec --update-goldens puis '
          'appliquer la migration sur Supabase.',
    );
  });

  test(
    'chaque table synchronisée a pharmacie_id, la RLS et ses règles',
    () async {
      final db = ouvrirBaseDeTest();
      addTearDown(db.close);
      final sql = genererSqlSupabase(db);
      for (final t in tablesSynchronisees(db)) {
        final nom = t.actualTableName;
        expect(sql, contains('create table if not exists public.$nom ('));
        expect(
          sql,
          contains('alter table public.$nom enable row level security;'),
        );
        expect(sql, contains('create policy ${nom}_lecture on public.$nom'));
        // Toutes les colonnes locales existent sur le serveur.
        for (final c in t.$columns) {
          if (c.name == 'synced') continue;
          expect(
            RegExp(
              'create table if not exists public\\.$nom \\([^;]*'
              '\\n  ${c.name} ',
            ).hasMatch(sql),
            isTrue,
            reason: '$nom.${c.name}',
          );
        }
      }
      expect(sql, isNot(contains('for delete')));
      expect(sql, isNot(contains('reglages_appareil')));
      expect(sql, contains('create trigger t20_lots_reste'));
      expect(sql, contains('create trigger t30_mouvement_applique'));
      expect(
        sql,
        contains(
          'on public.clotures_caisse\n  for each row execute '
          'function public.pg_figee()',
        ),
      );
    },
  );
}
