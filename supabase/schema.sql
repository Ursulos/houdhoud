-- A executer une fois dans Supabase : SQL Editor
create table produits (
  user_id uuid not null default auth.uid() references auth.users,
  id text not null,
  nom text not null,
  prix_achat bigint not null,
  prix_vente bigint not null,
  seuil bigint not null,
  primary key (user_id, id)
);
alter table produits enable row level security;
grant select, insert on produits to authenticated;
create policy "lire" on produits for select to authenticated using ((select auth.uid()) = user_id);
create policy "ajouter" on produits for insert to authenticated with check ((select auth.uid()) = user_id);
create table mouvements (
  user_id uuid not null default auth.uid() references auth.users,
  id text not null,
  produit_id text not null,
  quantite bigint not null,
  date bigint not null,
  primary key (user_id, id)
);
alter table mouvements enable row level security;
grant select, insert on mouvements to authenticated;
create policy "lire" on mouvements for select to authenticated using ((select auth.uid()) = user_id);
create policy "ajouter" on mouvements for insert to authenticated with check ((select auth.uid()) = user_id);
create table ventes (
  user_id uuid not null default auth.uid() references auth.users,
  id text not null,
  total bigint not null,
  paiement text not null,
  date bigint not null,
  primary key (user_id, id)
);
alter table ventes enable row level security;
grant select, insert on ventes to authenticated;
create policy "lire" on ventes for select to authenticated using ((select auth.uid()) = user_id);
create policy "ajouter" on ventes for insert to authenticated with check ((select auth.uid()) = user_id);
create table lignes_vente (
  user_id uuid not null default auth.uid() references auth.users,
  id text not null,
  vente_id text not null,
  produit_id text not null,
  quantite bigint not null,
  prix_vente bigint not null,
  prix_achat bigint not null,
  primary key (user_id, id)
);
alter table lignes_vente enable row level security;
grant select, insert on lignes_vente to authenticated;
create policy "lire" on lignes_vente for select to authenticated using ((select auth.uid()) = user_id);
create policy "ajouter" on lignes_vente for insert to authenticated with check ((select auth.uid()) = user_id);
create table clients (
  user_id uuid not null default auth.uid() references auth.users,
  id text not null,
  nom text not null,
  telephone text not null,
  primary key (user_id, id)
);
alter table clients enable row level security;
grant select, insert on clients to authenticated;
create policy "lire" on clients for select to authenticated using ((select auth.uid()) = user_id);
create policy "ajouter" on clients for insert to authenticated with check ((select auth.uid()) = user_id);
create table dettes (
  user_id uuid not null default auth.uid() references auth.users,
  id text not null,
  client_id text not null,
  montant bigint not null,
  date bigint not null,
  primary key (user_id, id)
);
alter table dettes enable row level security;
grant select, insert on dettes to authenticated;
create policy "lire" on dettes for select to authenticated using ((select auth.uid()) = user_id);
create policy "ajouter" on dettes for insert to authenticated with check ((select auth.uid()) = user_id);
