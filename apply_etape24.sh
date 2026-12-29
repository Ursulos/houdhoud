#!/usr/bin/env bash
set -e
[ -f supabase.json ] || { echo "Lancez ce script depuis le dossier houdhoud."; exit 1; }
mkdir -p admin supabase
cat > supabase/etape24.sql <<'FIN_FICHIER'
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
FIN_FICHIER
cat > admin/index.html <<'FIN_FICHIER'
<!doctype html>
<html lang="fr">
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Houdhoud Admin</title>
<style>
body{font:16px system-ui;margin:0;background:#F6EEFC;color:#2B0A38}
header{background:#2B0A38;color:#fff;padding:16px}
main{max-width:900px;margin:auto;padding:16px}
input,button{font:inherit;padding:10px;border-radius:10px;border:1px solid #6C2296;margin:4px 0}
button{background:#6C2296;color:#fff;cursor:pointer}
.t{overflow-x:auto}
table{width:100%;border-collapse:collapse;background:#fff}
td,th{padding:10px;text-align:left;border-bottom:1px solid #eee}
</style>
<header><b>Houdhoud Admin</b> · powered by Parallelium</header>
<main>
<form id="login">
  <input id="email" type="email" placeholder="E-mail" required>
  <input id="mdp" type="password" placeholder="Mot de passe" required>
  <button>Se connecter</button>
</form>
<p id="msg" role="status"></p>
<section id="app" hidden>
  <button id="sortir">Se déconnecter</button>
  <h2>Clients</h2>
  <input id="q" placeholder="Chercher un e-mail">
  <div class="t"><table id="clients"></table></div>
  <h2>Derniers paiements</h2>
  <div class="t"><table id="paiements"></table></div>
</section>
</main>
<script src="https://cdn.jsdelivr.net/npm/@supabase/supabase-js@2.45.4/dist/umd/supabase.js"></script>
<script src="config.js"></script>
<script>
const sb = supabase.createClient(SUPABASE_URL, SUPABASE_KEY);
const $ = id => document.getElementById(id);
const jour = d => new Date(d).toLocaleDateString('fr-FR');
let clients = [];

// textContent uniquement : un e-mail ne doit jamais etre lu comme du HTML.
function ligne(table, valeurs, bouton) {
  const tr = $(table).insertRow();
  for (const v of valeurs) tr.insertCell().textContent = v;
  if (bouton) tr.insertCell().append(bouton);
}

function afficher() {
  $('clients').replaceChildren();
  ligne('clients', ['E-mail', 'Statut', 'Fin', '']);
  for (const c of clients.filter(c => c.email.includes($('q').value.toLowerCase()))) {
    const reste = (new Date(c.fin) - Date.now()) / 864e5;
    const statut = reste < 0 ? 'Expiré' : reste < 5 ? 'À relancer' : c.paye ? 'Actif' : 'Essai';
    const b = document.createElement('button');
    b.textContent = 'Paiement reçu';
    b.onclick = () => activer(c);
    ligne('clients', [c.email, statut, jour(c.fin)], b);
  }
}

async function activer(c) {
  const mois = Number(prompt('Nombre de mois (1 à 12)', '1'));
  const montant = Number(prompt('Montant reçu en ariary'));
  const reference = (prompt('Référence Mobile Money') || '').trim();
  if (!Number.isInteger(mois) || mois < 1 || mois > 12 || !Number.isInteger(montant) || montant <= 0 || !reference)
    return void ($('msg').textContent = 'Saisie incomplète, rien n’a été enregistré.');
  if (!confirm(`${c.email}\n${mois} mois, ${montant} Ar, réf. ${reference}\nConfirmer ?`)) return;
  const { error } = await sb.rpc('admin_activer',
    { p_client: c.id, p_mois: mois, p_montant: montant, p_reference: reference });
  await charger();
  $('msg').textContent = error ? 'Échec : ' + error.message : 'Abonnement activé.';
}

async function charger() {
  const [a, b] = await Promise.all([sb.rpc('admin_clients'), sb.rpc('admin_paiements')]);
  const error = a.error || b.error;
  $('msg').textContent = error ? error.message : '';
  $('app').hidden = !!error;
  $('login').hidden = !error;
  if (error) return;
  clients = a.data;
  afficher();
  $('paiements').replaceChildren();
  ligne('paiements', ['Date', 'E-mail', 'Montant', 'Mois', 'Référence']);
  for (const p of b.data) ligne('paiements', [jour(p.date), p.email, p.montant + ' Ar', p.mois, p.reference]);
}

$('login').onsubmit = async e => {
  e.preventDefault();
  const { error } = await sb.auth.signInWithPassword({ email: $('email').value, password: $('mdp').value });
  if (error) $('msg').textContent = error.message; else charger();
};
$('sortir').onclick = async () => { await sb.auth.signOut(); location.reload(); };
$('q').oninput = afficher;
sb.auth.getSession().then(({ data }) => data.session && charger());
</script>
FIN_FICHIER
lire() { sed -n "s/.*\"$1\"[^\"]*\"\([^\"]*\)\".*/\1/p" supabase.json; }
URL=$(lire SUPABASE_URL); CLE=$(lire SUPABASE_KEY)
[[ "$CLE" == sb_publishable_* || "$CLE" == eyJ* ]] && [ -n "$URL" ] || { echo "supabase.json incomplet, ou cle secrete."; exit 1; }
printf "const SUPABASE_URL='%s';\nconst SUPABASE_KEY='%s';\n" "$URL" "$CLE" > admin/config.js
echo "Page creee : admin/index.html"
