#!/usr/bin/env bash
set -e
[ -f lib/features/rapports/rapports_page.dart ] || { echo "Appliquez l etape 5, depuis le dossier houdhoud."; exit 1; }
mkdir -p lib/core/sync lib/features/compte supabase

cat > supabase/schema.sql <<'FIN_FICHIER'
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
FIN_FICHIER

cat > lib/core/sync/sync.dart <<'FIN_FICHIER'
import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../database/database.dart';

/// Toutes les tables ne font qu'ajouter des lignes : on fusionne sans conflit.
/// A revoir avant de permettre la modification ou la suppression.
Future<void> synchroniser(AppDatabase db) async {
  final serveur = Supabase.instance.client;
  const noms = [
    'produits', 'mouvements', 'ventes', 'lignes_vente', 'clients', 'dettes',
  ];
  for (final nom in noms) {
    final table = db.allTables.firstWhere((t) => t.actualTableName == nom);

    // Envoi
    final locales = await db.customSelect('SELECT * FROM $nom').get();
    for (var i = 0; i < locales.length; i += 500) {
      await serveur.from(nom).upsert(
          [for (final l in locales.skip(i).take(500)) l.data],
          onConflict: 'user_id,id', ignoreDuplicates: true);
    }

    // Réception, par pages
    var debut = 0;
    while (true) {
      final page =
          await serveur.from(nom).select().order('id').range(debut, debut + 499);
      if (page.isEmpty) break;
      await db.transaction(() async {
        for (final ligne in page) {
          final l = {...ligne}..remove('user_id');
          await db.customInsert(
            'INSERT OR IGNORE INTO $nom (${l.keys.join(',')}) '
            'VALUES (${List.filled(l.length, '?').join(',')})',
            variables: [for (final v in l.values) Variable<Object>(v as Object)],
            updates: {table},
          );
        }
      });
      debut += page.length;
    }
  }
}
FIN_FICHIER

cat > lib/features/compte/compte_page.dart <<'FIN_FICHIER'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/database/database.dart';
import '../../core/sync/sync.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseCle = String.fromEnvironment('SUPABASE_KEY');
const supabaseConfigure = supabaseUrl != '' && supabaseCle != '';

class ComptePage extends ConsumerStatefulWidget {
  const ComptePage({super.key});

  @override
  ConsumerState<ComptePage> createState() => _ComptePageState();
}

class _ComptePageState extends ConsumerState<ComptePage> {
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  bool _enCours = false;

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _faire(Future<void> Function() action, String succes) async {
    setState(() => _enCours = true);
    var message = succes;
    try {
      await action();
    } catch (e) {
      message = 'Echec : $e';
    }
    if (!mounted) return;
    setState(() => _enCours = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    if (!supabaseConfigure) {
      return const Scaffold(
          body: Center(child: Text('Supabase n’est pas configuré.')));
    }
    final auth = Supabase.instance.client.auth;
    final utilisateur = auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Compte')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (utilisateur == null) ...[
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'E-mail'),
          ),
          TextField(
            controller: _motDePasse,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Mot de passe'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _enCours
                ? null
                : () => _faire(
                    () => auth.signInWithPassword(
                        email: _email.text.trim(), password: _motDePasse.text),
                    'Connecté'),
            child: const Text('Se connecter'),
          ),
          TextButton(
            onPressed: _enCours
                ? null
                : () => _faire(
                    () => auth.signUp(
                        email: _email.text.trim(), password: _motDePasse.text),
                    'Compte créé'),
            child: const Text('Créer un compte'),
          ),
        ] else ...[
          Text('Connecté : ${utilisateur.email}'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _enCours
                ? null
                : () => _faire(
                    () => synchroniser(ref.read(databaseProvider)),
                    'Synchronisation terminée'),
            child: Text(_enCours ? 'Patientez…' : 'Synchroniser'),
          ),
        ],
      ]),
    );
  }
}
FIN_FICHIER

cat > lib/main.dart <<'FIN_FICHIER'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'features/clients/clients_page.dart';
import 'features/compte/compte_page.dart';
import 'features/produits/produits_page.dart';
import 'features/rapports/rapports_page.dart';
import 'features/ventes/ventes_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseConfigure) {
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseCle);
  }
  runApp(const ProviderScope(child: HoudhoudApp()));
}

class HoudhoudApp extends StatelessWidget {
  const HoudhoudApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Houdhoud',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: const Color(0xFF0F6B55)),
        home: const Accueil(),
      );
}

class Accueil extends StatefulWidget {
  const Accueil({super.key});

  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {
  int _page = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: IndexedStack(
            index: _page, children: const [
          VentesPage(),
          ProduitsPage(),
          ClientsPage(),
          RapportsPage(),
          ComptePage(),
        ]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _page,
          onDestinationSelected: (i) => setState(() => _page = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.point_of_sale), label: 'Vente'),
            NavigationDestination(icon: Icon(Icons.inventory_2), label: 'Stock'),
            NavigationDestination(icon: Icon(Icons.people), label: 'Clients'),
            NavigationDestination(
                icon: Icon(Icons.bar_chart), label: 'Rapports'),
            NavigationDestination(icon: Icon(Icons.person), label: 'Compte'),
          ],
        ),
      );
}
FIN_FICHIER

[ -f supabase.json ] || printf '{\n  "SUPABASE_URL": "",\n  "SUPABASE_KEY": ""\n}\n' > supabase.json
grep -qx 'supabase.json' .gitignore 2>/dev/null || printf '\nsupabase.json\n' >> .gitignore
M=android/app/src/main/AndroidManifest.xml
grep -q 'android.permission.INTERNET' $M || sed -i 's|<application|<uses-permission android:name="android.permission.INTERNET"/>\n    <application|' $M
flutter pub add supabase_flutter
echo "Etape 6 appliquee. Remplissez supabase.json, puis :"
echo "flutter run -d R8YL40EAXGX --dart-define-from-file=supabase.json"
