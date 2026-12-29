#!/usr/bin/env bash
set -e
[ -f lib/core/logo.dart ] && [ -f admin/index.html ] || { echo "Appliquez les etapes 22 a 24, depuis le dossier houdhoud."; exit 1; }
mkdir -p lib/features/equipe supabase

cat > supabase/etape25.sql <<'FIN_FICHIER'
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
FIN_FICHIER

cat > lib/core/role.dart <<'FIN_FICHIER'
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

final estEmploye = ValueNotifier<bool>(false);

Future<void> chargerRole() async => estEmploye.value =
    await SharedPreferencesAsync().getBool('employe') ?? false;

Future<void> fixerRole(bool employe) async {
  estEmploye.value = employe;
  await SharedPreferencesAsync().setBool('employe', employe);
}
FIN_FICHIER

cat > lib/features/equipe/equipe_page.dart <<'FIN_FICHIER'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/database/database.dart';
import '../../core/sync/sync.dart';
import '../compte/compte_page.dart' show supabaseConfigure;

class EquipePage extends ConsumerStatefulWidget {
  const EquipePage({super.key});

  @override
  ConsumerState<EquipePage> createState() => _EquipePageState();
}

class _EquipePageState extends ConsumerState<EquipePage> {
  String _code = '';
  String _info = '';
  List<dynamic> _employes = [];

  @override
  void initState() {
    super.initState();
    _faire(() async {});
  }

  Future<void> _faire(Future<void> Function() action) async {
    if (!supabaseConfigure ||
        Supabase.instance.client.auth.currentUser == null) {
      _info = 'Connectez-vous d’abord dans Compte.';
      return;
    }
    try {
      await action();
      final liste = await Supabase.instance.client.rpc('mes_employes');
      _employes = liste as List<dynamic>;
    } catch (e) {
      _info = 'Échec : $e';
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final sb = supabaseConfigure ? Supabase.instance.client : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Équipe')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(_info),
        FilledButton(
          onPressed: () => _faire(() async {
            final code = await sb!.rpc('creer_invitation');
            _info = 'Code pour votre employé (24 h) : $code';
          }),
          child: const Text('Inviter un employé'),
        ),
        for (final e in _employes)
          ListTile(
            title: Text('${e['email']}'),
            trailing: TextButton(
              onPressed: () => _faire(() async {
                await sb!.rpc('retirer_employe', params: {'p_id': e['id']});
              }),
              child: const Text('Retirer'),
            ),
          ),
        const Divider(height: 40),
        const Text('Vous êtes employé ? Entrez le code du patron.'),
        const SizedBox(height: 8),
        TextField(onChanged: (t) => _code = t.trim()),
        TextButton(
          onPressed: () => _faire(() async {
            final db = ref.read(databaseProvider);
            if ((await db.select(db.produits).get()).isNotEmpty) {
              _info = 'Ce téléphone contient déjà un stock.';
              return;
            }
            await sb!.rpc('rejoindre', params: {'p_code': _code});
            await synchroniser(db);
            _info = 'Vous avez rejoint le commerce.';
          }),
          child: const Text('Rejoindre'),
        ),
      ]),
    );
  }
}
FIN_FICHIER

cat > lib/core/sync/sync.dart <<'FIN_FICHIER'
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../database/database.dart';
import '../role.dart';

/// Toutes les tables ne font qu'ajouter des lignes : on fusionne sans conflit.
/// A revoir avant de permettre la modification ou la suppression.
Future<void> _synchroniser(AppDatabase db) async {
  final serveur = Supabase.instance.client;
  final employe = await serveur.rpc('est_employe') as bool;
  if (estEmploye.value && !employe) {
    // Retiré de l'équipe : les données du patron quittent ce téléphone.
    await viderTelephone(db);
    await fixerRole(false);
    return;
  }
  await fixerRole(employe);
  const noms = [
    'produits', 'mouvements', 'ventes', 'lignes_vente', 'clients', 'dettes', 'depenses',
  ];
  for (final nom in noms) {
    final table = db.allTables.firstWhere((t) => t.actualTableName == nom);

    Future<void> envoyer() async {
    final locales = await db.customSelect('SELECT * FROM $nom').get();
    for (var i = 0; i < locales.length; i += 500) {
      await serveur.from(nom).upsert(
          [for (final l in locales.skip(i).take(500)) l.data],
          onConflict: 'user_id,id', ignoreDuplicates: nom != 'produits' || employe);
    }
    }

    // Les produits peuvent changer : on reçoit d'abord, le plus récent gagne.
    if (nom != 'produits') await envoyer();

    // Réception, par pages
    var debut = 0;
    while (true) {
      final page =
          await serveur.from(nom).select().order('id').range(debut, debut + 499);
      if (page.isEmpty) break;
      await db.transaction(() async {
        for (final ligne in page) {
          final l = {...ligne}..remove('user_id');
          final suite = nom == 'produits'
              ? ' ON CONFLICT(id) DO UPDATE SET '
                  '${l.keys.map((k) => '$k=excluded.$k').join(',')} '
                  'WHERE excluded.maj > produits.maj'
              : ' ON CONFLICT DO NOTHING';
          await db.customInsert(
            'INSERT INTO $nom (${l.keys.join(',')}) '
            'VALUES (${List.filled(l.length, '?').join(',')})$suite',
            variables: [for (final v in l.values) Variable<Object>(v as Object)],
            updates: {table},
          );
        }
      });
      debut += page.length;
    }
    if (nom == 'produits') await envoyer();
  }
}

