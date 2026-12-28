-- A executer une fois dans SQL Editor
create table depenses (
  user_id uuid not null default auth.uid() references auth.users,
  id text not null,
  motif text not null,
  montant bigint not null,
  date bigint not null,
  primary key (user_id, id)
);
alter table depenses enable row level security;
grant select, insert on depenses to authenticated;
create policy "lire" on depenses for select to authenticated using ((select auth.uid()) = user_id);
create policy "ajouter" on depenses for insert to authenticated with check ((select auth.uid()) = user_id);
