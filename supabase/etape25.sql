-- A executer une fois dans SQL Editor
create table membres (employe_id uuid primary key references auth.users on delete cascade,
  patron_id uuid not null references auth.users on delete cascade);
create table invitations (code text primary key,
  patron_id uuid not null references auth.users on delete cascade, expire timestamptz not null);
alter table membres enable row level security;
alter table invitations enable row level security;

create function proprietaire() returns uuid language sql stable security definer set search_path = '' as $$
  select coalesce((select m.patron_id from public.membres m where m.employe_id = auth.uid()), auth.uid()) $$;
create function est_employe() returns boolean language sql stable security definer set search_path = '' as $$
  select exists (select 1 from public.membres m where m.employe_id = auth.uid()) $$;
create function acces_fin() returns timestamptz language sql stable security definer set search_path = '' as $$
  select coalesce(a.fin, u.created_at + interval '14 days') from auth.users u
  left join public.abonnements a on a.user_id = u.id where u.id = public.proprietaire() $$;

create function creer_invitation() returns text language plpgsql security definer set search_path = '' as $$
declare c text := upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));
begin
  if public.est_employe() then raise exception 'Reserve au patron'; end if;
  insert into public.invitations values (c, auth.uid(), now() + interval '1 day');
  return c;
end $$;

create function rejoindre(p_code text) returns void language plpgsql security definer set search_path = '' as $$
declare p uuid;
begin
  if exists (select 1 from public.produits x where x.user_id = auth.uid())
     or exists (select 1 from public.membres m where m.patron_id = auth.uid()) then
    raise exception 'Ce compte a deja son commerce : utilisez un compte neuf';
  end if;
  delete from public.invitations i where i.code = upper(trim(p_code)) and i.expire > now()
    and i.patron_id <> auth.uid() returning i.patron_id into p;
  if p is null then raise exception 'Code invalide ou expire'; end if;
  insert into public.membres values (auth.uid(), p);
end $$;

create function mes_employes() returns table (id uuid, email text) language sql security definer set search_path = '' as $$
  select u.id, u.email::text from public.membres m join auth.users u on u.id = m.employe_id
  where m.patron_id = auth.uid() $$;
create function retirer_employe(p_id uuid) returns void language sql security definer set search_path = '' as $$
  delete from public.membres where employe_id = p_id and patron_id = auth.uid() $$;

revoke execute on function proprietaire(), est_employe(), acces_fin(), creer_invitation(), rejoindre(text), mes_employes(), retirer_employe(uuid) from public, anon;
grant execute on function proprietaire(), est_employe(), acces_fin(), creer_invitation(), rejoindre(text), mes_employes(), retirer_employe(uuid) to authenticated;

do $$ declare t text; begin
  foreach t in array array['produits','mouvements','ventes','lignes_vente','clients','dettes','depenses'] loop
    execute format('alter table %I alter column user_id set default public.proprietaire()', t);
    execute format('alter policy "lire" on %I using (user_id = (select public.proprietaire()))', t);
    execute format('alter policy "ajouter" on %I with check (user_id = (select public.proprietaire()))', t);
  end loop;
end $$;