Future<void>? _enCours;

/// Une seule synchronisation à la fois.
Future<void> synchroniser(AppDatabase db) =>
    _enCours ??= _synchroniser(db).then((_) async {
      await SharedPreferencesAsync()
          .setString('derniere_synchro', DateTime.now().toIso8601String());
    }).whenComplete(() => _enCours = null);

/// Envoie tout, puis efface ce téléphone. Rien n'est effacé si l'envoi échoue.
Future<void> quitterCompte(AppDatabase db) async {
  await synchroniser(db);
  await synchroniser(db);
  await viderTelephone(db);
  await fixerRole(false);
  final prefs = SharedPreferencesAsync();
  for (final cle in [
    'commerce_nom', 'commerce_telephone', 'commerce_adresse',
    'derniere_synchro',
  ]) {
    await prefs.remove(cle);
  }
  await Supabase.instance.client.auth.signOut();
}

Future<void> viderTelephone(AppDatabase db) => db.transaction(() async {
      for (final nom in [
        'depenses', 'dettes', 'clients', 'lignes_vente', 'ventes',
        'mouvements', 'produits',
      ]) {
        await db
            .delete(db.allTables.firstWhere((t) => t.actualTableName == nom))
            .go();
      }
    });
FIN_FICHIER

cat > lib/main.dart <<'FIN_FICHIER'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/langue.dart';
import 'core/logo.dart';
import 'core/role.dart';
import 'core/sync/auto.dart';
import 'features/clients/clients_page.dart';
import 'features/compte/compte_page.dart';
import 'features/plus/plus_page.dart';
import 'features/produits/produits_page.dart';
import 'features/rapports/rapports_page.dart';
import 'features/ventes/ventes_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseConfigure) {
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseCle);
  }
  await chargerLangue();
  await chargerRole();
  runApp(const ProviderScope(child: HoudhoudApp()));
}

class HoudhoudApp extends StatelessWidget {
  const HoudhoudApp({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: enMalgache,
        builder: (context, mg, _) => MaterialApp(
          title: 'Houdhoud',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorSchemeSeed: violet,
            scaffoldBackgroundColor: const Color(0xFFF6EEFC),
            appBarTheme: const AppBarTheme(
                backgroundColor: encre, foregroundColor: Colors.white),
            inputDecorationTheme:
                const InputDecorationTheme(border: OutlineInputBorder()),
            filledButtonTheme: FilledButtonThemeData(
                style: FilledButton.styleFrom(minimumSize: const Size(64, 52))),
          ),
          home: const SyncAuto(child: Accueil()),
        ),
      );
}

class Accueil extends StatefulWidget {
  const Accueil({super.key});

  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {
  final _contenu = GlobalKey();
  int _page = 0;

  void _aller(int i) => setState(() => _page = i);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([enMalgache, estEmploye]),
        builder: (context, _) {
          final tousMenus = [
            (Icons.point_of_sale, tr('Vente')),
            (Icons.inventory_2, tr('Stock')),
            (Icons.people, tr('Clients')),
            (Icons.bar_chart, tr('Rapports')),
            (Icons.menu, tr('Plus')),
          ];
          final visibles = estEmploye.value ? [0, 2, 4] : [0, 1, 2, 3, 4];
          final menus = [for (final i in visibles) tousMenus[i]];
          final index = _page.clamp(0, visibles.length - 1);
          final large = MediaQuery.sizeOf(context).width >= 720;
          // Pas de const : les textes doivent suivre la langue.
          final tousEcrans = <Widget>[
            VentesPage(),
            ProduitsPage(),
            ClientsPage(),
            RapportsPage(),
            PlusPage(),
          ];
          final pages = IndexedStack(
              key: _contenu,
              index: index,
              children: [for (final i in visibles) tousEcrans[i]]);
          return Scaffold(
            body: large
                ? Row(children: [
                    SafeArea(
                      child: NavigationRail(
                        selectedIndex: index,
                        onDestinationSelected: _aller,
                        labelType: NavigationRailLabelType.all,
                        destinations: [
                          for (final (icone, nom) in menus)
                            NavigationRailDestination(
                                icon: Icon(icone), label: Text(nom)),
                        ],
                      ),
                    ),
                    Expanded(child: pages),
                  ])
                : pages,
            bottomNavigationBar: large
                ? null
                : NavigationBar(
                    selectedIndex: index,
                    onDestinationSelected: _aller,
                    destinations: [
                      for (final (icone, nom) in menus)
                        NavigationDestination(icon: Icon(icone), label: nom),
                    ],
                  ),
          );
        },
      );
}
FIN_FICHIER

