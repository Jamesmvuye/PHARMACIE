import 'package:drift/drift.dart';
import 'package:pharmagest/core/database/app_database.dart';
import 'package:pharmagest/core/sync/tables_sync.dart';

/// Génère la migration SQL Supabase à partir du schéma Drift : les tables
/// du serveur ont EXACTEMENT les colonnes de la base locale, plus
/// `pharmacie_id`, `recu_le` et `appareil_id`.
///
/// Le fichier `supabase/migrations/20261205000000_pharmagest_sync.sql` est
/// produit par cette fonction ; un test vérifie qu'il est à jour
/// (`flutter test test/sync/schema_supabase_test.dart --update-goldens`
/// pour le régénérer après une évolution du schéma local).
String genererSqlSupabase(AppDatabase db) {
  final b = StringBuffer()..writeln(_entete);
  for (final table in tablesSynchronisees(db)) {
    b.writeln(_table(table));
  }
  b
    ..writeln(_realtime)
    ..writeln(_licences);
  return b.toString();
}

const _licences = r'''
-- ── Licences ────────────────────────────────────────────────────────────
-- Clés vendues (PHG-XXXX-XXXX-XXXX). Lues et liées UNIQUEMENT par la
-- fonction `activer-licence` (clé service_role, côté serveur) : aucune
-- politique RLS, donc invisibles pour les applications.
-- Ajouter une clé : insert into public.licences (cle) values ('PHG-…');
create table if not exists public.licences (
  cle text primary key,
  active boolean not null default true,
  expire_le timestamptz,                  -- null : sans échéance
  pharmacie_id text,                      -- fixé à la 1re activation
  appareil_id text,
  activee_le timestamptz,
  cree_le timestamptz not null default now(),
  note text                               -- client, facture…
);
alter table public.licences enable row level security;''';

String _typeSql(Object type) => switch (type) {
  DriftSqlType.string => 'text',
  DriftSqlType.int || DriftSqlType.bigInt => 'bigint',
  DriftSqlType.bool => 'boolean',
  DriftSqlType.dateTime => 'timestamptz',
  DriftSqlType.double => 'double precision',
  DriftSqlType.blob => 'bytea',
  _ => 'text',
};

String _table(TableInfo<Table, dynamic> table) {
  final t = table.actualTableName;
  final colonnes = [
    for (final c in table.$columns)
      if (c.name != 'synced')
        '  ${c.name} ${_typeSql(c.type)}'
            '${c.name == 'id'
                ? ' primary key'
                : c.$nullable
                ? ''
                : ' not null'}',
    '  pharmacie_id text not null references public.pharmacies (id)',
    '  recu_le timestamptz not null default now()',
    '  appareil_id text',
  ];
  final b = StringBuffer()
    ..writeln('-- ── $t ${'─' * (60 - t.length)}')
    ..writeln('create table if not exists public.$t (')
    ..writeln(colonnes.join(',\n'))
    ..writeln(');')
    ..writeln(
      'create index if not exists ${t}_curseur '
      'on public.$t (pharmacie_id, recu_le, id);',
    )
    ..writeln('alter table public.$t enable row level security;')
    ..writeln('drop policy if exists ${t}_lecture on public.$t;')
    ..writeln(
      'create policy ${t}_lecture on public.$t for select to authenticated\n'
      '  using (public.est_membre(pharmacie_id));',
    )
    ..writeln('drop policy if exists ${t}_ajout on public.$t;')
    ..writeln(
      'create policy ${t}_ajout on public.$t for insert to authenticated\n'
      '  with check (public.peut_ecrire(pharmacie_id));',
    )
    ..writeln('drop policy if exists ${t}_maj on public.$t;')
    ..writeln(
      'create policy ${t}_maj on public.$t for update to authenticated\n'
      '  using (public.peut_ecrire(pharmacie_id))\n'
      '  with check (public.peut_ecrire(pharmacie_id));',
    )
    ..writeln('-- Aucune politique DELETE : rien n\'est jamais effacé.')
    ..writeln('drop trigger if exists t10_avant_ecriture on public.$t;')
    ..writeln(
      'create trigger t10_avant_ecriture before insert or update '
      'on public.$t\n'
      '  for each row execute function public.pg_avant_ecriture();',
    );
  if (tablesInsertionSeule.contains(t)) {
    b
      ..writeln('drop trigger if exists t20_figee on public.$t;')
      ..writeln(
        'create trigger t20_figee before update on public.$t\n'
        '  for each row execute function public.pg_figee();',
      );
  }
  if (t == 'lots') {
    b
      ..writeln('drop trigger if exists t20_lots_reste on public.lots;')
      ..writeln(
        'create trigger t20_lots_reste before insert or update '
        'on public.lots\n'
        '  for each row execute function public.pg_lots_reste();',
      );
  }
  if (t == 'mouvements_lots') {
    b
      ..writeln(
        'drop trigger if exists t30_mouvement_applique '
        'on public.mouvements_lots;',
      )
      ..writeln(
        'create trigger t30_mouvement_applique after insert '
        'on public.mouvements_lots\n'
        '  for each row execute function public.pg_mouvement_applique();',
      );
  }
  return b.toString();
}

