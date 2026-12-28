#!/usr/bin/env bash
set -e
[ -f lib/features/clients/clients_page.dart ] || { echo "Appliquez l etape 4, depuis le dossier houdhoud."; exit 1; }
mkdir -p lib/features/rapports

cat > lib/features/rapports/rapports_page.dart <<'FIN_DART'
import 'package:drift/drift.dart' show innerJoin;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';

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
      chiffre += ligne.quantite * ligne.prixVente;
      benefice += ligne.quantite * (ligne.prixVente - ligne.prixAchat);
      ventes.add(ligne.venteId);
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
      appBar: AppBar(title: const Text('Rapports')),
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
        chiffreCle('Nombre de ventes', '${ventes.length}'),
        const Divider(),
        const ListTile(title: Text('Produits les plus vendus')),
        for (final e in meilleurs.take(5))
          ListTile(title: Text(e.key), trailing: Text('${e.value}')),
      ]),
    );
  }
}
FIN_DART

cat > lib/main.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/clients/clients_page.dart';
import 'features/produits/produits_page.dart';
import 'features/rapports/rapports_page.dart';
import 'features/ventes/ventes_page.dart';

void main() => runApp(const ProviderScope(child: HoudhoudApp()));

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
          ],
        ),
      );
}
FIN_DART
echo "Etape 5 appliquee. Lancez : flutter run -d R8YL40EAXGX"
