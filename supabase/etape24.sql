-- A executer une fois dans SQL Editor
create table admins (user_id uuid primary key references auth.users on delete cascade);
create table paiements (
  id bigint generated always as identity primary key,
  user_id uuid not null references auth.users,
  montant bigint not null check (montant > 0),
  reference text not null unique,
  mois int not null check (mois between 1 and 12),
  date timestamptz not null default now()
);
-- Aucune politique : ces tables ne sont accessibles que par les fonctions ci-dessous.
alter table admins enable row level security;
alter table paiements enable row level security;

create function verifier_admin() returns void language plpgsql security definer set search_path = '' as $$
begin
  if not exists (select 1 from public.admins a where a.user_id = auth.uid()) then
    raise exception 'Acces refuse';
  end if;
end $$;

create function admin_clients() returns table (id uuid, email text, fin timestamptz, paye boolean)
language plpgsql security definer set search_path = '' as $$
begin
  perform public.verifier_admin();
  return query select u.id, u.email::text,
    coalesce(a.fin, u.created_at + interval '14 days'), a.fin is not null
  from auth.users u left join public.abonnements a on a.user_id = u.id
  where not exists (select 1 from public.admins x where x.user_id = u.id)
  order by 3;
end $$;

create function admin_activer(p_client uuid, p_mois int, p_montant bigint, p_reference text)
returns void language plpgsql security definer set search_path = '' as $$
begin
  perform public.verifier_admin();
  insert into public.paiements (user_id, montant, reference, mois)
    values (p_client, p_montant, upper(trim(p_reference)), p_mois);
  insert into public.abonnements as a (user_id, fin)
    select u.id, greatest(u.created_at + interval '14 days', now()) + make_interval(months => p_mois)
    from auth.users u where u.id = p_client
  on conflict (user_id) do update
    set fin = greatest(a.fin, now()) + make_interval(months => p_mois);
end $$;

create function admin_paiements() returns table (date timestamptz, email text, montant bigint, mois int, reference text)
language plpgsql security definer set search_path = '' as $$
begin
  perform public.verifier_admin();
  return query select p.date, u.email::text, p.montant, p.mois, p.reference
  from public.paiements p join auth.users u on u.id = p.user_id
  order by p.date desc limit 100;
end $$;

revoke execute on function verifier_admin(), admin_clients(), admin_activer(uuid,int,bigint,text), admin_paiements() from public, anon;
grant execute on function admin_clients(), admin_activer(uuid,int,bigint,text), admin_paiements() to authenticated;

-- Puis, avec l'e-mail de VOTRE compte administrateur :
-- insert into admins select id from auth.users where email = 'vous@exemple.com';
