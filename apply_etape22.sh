#!/usr/bin/env bash
set -e
grep -q "powered by Parallelium" lib/features/plus/plus_page.dart || { echo "Appliquez l etape 21, depuis le dossier houdhoud."; exit 1; }

cat > lib/core/logo.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const encre = Color(0xFF2B0A38);
const violet = Color(0xFF6C2296);

const _houdhoud =
    '<svg width="240" height="240" viewBox="0 0 240 224" fill="none" stroke="#D5A8F0" stroke-width="5" stroke-linecap="round" stroke-linejoin="round" role="img" aria-label="Huppe houdhoud"><path d="M149 69Q160 37 154 14Q144 35 149 69"/><path d="M157 31L148 30"/><path d="M157 25L149 25"/><path d="M144 66Q145 30 133 9Q130 33 144 66"/><path d="M141 25L131 27"/><path d="M139 20L131 21"/><path d="M138 66Q129 31 111 14Q115 38 138 66"/><path d="M124 27L115 32"/><path d="M120 23L113 26"/><path d="M133 68Q113 37 90 26Q102 49 133 68"/><path d="M106 35L99 42"/><path d="M101 32L96 37"/><path d="M129 72Q100 48 75 44Q93 62 129 72"/><path d="M94 48L89 57"/><path d="M88 46L84 53"/><path d="M127 77Q93 63 68 66Q90 78 127 77"/><path d="M87 64L85 74"/><path d="M81 64L79 72"/><path d="M127 77C129 68 144 62 153 69Q158 73 159 78"/><path d="M159 77C184 78 208 90 226 113C205 98 184 89 158 85"/><path d="M158 85C155 92 147 93 146 100C143 112 154 128 147 148C138 173 113 183 90 174"/><path d="M127 77C119 86 120 99 110 106C98 113 86 125 76 142"/><path d="M158 80C149 82 139 77 130 81"/><path d="M114 108C137 108 145 129 134 145C118 163 86 174 42 197C55 170 76 126 114 108"/><path d="M102 116Q124 121 138 135M98 121Q119 127 135 141M91 130Q111 137 127 150M87 137Q105 144 120 156M80 148Q96 154 108 164M75 156Q89 162 99 170M67 167Q76 171 83 177"/><path d="M76 142L18 199L31 214L49 213L90 174"/><path d="M31 186L52 206M25 192L44 211"/><path d="M143 118q5 6 2 12M146 135q2 6 -3 11M132 165q-4 5 -10 5"/><path d="M122 171L120 198L134 201M120 198L108 202M103 177L99 198L112 202M99 198L88 201"/><path d="M62 204Q130 197 206 203"/><circle cx="146" cy="76" r="3.5"/></svg>';

class Logo extends StatelessWidget {
  const Logo({super.key, this.taille = 40});
  final double taille;

  @override
  Widget build(BuildContext context) => SvgPicture.string(_houdhoud,
      width: taille, height: taille, semanticsLabel: 'Houdhoud');
}
FIN_DART

