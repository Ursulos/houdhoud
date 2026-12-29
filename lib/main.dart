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
