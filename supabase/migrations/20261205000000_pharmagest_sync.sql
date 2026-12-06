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

-- ── utilisateurs ────────────────────────────────────────────────
create table if not exists public.utilisateurs (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  nom text not null,
  code_pin_hache text not null,
  role text not null,
  actif boolean not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists utilisateurs_curseur on public.utilisateurs (pharmacie_id, recu_le, id);
alter table public.utilisateurs enable row level security;
drop policy if exists utilisateurs_lecture on public.utilisateurs;
create policy utilisateurs_lecture on public.utilisateurs for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists utilisateurs_ajout on public.utilisateurs;
create policy utilisateurs_ajout on public.utilisateurs for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists utilisateurs_maj on public.utilisateurs;
create policy utilisateurs_maj on public.utilisateurs for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.utilisateurs;
create trigger t10_avant_ecriture before insert or update on public.utilisateurs
  for each row execute function public.pg_avant_ecriture();

-- ── parametres ──────────────────────────────────────────────────
create table if not exists public.parametres (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  nom_pharmacie text not null,
  adresse text,
  telephone text,
  licence_cle text,
  licence_active boolean not null,
  mois_alerte_peremption bigint not null,
  seuil_stock_defaut bigint not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists parametres_curseur on public.parametres (pharmacie_id, recu_le, id);
alter table public.parametres enable row level security;
drop policy if exists parametres_lecture on public.parametres;
create policy parametres_lecture on public.parametres for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists parametres_ajout on public.parametres;
create policy parametres_ajout on public.parametres for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists parametres_maj on public.parametres;
create policy parametres_maj on public.parametres for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.parametres;
create trigger t10_avant_ecriture before insert or update on public.parametres
  for each row execute function public.pg_avant_ecriture();

-- ── categories ──────────────────────────────────────────────────
create table if not exists public.categories (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  nom text not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists categories_curseur on public.categories (pharmacie_id, recu_le, id);
alter table public.categories enable row level security;
drop policy if exists categories_lecture on public.categories;
create policy categories_lecture on public.categories for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists categories_ajout on public.categories;
create policy categories_ajout on public.categories for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists categories_maj on public.categories;
create policy categories_maj on public.categories for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.categories;
create trigger t10_avant_ecriture before insert or update on public.categories
  for each row execute function public.pg_avant_ecriture();

-- ── fournisseurs ────────────────────────────────────────────────
create table if not exists public.fournisseurs (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  nom text not null,
  telephone text,
  adresse text,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists fournisseurs_curseur on public.fournisseurs (pharmacie_id, recu_le, id);
alter table public.fournisseurs enable row level security;
drop policy if exists fournisseurs_lecture on public.fournisseurs;
create policy fournisseurs_lecture on public.fournisseurs for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists fournisseurs_ajout on public.fournisseurs;
create policy fournisseurs_ajout on public.fournisseurs for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists fournisseurs_maj on public.fournisseurs;
create policy fournisseurs_maj on public.fournisseurs for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.fournisseurs;
create trigger t10_avant_ecriture before insert or update on public.fournisseurs
  for each row execute function public.pg_avant_ecriture();

-- ── clients ─────────────────────────────────────────────────────
create table if not exists public.clients (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  nom text not null,
  telephone text,
  type text not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists clients_curseur on public.clients (pharmacie_id, recu_le, id);
alter table public.clients enable row level security;
drop policy if exists clients_lecture on public.clients;
create policy clients_lecture on public.clients for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists clients_ajout on public.clients;
create policy clients_ajout on public.clients for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists clients_maj on public.clients;
create policy clients_maj on public.clients for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.clients;
create trigger t10_avant_ecriture before insert or update on public.clients
  for each row execute function public.pg_avant_ecriture();

-- ── produits ────────────────────────────────────────────────────
create table if not exists public.produits (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  designation text not null,
  designation_normalisee text not null,
  categorie_id text,
  reference text,
  code_barre text,
  forme text,
  dosage text,
  sur_ordonnance boolean not null,
  unite_vente text not null,
  nom_unite text not null,
  unites_par_boite bigint not null,
  unites_par_plaquette bigint,
  prix_vente_boite bigint not null,
  prix_vente_plaquette bigint,
  prix_vente_unite bigint,
  devise text not null,
  seuil_alerte_stock bigint not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists produits_curseur on public.produits (pharmacie_id, recu_le, id);
alter table public.produits enable row level security;
drop policy if exists produits_lecture on public.produits;
create policy produits_lecture on public.produits for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists produits_ajout on public.produits;
create policy produits_ajout on public.produits for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists produits_maj on public.produits;
create policy produits_maj on public.produits for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.produits;
create trigger t10_avant_ecriture before insert or update on public.produits
  for each row execute function public.pg_avant_ecriture();

-- ── lots ────────────────────────────────────────────────────────
create table if not exists public.lots (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  produit_id text not null,
  numero_lot text,
  date_expiration timestamptz not null,
  quantite_initiale_unites bigint not null,
  quantite_restante_unites bigint not null,
  prix_achat_unitaire bigint not null,
  devise text not null,
  motif_retrait text,
  retire_le timestamptz,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists lots_curseur on public.lots (pharmacie_id, recu_le, id);
alter table public.lots enable row level security;
drop policy if exists lots_lecture on public.lots;
create policy lots_lecture on public.lots for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists lots_ajout on public.lots;
create policy lots_ajout on public.lots for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists lots_maj on public.lots;
create policy lots_maj on public.lots for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.lots;
create trigger t10_avant_ecriture before insert or update on public.lots
  for each row execute function public.pg_avant_ecriture();
drop trigger if exists t20_lots_reste on public.lots;
create trigger t20_lots_reste before insert or update on public.lots
  for each row execute function public.pg_lots_reste();

-- ── mouvements_lots ─────────────────────────────────────────────
create table if not exists public.mouvements_lots (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  lot_id text not null,
  delta bigint not null,
  date timestamptz not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists mouvements_lots_curseur on public.mouvements_lots (pharmacie_id, recu_le, id);
alter table public.mouvements_lots enable row level security;
drop policy if exists mouvements_lots_lecture on public.mouvements_lots;
create policy mouvements_lots_lecture on public.mouvements_lots for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists mouvements_lots_ajout on public.mouvements_lots;
create policy mouvements_lots_ajout on public.mouvements_lots for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists mouvements_lots_maj on public.mouvements_lots;
create policy mouvements_lots_maj on public.mouvements_lots for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.mouvements_lots;
create trigger t10_avant_ecriture before insert or update on public.mouvements_lots
  for each row execute function public.pg_avant_ecriture();
drop trigger if exists t20_figee on public.mouvements_lots;
create trigger t20_figee before update on public.mouvements_lots
  for each row execute function public.pg_figee();
drop trigger if exists t30_mouvement_applique on public.mouvements_lots;
create trigger t30_mouvement_applique after insert on public.mouvements_lots
  for each row execute function public.pg_mouvement_applique();

-- ── achats ──────────────────────────────────────────────────────
create table if not exists public.achats (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  fournisseur_id text,
  date timestamptz not null,
  utilisateur_id text,
  commentaire text,
  total_usd bigint not null,
  total_cdf bigint not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists achats_curseur on public.achats (pharmacie_id, recu_le, id);
alter table public.achats enable row level security;
drop policy if exists achats_lecture on public.achats;
create policy achats_lecture on public.achats for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists achats_ajout on public.achats;
create policy achats_ajout on public.achats for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists achats_maj on public.achats;
create policy achats_maj on public.achats for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.achats;
create trigger t10_avant_ecriture before insert or update on public.achats
  for each row execute function public.pg_avant_ecriture();

-- ── lignes_achat ────────────────────────────────────────────────
create table if not exists public.lignes_achat (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  achat_id text not null,
  produit_id text not null,
  lot_id text not null,
  quantite bigint not null,
  prix_achat bigint not null,
  total_ligne bigint not null,
  devise text not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists lignes_achat_curseur on public.lignes_achat (pharmacie_id, recu_le, id);
alter table public.lignes_achat enable row level security;
drop policy if exists lignes_achat_lecture on public.lignes_achat;
create policy lignes_achat_lecture on public.lignes_achat for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists lignes_achat_ajout on public.lignes_achat;
create policy lignes_achat_ajout on public.lignes_achat for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists lignes_achat_maj on public.lignes_achat;
create policy lignes_achat_maj on public.lignes_achat for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.lignes_achat;
create trigger t10_avant_ecriture before insert or update on public.lignes_achat
  for each row execute function public.pg_avant_ecriture();

-- ── ventes ──────────────────────────────────────────────────────
create table if not exists public.ventes (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  numero text not null,
  date timestamptz not null,
  utilisateur_id text,
  client_id text,
  total bigint not null,
  devise text not null,
  taux_du_jour double precision not null,
  mode_paiement text not null,
  reference_paiement text,
  statut text not null,
  nom_patient text,
  nom_prescripteur text,
  motif_annulation text,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists ventes_curseur on public.ventes (pharmacie_id, recu_le, id);
alter table public.ventes enable row level security;
drop policy if exists ventes_lecture on public.ventes;
create policy ventes_lecture on public.ventes for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists ventes_ajout on public.ventes;
create policy ventes_ajout on public.ventes for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists ventes_maj on public.ventes;
create policy ventes_maj on public.ventes for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.ventes;
create trigger t10_avant_ecriture before insert or update on public.ventes
  for each row execute function public.pg_avant_ecriture();

-- ── lignes_vente ────────────────────────────────────────────────
create table if not exists public.lignes_vente (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  vente_id text not null,
  produit_id text not null,
  lot_id text not null,
  quantite_unites bigint not null,
  mode text not null,
  prix_unitaire bigint not null,
  total_ligne bigint not null,
  prix_achat_unitaire bigint not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists lignes_vente_curseur on public.lignes_vente (pharmacie_id, recu_le, id);
alter table public.lignes_vente enable row level security;
drop policy if exists lignes_vente_lecture on public.lignes_vente;
create policy lignes_vente_lecture on public.lignes_vente for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists lignes_vente_ajout on public.lignes_vente;
create policy lignes_vente_ajout on public.lignes_vente for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists lignes_vente_maj on public.lignes_vente;
create policy lignes_vente_maj on public.lignes_vente for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.lignes_vente;
create trigger t10_avant_ecriture before insert or update on public.lignes_vente
  for each row execute function public.pg_avant_ecriture();

-- ── dettes ──────────────────────────────────────────────────────
create table if not exists public.dettes (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  client_id text not null,
  vente_id text,
  montant bigint not null,
  montant_paye bigint not null,
  devise text not null,
  statut text not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists dettes_curseur on public.dettes (pharmacie_id, recu_le, id);
alter table public.dettes enable row level security;
drop policy if exists dettes_lecture on public.dettes;
create policy dettes_lecture on public.dettes for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists dettes_ajout on public.dettes;
create policy dettes_ajout on public.dettes for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists dettes_maj on public.dettes;
create policy dettes_maj on public.dettes for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.dettes;
create trigger t10_avant_ecriture before insert or update on public.dettes
  for each row execute function public.pg_avant_ecriture();

-- ── paiements_dette ─────────────────────────────────────────────
create table if not exists public.paiements_dette (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  dette_id text not null,
  montant bigint not null,
  date timestamptz not null,
  mode_paiement text not null,
  reference_paiement text,
  utilisateur_id text,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists paiements_dette_curseur on public.paiements_dette (pharmacie_id, recu_le, id);
alter table public.paiements_dette enable row level security;
drop policy if exists paiements_dette_lecture on public.paiements_dette;
create policy paiements_dette_lecture on public.paiements_dette for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists paiements_dette_ajout on public.paiements_dette;
create policy paiements_dette_ajout on public.paiements_dette for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists paiements_dette_maj on public.paiements_dette;
create policy paiements_dette_maj on public.paiements_dette for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.paiements_dette;
create trigger t10_avant_ecriture before insert or update on public.paiements_dette
  for each row execute function public.pg_avant_ecriture();

-- ── charges ─────────────────────────────────────────────────────
create table if not exists public.charges (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  type text not null,
  montant bigint not null,
  devise text not null,
  date timestamptz not null,
  description text,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists charges_curseur on public.charges (pharmacie_id, recu_le, id);
alter table public.charges enable row level security;
drop policy if exists charges_lecture on public.charges;
create policy charges_lecture on public.charges for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists charges_ajout on public.charges;
create policy charges_ajout on public.charges for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists charges_maj on public.charges;
create policy charges_maj on public.charges for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.charges;
create trigger t10_avant_ecriture before insert or update on public.charges
  for each row execute function public.pg_avant_ecriture();

-- ── taux_change ─────────────────────────────────────────────────
create table if not exists public.taux_change (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  date timestamptz not null,
  usd_vers_cdf double precision not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists taux_change_curseur on public.taux_change (pharmacie_id, recu_le, id);
alter table public.taux_change enable row level security;
drop policy if exists taux_change_lecture on public.taux_change;
create policy taux_change_lecture on public.taux_change for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists taux_change_ajout on public.taux_change;
create policy taux_change_ajout on public.taux_change for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists taux_change_maj on public.taux_change;
create policy taux_change_maj on public.taux_change for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.taux_change;
create trigger t10_avant_ecriture before insert or update on public.taux_change
  for each row execute function public.pg_avant_ecriture();

-- ── clotures_caisse ─────────────────────────────────────────────
create table if not exists public.clotures_caisse (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  date timestamptz not null,
  utilisateur_id text,
  attendu_usd bigint not null,
  attendu_cdf bigint not null,
  compte_usd bigint not null,
  compte_cdf bigint not null,
  ecart_usd bigint not null,
  ecart_cdf bigint not null,
  commentaire text,
  debut timestamptz,
  details text,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists clotures_caisse_curseur on public.clotures_caisse (pharmacie_id, recu_le, id);
alter table public.clotures_caisse enable row level security;
drop policy if exists clotures_caisse_lecture on public.clotures_caisse;
create policy clotures_caisse_lecture on public.clotures_caisse for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists clotures_caisse_ajout on public.clotures_caisse;
create policy clotures_caisse_ajout on public.clotures_caisse for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists clotures_caisse_maj on public.clotures_caisse;
create policy clotures_caisse_maj on public.clotures_caisse for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.clotures_caisse;
create trigger t10_avant_ecriture before insert or update on public.clotures_caisse
  for each row execute function public.pg_avant_ecriture();
drop trigger if exists t20_figee on public.clotures_caisse;
create trigger t20_figee before update on public.clotures_caisse
  for each row execute function public.pg_figee();

-- ── journal_audit ───────────────────────────────────────────────
create table if not exists public.journal_audit (
  id text primary key,
  created_at timestamptz not null,
  updated_at timestamptz not null,
  deleted boolean not null,
  utilisateur_id text,
  action text not null,
  nom_table text not null,
  enregistrement_id text,
  ancienne_valeur text,
  nouvelle_valeur text,
  date timestamptz not null,
  pharmacie_id text not null references public.pharmacies (id),
  recu_le timestamptz not null default now(),
  appareil_id text
);
create index if not exists journal_audit_curseur on public.journal_audit (pharmacie_id, recu_le, id);
alter table public.journal_audit enable row level security;
drop policy if exists journal_audit_lecture on public.journal_audit;
create policy journal_audit_lecture on public.journal_audit for select to authenticated
  using (public.est_membre(pharmacie_id));
drop policy if exists journal_audit_ajout on public.journal_audit;
create policy journal_audit_ajout on public.journal_audit for insert to authenticated
  with check (public.peut_ecrire(pharmacie_id));
drop policy if exists journal_audit_maj on public.journal_audit;
create policy journal_audit_maj on public.journal_audit for update to authenticated
  using (public.peut_ecrire(pharmacie_id))
  with check (public.peut_ecrire(pharmacie_id));
-- Aucune politique DELETE : rien n'est jamais effacé.
drop trigger if exists t10_avant_ecriture on public.journal_audit;
create trigger t10_avant_ecriture before insert or update on public.journal_audit
  for each row execute function public.pg_avant_ecriture();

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
$$;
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
alter table public.licences enable row level security;