cat > lib/features/plus/plus_page.dart <<'FIN_FICHIER'
import 'package:flutter/material.dart';

import '../../core/langue.dart';
import '../../core/logo.dart';
import '../../core/role.dart';
import '../equipe/equipe_page.dart';
import '../abonnement/abonnement.dart';
import '../achats/achats_page.dart';
import '../caisse/caisse_page.dart';
import '../compte/compte_page.dart';
import '../historique/historique_page.dart';
import '../reglages/reglages_page.dart';

class PlusPage extends StatelessWidget {
  const PlusPage({super.key});

  @override
  Widget build(BuildContext context) {
    Widget entree(IconData icone, String titre, Widget page) => ListTile(
          leading: Icon(icone),
          title: Text(titre),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
              context, MaterialPageRoute<void>(builder: (_) => page)),
        );
    return Scaffold(
      appBar: AppBar(title: Text(tr('Plus'))),
      body: ListView(children: [
        Container(
          color: encre,
          padding: const EdgeInsets.all(24),
          child: const Column(children: [
            Logo(taille: 140),
            Text('houdhoud',
                style: TextStyle(color: Colors.white, fontSize: 28)),
          ]),
        ),
        if (!estEmploye.value)
        entree(Icons.shopping_cart, 'À racheter', const AchatsPage()),
        if (!estEmploye.value)
        entree(Icons.history, 'Historique des ventes', const HistoriquePage()),
        if (!estEmploye.value)
        entree(Icons.savings, 'Caisse du jour', const CaissePage()),
        entree(Icons.group, 'Équipe', const EquipePage()),
        entree(Icons.storefront, 'Mon commerce', const ReglagesPage()),
        entree(Icons.sync, 'Compte et synchronisation', const ComptePage()),
        if (!estEmploye.value)
        entree(Icons.workspace_premium, 'Abonnement', const AbonnementPage()),
        const ListTile(
          leading: Icon(Icons.language),
          title: Text('Malagasy / Français'),
          onTap: changerLangue,
        ),
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text('powered by Parallelium', textAlign: TextAlign.center),
        ),
      ]),
    );
  }
}
FIN_FICHIER

cat > lib/features/abonnement/abonnement.dart <<'FIN_FICHIER'
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/role.dart';
import '../compte/compte_page.dart' show supabaseConfigure;

const essai = Duration(days: 14);

/// Fin de l'accès. Le serveur n'est consulté que si [actualiser] est vrai.
Future<DateTime> finAcces({bool actualiser = false}) async {
  final prefs = SharedPreferencesAsync();
  var debut = DateTime.tryParse(await prefs.getString('essai_debut') ?? '');
  if (debut == null) {
    debut = DateTime.now();
    await prefs.setString('essai_debut', debut.toIso8601String());
  }
  final user =
      supabaseConfigure ? Supabase.instance.client.auth.currentUser : null;
  if (user == null) return debut.add(essai);

  final cle = 'abo_fin_${user.id}';
  var paye = DateTime.tryParse(await prefs.getString(cle) ?? '');
  if (actualiser) {
    try {
      final fin = await Supabase.instance.client
          .rpc('acces_fin')
          .timeout(const Duration(seconds: 8));
      paye = DateTime.tryParse('$fin');
      await prefs.setString(cle, paye?.toIso8601String() ?? '');
    } catch (_) {
      // Hors ligne : on garde la dernière date connue.
    }
  }
  if (estEmploye.value && paye != null) return paye;
  final finEssai = DateTime.parse(user.createdAt).add(essai);
  return paye != null && paye.isAfter(finEssai) ? paye : finEssai;
}

Future<bool> accesValide() async {
  if ((await finAcces()).isAfter(DateTime.now())) return true;
  return (await finAcces(actualiser: true)).isAfter(DateTime.now());
}

class AbonnementPage extends StatefulWidget {
  const AbonnementPage({super.key});

  @override
  State<AbonnementPage> createState() => _AbonnementPageState();
}

class _AbonnementPageState extends State<AbonnementPage> {
  late Future<DateTime> _fin = finAcces(actualiser: true);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Abonnement')),
        body: Center(
          child: FutureBuilder<DateTime>(
            future: _fin,
            builder: (context, s) {
              final fin = s.data?.toLocal();
              if (fin == null) return const CircularProgressIndicator();
              final date = '${fin.day}/${fin.month}/${fin.year}';
              return Column(mainAxisSize: MainAxisSize.min, children: [
                Text(fin.isAfter(DateTime.now())
                    ? 'Accès actif jusqu’au $date'
                    : 'Accès expiré depuis le $date'),
                TextButton(
                  onPressed: () => setState(() {
                    _fin = finAcces(actualiser: true);
                  }),
                  child: const Text('Actualiser'),
                ),
              ]);
            },
          ),
        ),
      );
}
FIN_FICHIER
flutter analyze || true
echo "Etape 25 appliquee. Executez supabase/etape25.sql dans Supabase."
