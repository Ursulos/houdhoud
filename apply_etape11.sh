#!/usr/bin/env bash
set -e
[ -f lib/features/caisse/caisse_page.dart ] || { echo "Appliquez l etape 10, depuis le dossier houdhoud."; exit 1; }
mkdir -p lib/core

cat > lib/core/langue.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final enMalgache = ValueNotifier<bool>(false);

Future<void> chargerLangue() async =>
    enMalgache.value = await SharedPreferencesAsync().getBool('mg') ?? false;

Future<void> changerLangue() async {
  enMalgache.value = !enMalgache.value;
  await SharedPreferencesAsync().setBool('mg', enMalgache.value);
}

const _mg = {
  'Vente': 'Varotra',
  'Stock': 'Tahiry',
  'Clients': 'Mpanjifa',
  'Rapports': 'Tatitra',
  'Compte': 'Kaonty',
  'Nouvelle vente': 'Varotra vaovao',
  'Chercher un produit': 'Hikaroka entana',
  'Total': 'Totaliny',
  'stock': 'tahiry',
  'Espèces': 'Lelavola',
  'Vendre à crédit': 'Amidy trosa',
  'Vente enregistrée': 'Voatahiry ny varotra',
  'Reçu': 'Rosia',
  'Retirer': 'Esorina',
  'Ajouter': 'Ampiana',
  'Crédit pour quel client ?': 'Trosan’iza?',
  'doit': 'trosa',
  'Ajoutez d’abord un client dans l’onglet Clients.':
      'Ampidiro ao amin’ny Mpanjifa aloha ny mpanjifa.',
};

/// Sans traduction connue, le texte français est gardé.
String tr(String fr) => enMalgache.value ? _mg[fr] ?? fr : fr;
FIN_DART

cat > lib/main.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/langue.dart';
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
        theme: ThemeData(colorSchemeSeed: const Color(0xFF0F6B55)),
        home: Accueil(key: ValueKey(mg)),
      ));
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
          destinations: [
            NavigationDestination(
                icon: Icon(Icons.point_of_sale), label: tr('Vente')),
            NavigationDestination(icon: Icon(Icons.inventory_2), label: tr('Stock')),
            NavigationDestination(icon: Icon(Icons.people), label: tr('Clients')),
            NavigationDestination(
                icon: Icon(Icons.bar_chart), label: tr('Rapports')),
            NavigationDestination(icon: Icon(Icons.person), label: tr('Compte')),
          ],
        ),
      );
}
FIN_DART

cat > lib/features/ventes/ventes_page.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/langue.dart';
import '../abonnement/abonnement.dart';
import '../factures/recu.dart';
import '../historique/historique_page.dart';
import '../reglages/reglages_page.dart';

class VentesPage extends ConsumerStatefulWidget {
  const VentesPage({super.key});

  @override
  ConsumerState<VentesPage> createState() => _VentesPageState();
}

class _VentesPageState extends ConsumerState<VentesPage> {
  final _panier = <String, int>{};
  bool _enCours = false;
  String _recherche = '';

  void _changer(String id, int delta) => setState(() {
        final n = (_panier[id] ?? 0) + delta;
        n > 0 ? _panier[id] = n : _panier.remove(id);
      });

  Future<void> _encaisser(String paiement, {String? clientId}) async {
    setState(() => _enCours = true);
    if (!await accesValide()) {
      if (!mounted) return;
      setState(() => _enCours = false);
      await Navigator.push(context,
          MaterialPageRoute<void>(builder: (_) => const AbonnementPage()));
      return;
    }
    if (!mounted) return;
    var message = tr('Vente enregistrée');
    // Copie du panier pour le reçu, avant de le vider.
    final articles = <Article>[
      for (final (:produit, stock: _) in ref.read(stockProvider).value ?? <LigneStock>[])
        if (_panier.containsKey(produit.id))
          (
            nom: produit.nom,
            quantite: _panier[produit.id]!,
            prix: produit.prixVente,
          ),
    ];
    SnackBarAction? action;
    try {
      await ref.read(databaseProvider).encaisser({..._panier}, paiement, clientId: clientId);
      _panier.clear();
      final date = DateTime.now();
      action = SnackBarAction(
          label: tr('Reçu'),
          onPressed: () => partagerRecu(articles, paiement, date));
    } on StateError catch (e) {
      message = e.message;
    }
    if (!mounted) return;
    setState(() => _enCours = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(
            content: Text(message), action: action, showCloseIcon: true));
  }

  Future<void> _aCredit() async {
    final clients = ref.read(clientsProvider).value ?? <LigneClient>[];
    if (clients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr('Ajoutez d’abord un client dans l’onglet Clients.'))));
      return;
    }
    final id = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(tr('Crédit pour quel client ?')),
        children: [
          for (final (:client, :dette) in clients)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, client.id),
              child: Text('${client.nom} (${tr('doit')} $dette Ar)'),
            ),
        ],
      ),
    );
    if (id != null && mounted) await _encaisser('Crédit', clientId: id);
  }

  @override
  Widget build(BuildContext context) {
    final lignes = ref.watch(stockProvider).value ?? [];
    final total = lignes.fold<int>(
        0, (s, l) => s + l.produit.prixVente * (_panier[l.produit.id] ?? 0));
    ref.watch(clientsProvider); // garde la liste prête
    final actif = _panier.isNotEmpty && !_enCours;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Nouvelle vente')), actions: [
        TextButton(
          onPressed: changerLangue,
          child: Text(enMalgache.value ? 'FR' : 'MG'),
        ),
        IconButton(
          tooltip: 'Historique des ventes',
          icon: const Icon(Icons.history),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const HistoriquePage())),
        ),
        IconButton(
          tooltip: 'Abonnement',
          icon: const Icon(Icons.workspace_premium),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const AbonnementPage())),
        ),
        IconButton(
          tooltip: 'Réglages du commerce',
          icon: const Icon(Icons.settings),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const ReglagesPage())),
        ),
      ]),
      body: ListView(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: tr('Chercher un produit')),
            onChanged: (t) => setState(() => _recherche = t.toLowerCase()),
          ),
        ),
        for (final (:produit, :stock) in lignes.where(
            (l) => l.produit.nom.toLowerCase().contains(_recherche)))
          ListTile(
            title: Text(produit.nom),
            subtitle: Text('${produit.prixVente} Ar, ${tr('stock')} : $stock'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: tr('Retirer'),
                icon: const Icon(Icons.remove),
                onPressed: _enCours || !_panier.containsKey(produit.id)
                    ? null
                    : () => _changer(produit.id, -1),
              ),
              Text('${_panier[produit.id] ?? 0}'),
              IconButton(
                tooltip: tr('Ajouter'),
                icon: const Icon(Icons.add),
                onPressed: _enCours || (_panier[produit.id] ?? 0) >= stock
                    ? null
                    : () => _changer(produit.id, 1),
              ),
            ]),
          ),
      ]),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${tr('Total')} : $total Ar',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Row(children: [
            for (final mode in ['Espèces', 'Mobile Money'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilledButton(
                    onPressed: actif ? () => _encaisser(mode) : null,
                    child: Text(tr(mode)),
                  ),
                ),
              ),
          ]),
          TextButton(
            onPressed: actif ? _aCredit : null,
            child: Text(tr('Vendre à crédit')),
          ),
        ]),
      ),
    );
  }
}
FIN_DART
echo "Etape 11 appliquee. Lancez : flutter analyze"