const _entete = r'''
-- ═══════════════════════════════════════════════════════════════════════
-- PharmaGest — synchronisation et sauvegarde (Supabase / PostgreSQL)
-- FICHIER GÉNÉRÉ par lib/core/sync/schema_supabase.dart : ne pas modifier
-- à la main. À exécuter dans l'éditeur SQL de Supabase (ou `supabase db
-- push`). Rejouable sans danger.
--
-- Sécurité : Row Level Security sur toutes les tables. Un compte ne voit et
-- n'écrit que les lignes des pharmacies dont il est membre (table membres).
-- Rien n'est jamais supprimé (suppression logique : colonne deleted).
-- ═══════════════════════════════════════════════════════════════════════

-- ── Comptes ─────────────────────────────────────────────────────────────
create table if not exists public.pharmacies (
  id text primary key,                       -- = parametres.id local
  nom text not null,
  proprietaire_id uuid not null references auth.users (id),
  cree_le timestamptz not null default now()
);

create table if not exists public.membres (
  pharmacie_id text not null references public.pharmacies (id)
    on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  -- proprietaire : lecture + écriture ; lecteur : lecture seule.
  role text not null check (role in ('proprietaire', 'lecteur')),
  primary key (pharmacie_id, user_id)
);

create or replace function public.est_membre(p text)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.membres m
    where m.pharmacie_id = p and m.user_id = (select auth.uid())
  );
$$;

create or replace function public.peut_ecrire(p text)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.membres m
    where m.pharmacie_id = p and m.user_id = (select auth.uid())
      and m.role = 'proprietaire'
  );
$$;

-- Lie une pharmacie (id = parametres.id de l'appareil) au compte connecté.
-- Refuse une pharmacie déjà liée à un autre compte.
create or replace function public.creer_pharmacie(p_id text, p_nom text)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'non connecté' using errcode = '28000';
  end if;
  if exists (select 1 from public.pharmacies where id = p_id) then
    if not public.peut_ecrire(p_id) then
      raise exception 'pharmacie liée à un autre compte'
        using errcode = '42501';
    end if;
    return;
  end if;
  insert into public.pharmacies (id, nom, proprietaire_id)
    values (p_id, p_nom, auth.uid());
  insert into public.membres (pharmacie_id, user_id, role)
    values (p_id, auth.uid(), 'proprietaire');
end;
$$;

-- Pharmacies du compte connecté (restauration, mode patron).
create or replace function public.mes_pharmacies()
returns table (id text, nom text, role text)
language sql stable security definer set search_path = ''
as $$
  select p.id, p.nom, m.role
  from public.pharmacies p
  join public.membres m on m.pharmacie_id = p.id
  where m.user_id = (select auth.uid())
  order by p.cree_le;
$$;

revoke all on function public.est_membre(text) from public, anon;
revoke all on function public.peut_ecrire(text) from public, anon;
revoke all on function public.creer_pharmacie(text, text) from public, anon;
revoke all on function public.mes_pharmacies() from public, anon;
grant execute on function public.est_membre(text) to authenticated;
grant execute on function public.peut_ecrire(text) to authenticated;
grant execute on function public.creer_pharmacie(text, text) to authenticated;
grant execute on function public.mes_pharmacies() to authenticated;

alter table public.pharmacies enable row level security;
alter table public.membres enable row level security;
drop policy if exists pharmacies_lecture on public.pharmacies;
create policy pharmacies_lecture on public.pharmacies for select
  to authenticated using (public.est_membre(id));
drop policy if exists membres_lecture on public.membres;
create policy membres_lecture on public.membres for select
  to authenticated using (user_id = (select auth.uid()));
-- Pas d'écriture directe : uniquement par creer_pharmacie().

-- ── Règles de synchronisation ───────────────────────────────────────────
-- Toutes les tables : heure de réception (curseur des appareils), la
-- pharmacie d'une ligne ne change jamais, et LA VERSION LA PLUS RÉCENTE
-- (updated_at) GAGNE : une modification plus ancienne est ignorée.
create or replace function public.pg_avant_ecriture()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.recu_le := clock_timestamp();
  if tg_op = 'UPDATE' then
    new.pharmacie_id := old.pharmacie_id;
    if pg_trigger_depth() = 1 and new.updated_at < old.updated_at then
      return null;
    end if;
  end if;
  return new;
end;
$$;

-- Mouvements de lots et clôtures de caisse : jamais modifiés.
create or replace function public.pg_figee()
returns trigger language plpgsql set search_path = ''
as $$
begin
  return null;
end;
$$;

-- STOCK : le reste d'un lot n'est jamais écrit par un appareil (il serait
-- écrasé par le dernier qui synchronise). Il vaut la somme des mouvements.
create or replace function public.pg_lots_reste()
returns trigger language plpgsql set search_path = ''
as $$
begin
  if pg_trigger_depth() = 1 then
    if tg_op = 'INSERT' then
      new.quantite_restante_unites := 0;
    else
      new.quantite_restante_unites := old.quantite_restante_unites;
    end if;
  end if;
  return new;
end;
$$;

-- Chaque mouvement reçu (une seule fois : envoi en insertion seule)
-- s'ajoute au reste du lot. Les ventes de plusieurs appareils
-- s'additionnent, rien n'est écrasé.
create or replace function public.pg_mouvement_applique()
returns trigger language plpgsql set search_path = ''
as $$
begin
  update public.lots
    set quantite_restante_unites = quantite_restante_unites + new.delta
    where id = new.lot_id and pharmacie_id = new.pharmacie_id;
  return null;
end;
$$;
''';

const _realtime = r'''
-- ── Temps réel (tableau de bord du patron) ──────────────────────────────
do $$
declare
  t text;
begin
  foreach t in array array['ventes', 'journal_audit', 'clotures_caisse',
      'lots', 'charges'] loop
    begin
      execute format('alter publication supabase_realtime add table public.%I', t);
    exception when duplicate_object then null;
    end;
  end loop;
end;
$$;''';
