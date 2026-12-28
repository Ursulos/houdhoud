-- A executer une fois dans SQL Editor
create table abonnements (
  user_id uuid primary key references auth.users on delete cascade,
  fin timestamptz not null
);
alter table abonnements enable row level security;
grant select on abonnements to authenticated;
create policy "lire" on abonnements for select to authenticated
  using ((select auth.uid()) = user_id);

-- Pour activer 1 mois apres un paiement (changez l'e-mail) :
-- insert into abonnements (user_id, fin)
--   select id, now() + interval '1 month' from auth.users
--   where email = 'client@exemple.com'
-- on conflict (user_id) do update
--   set fin = greatest(abonnements.fin, now()) + interval '1 month';