cat > lib/main.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/langue.dart';
import 'core/logo.dart';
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
import '../../core/logo.dart';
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
        entree(Icons.shopping_cart, 'À racheter', const AchatsPage()),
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
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text('powered by Parallelium', textAlign: TextAlign.center),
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
import '../../core/logo.dart';
import '../abonnement/abonnement.dart';
import '../factures/recu.dart';
import '../produits/saisie.dart';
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
            remise: produit.remise(_panier[produit.id]!),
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
                          ar(produit.prixVente * (_panier[produit.id] ?? 0) -
                          produit.remise(_panier[produit.id] ?? 0))),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                            tooltip: tr('Retirer'),
                            icon: const Icon(Icons.remove),
                            onPressed: () => changer(produit.id, -1)),
                        TextButton(
                          onPressed: () async {
                            final n = await saisirNombre(
                                context, 'Quantité', _panier[produit.id]);
                            if (n == null || !context.mounted) return;
                            changer(produit.id,
                                n.clamp(0, stock) - (_panier[produit.id] ?? 0));
                          },
                          child: Text('${_panier[produit.id] ?? 0}'),
                        ),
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
      0, (s, l) => s +
          l.produit.prixVente * (_panier[l.produit.id] ?? 0) -
          l.produit.remise(_panier[l.produit.id] ?? 0));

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
      appBar: AppBar(
          leading: const Padding(padding: EdgeInsets.all(6), child: Logo()),
          title: Text(tr('Nouvelle vente'))),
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
                              Text('${ar(produit.prixVente)} / ${produit.unite}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              Text(
                                stock <= 0
                                    ? 'Rupture'
                                    : '${tr('stock')} : $stock ${produit.unite}'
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

cat > lib/features/rapports/rapports_page.dart <<'FIN_DART'
import 'package:drift/drift.dart' hide Column, Table;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../caisse/caisse_page.dart';

typedef LigneRapport = ({LigneVente ligne, String nom});

final rapportProvider = StreamProvider.autoDispose
    .family<List<LigneRapport>, DateTime>((ref, debut) {
  final db = ref.watch(databaseProvider);
  final requete = db.select(db.lignesVente).join([
    innerJoin(db.ventes, db.ventes.id.equalsExp(db.lignesVente.venteId)),
    innerJoin(
        db.produits, db.produits.id.equalsExp(db.lignesVente.produitId)),
  ])
    ..where(db.ventes.date.isBiggerOrEqualValue(debut));
  return requete.watch().map((resultats) => [
        for (final r in resultats)
          (
            ligne: r.readTable(db.lignesVente),
            nom: r.readTable(db.produits).nom,
          ),
      ]);
});

class RapportsPage extends ConsumerStatefulWidget {
  const RapportsPage({super.key});

  @override
  ConsumerState<RapportsPage> createState() => _RapportsPageState();
}

class _RapportsPageState extends ConsumerState<RapportsPage> {
  bool _mois = false;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final debut = DateTime(now.year, now.month, _mois ? 1 : now.day);
    final lignes =
        ref.watch(rapportProvider(debut)).value ?? <LigneRapport>[];

    var chiffre = 0;
    var benefice = 0;
    final ventes = <String>{};
    final quantites = <String, int>{};
    for (final (:ligne, :nom) in lignes) {
      chiffre += ligne.quantite * ligne.prixVente - ligne.remise;
      benefice +=
          ligne.quantite * (ligne.prixVente - ligne.prixAchat) - ligne.remise;
      ventes.add('${ligne.quantite > 0 ? '+' : '-'}${ligne.venteId}');
      quantites[nom] = (quantites[nom] ?? 0) + ligne.quantite;
    }
    final meilleurs = quantites.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    Widget chiffreCle(String titre, String valeur) => ListTile(
          title: Text(titre),
          trailing:
              Text(valeur, style: Theme.of(context).textTheme.titleLarge),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Rapports'), actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const CaissePage())),
          child: const Text('Caisse'),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Aujourd’hui')),
            ButtonSegment(value: true, label: Text('Ce mois')),
          ],
          selected: {_mois},
          onSelectionChanged: (s) => setState(() => _mois = s.first),
        ),
        chiffreCle('Total des ventes', '$chiffre Ar'),
        chiffreCle('Bénéfice brut estimé', '$benefice Ar'),
        chiffreCle('Nombre de ventes', '${ventes.fold<int>(0, (n, v) => n + (v.startsWith('+') ? 1 : -1))}'),
        const Divider(),
        const ListTile(title: Text('Produits les plus vendus')),
        for (final e in meilleurs.take(5))
          ListTile(title: Text(e.key), trailing: Text('${e.value}')),
      ]),
    );
  }
}
FIN_DART
flutter pub add flutter_svg
flutter analyze || true
echo "Etape 22 appliquee."
