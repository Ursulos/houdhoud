#!/usr/bin/env bash
set -e
[ -f lib/features/achats/achats_page.dart ] || { echo "Appliquez l etape 19, depuis le dossier houdhoud."; exit 1; }

cat > lib/core/sync/auto.dart <<'FIN_DART'
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/compte/compte_page.dart' show supabaseConfigure;
import '../database/database.dart';
import 'sync.dart';

/// Synchronise à l'ouverture, au retour dans l'app et toutes les 5 minutes.
class SyncAuto extends ConsumerStatefulWidget {
  const SyncAuto({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SyncAuto> createState() => _SyncAutoState();
}

class _SyncAutoState extends ConsumerState<SyncAuto> {
  late final AppLifecycleListener _cycle;
  late final Timer _minuteur;

  @override
  void initState() {
    super.initState();
    _cycle = AppLifecycleListener(onResume: _lancer);
    _minuteur = Timer.periodic(const Duration(minutes: 5), (_) => _lancer());
    _lancer();
  }

  Future<void> _lancer() async {
    if (!supabaseConfigure ||
        Supabase.instance.client.auth.currentUser == null) {
      return;
    }
    try {
      await synchroniser(ref.read(databaseProvider));
    } catch (e) {
      // Hors ligne : on réessaiera. La date affichée reste l'ancienne.
      debugPrint('Synchronisation reportée : $e');
    }
  }

  @override
  void dispose() {
    _cycle.dispose();
    _minuteur.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
FIN_DART

cat > lib/core/sync/sync.dart <<'FIN_DART'
import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../database/database.dart';

/// Toutes les tables ne font qu'ajouter des lignes : on fusionne sans conflit.
/// A revoir avant de permettre la modification ou la suppression.
Future<void> _synchroniser(AppDatabase db) async {
  final serveur = Supabase.instance.client;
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
          onConflict: 'user_id,id', ignoreDuplicates: nom != 'produits');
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
  await db.transaction(() async {
    for (final nom in [
      'depenses', 'dettes', 'clients', 'lignes_vente', 'ventes',
      'mouvements', 'produits',
    ]) {
      await db
          .delete(db.allTables.firstWhere((t) => t.actualTableName == nom))
          .go();
    }
  });
  final prefs = SharedPreferencesAsync();
  for (final cle in [
    'commerce_nom', 'commerce_telephone', 'commerce_adresse',
    'derniere_synchro',
  ]) {
    await prefs.remove(cle);
  }
  await Supabase.instance.client.auth.signOut();
}
FIN_DART

cat > lib/features/compte/compte_page.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
    if (Supabase.instance.client.auth.currentUser == null &&
        (!_email.text.contains('@') || _motDePasse.text.length < 6)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Saisissez un e-mail et au moins 6 caractères.')));
      return;
    }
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

  Future<void> _quitter() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text('Les données seront sauvegardées, puis effacées '
            'de ce téléphone. Internet est nécessaire.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Non')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Oui')),
        ],
      ),
    );
    if (ok == true && mounted) {
      await _faire(() => quitterCompte(ref.read(databaseProvider)),
          'Déconnecté');
    }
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
          FutureBuilder<String?>(
            future: SharedPreferencesAsync().getString('derniere_synchro'),
            builder: (context, s) {
              final d = DateTime.tryParse(s.data ?? '');
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Text(d == null
                    ? 'Jamais sauvegardé.'
                    : 'Dernière sauvegarde : ${d.day}/${d.month} à '
                        '${d.hour}h${'${d.minute}'.padLeft(2, '0')}'),
              );
            },
          ),
          TextButton(
            onPressed: _enCours ? null : _quitter,
            child: const Text('Se déconnecter'),
          ),
        ],
      ]),
    );
  }
}
FIN_DART

cat > lib/main.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/langue.dart';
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
            colorSchemeSeed: const Color(0xFF0F6B55),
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
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: enMalgache,
        builder: (context, _, __) {
          final menus = [
            (Icons.point_of_sale, tr('Vente')),
            (Icons.inventory_2, tr('Stock')),
            (Icons.people, tr('Clients')),
            (Icons.bar_chart, tr('Rapports')),
            (Icons.menu, tr('Plus')),
          ];
          final large = MediaQuery.sizeOf(context).width >= 720;
          // Pas de const : les textes doivent suivre la langue.
          final pages = IndexedStack(key: _contenu, index: _page, children: [
            VentesPage(),
            ProduitsPage(),
            ClientsPage(),
            RapportsPage(),
            PlusPage(),
          ]);
          return Scaffold(
            body: large
                ? Row(children: [
                    SafeArea(
                      child: NavigationRail(
                        selectedIndex: _page,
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
                    selectedIndex: _page,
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
FIN_DART
flutter analyze || true
echo "Etape 20 appliquee."
