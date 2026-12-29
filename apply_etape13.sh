#!/usr/bin/env bash
set -e
[ -f lib/features/scanner/scanner_page.dart ] || { echo "Appliquez l etape 12, depuis le dossier houdhoud."; exit 1; }
mkdir -p lib/features/plus

cat > lib/core/format.dart <<'FIN_DART'
/// 1250000 -> "1 250 000 Ar"
String ar(int montant) {
  final chiffres = montant.abs().toString().replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'), (_) => ' ');
  return '${montant < 0 ? '-' : ''}$chiffres Ar';
}
FIN_DART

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
  'Encaisser': 'Handray vola',
  'Plus': 'Hafa',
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
          home: const Accueil(),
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

cat > lib/features/plus/plus_page.dart <<'FIN_DART'
import 'package:flutter/material.dart';

import '../../core/langue.dart';
import '../abonnement/abonnement.dart';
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
        entree(Icons.history, 'Historique des ventes', const HistoriquePage()),
        entree(Icons.savings, 'Caisse du jour', const CaissePage()),
        entree(Icons.storefront, 'Mon commerce', const ReglagesPage()),
        entree(Icons.sync, 'Compte et synchronisation', const ComptePage()),
        entree(Icons.workspace_premium, 'Abonnement', const AbonnementPage()),
        const ListTile(
          leading: Icon(Icons.language),
          title: Text('Malagasy / Français'),
          onTap: changerLangue,
        ),
      ]),
    );
  }
}
FIN_DART

cat > lib/features/ventes/ventes_page.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/format.dart';
import '../../core/langue.dart';
import '../abonnement/abonnement.dart';
import '../factures/recu.dart';
import '../scanner/scanner_page.dart';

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

  Future<void> _scanner(List<LigneStock> lignes) async {
    final code = await Navigator.push<String>(context,
        MaterialPageRoute(builder: (_) => const ScannerPage()));
    if (code == null || !mounted) return;
    var trouve =
        lignes.where((l) => l.produit.codeBarres == code).firstOrNull;
    if (trouve == null) {
      // Code inconnu : on l'associe une fois pour toutes à un produit.
      trouve = await showDialog<LigneStock>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Code inconnu. Quel produit est-ce ?'),
          children: [
            for (final l in lignes)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, l),
                child: Text(l.produit.nom),
              ),
          ],
        ),
      );
      if (trouve == null || !mounted) return;
      await ref.read(databaseProvider).associerCode(trouve.produit.id, code);
      if (!mounted) return;
    }
    final id = trouve.produit.id;
    if ((_panier[id] ?? 0) < trouve.stock) {
      _changer(id, 1);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Stock insuffisant : ${trouve.produit.nom}')));
    }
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

  Future<void> _panierOuvert(List<LigneStock> lignes) async {
    final mode = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, rafraichir) {
          final articles =
              lignes.where((l) => _panier.containsKey(l.produit.id)).toList();
          void changer(String id, int delta) {
            _changer(id, delta);
            rafraichir(() {});
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (:produit, :stock) in articles)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(produit.nom),
                      subtitle: Text(
                          ar(produit.prixVente * (_panier[produit.id] ?? 0))),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                            tooltip: tr('Retirer'),
                            icon: const Icon(Icons.remove),
                            onPressed: () => changer(produit.id, -1)),
                        Text('${_panier[produit.id]}'),
                        IconButton(
                            tooltip: tr('Ajouter'),
                            icon: const Icon(Icons.add),
                            onPressed: (_panier[produit.id] ?? 0) < stock
                                ? () => changer(produit.id, 1)
                                : null),
                      ]),
                    ),
                  Text('${tr('Total')} : ${ar(_total(lignes))}',
                      style: Theme.of(context).textTheme.headlineSmall),
                  for (final m in ['Espèces', 'Mobile Money', 'Crédit'])
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: FilledButton(
                        onPressed: _panier.isEmpty
                            ? null
                            : () => Navigator.pop(context, m),
                        child: Text(
                            tr(m == 'Crédit' ? 'Vendre à crédit' : m)),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (mode == null || !mounted) return;
    mode == 'Crédit' ? await _aCredit() : await _encaisser(mode);
  }

  int _total(List<LigneStock> lignes) => lignes.fold<int>(
      0, (s, l) => s + l.produit.prixVente * (_panier[l.produit.id] ?? 0));

  @override
  Widget build(BuildContext context) {
    final lignes = ref.watch(stockProvider).value ?? <LigneStock>[];
    ref.watch(clientsProvider); // garde la liste prête
    final visibles = lignes
        .where((l) => l.produit.nom.toLowerCase().contains(_recherche))
        .toList();
    final couleurs = Theme.of(context).colorScheme;
    final nombre = _panier.values.fold<int>(0, (s, n) => s + n);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Nouvelle vente'))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: tr('Chercher un produit')),
                onChanged: (t) =>
                    setState(() => _recherche = t.toLowerCase()),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Scanner',
              iconSize: 32,
              icon: const Icon(Icons.qr_code_scanner),
              onPressed: _enCours ? null : () => _scanner(lignes),
            ),
          ]),
        ),
        Expanded(
          child: visibles.isEmpty
              ? Center(
                  child: Text(lignes.isEmpty
                      ? 'Ajoutez vos produits dans l’onglet Stock.'
                      : 'Aucun produit trouvé.'))
              : GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    mainAxisExtent:
                        MediaQuery.textScalerOf(context).scale(136),
                  ),
                  itemCount: visibles.length,
                  itemBuilder: (context, i) {
                    final (:produit, :stock) = visibles[i];
                    final n = _panier[produit.id] ?? 0;
                    return Card(
                      color: n > 0 ? couleurs.primaryContainer : null,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: !_enCours && n < stock
                            ? () => _changer(produit.id, 1)
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(produit.nom,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                              const Spacer(),
                              Text(ar(produit.prixVente),
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              Text(
                                stock <= 0
                                    ? 'Rupture'
                                    : '${tr('stock')} : $stock'
                                        '${n > 0 ? '  ×$n' : ''}',
                                style: TextStyle(
                                    color: stock <= produit.seuil
                                        ? couleurs.error
                                        : null),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (nombre > 0)
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _enCours ? null : () => _panierOuvert(lignes),
                child: Text(
                    '${tr('Encaisser')} ($nombre) : ${ar(_total(lignes))}'),
              ),
            ),
          ),
      ]),
    );
  }
}
FIN_DART
flutter analyze || true
echo "Etape 13 appliquee."
