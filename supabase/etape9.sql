-- A executer une fois dans SQL Editor
alter table produits add column maj bigint not null default 0;
grant update on produits to authenticated;
create policy "modifier" on produits for update to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
