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
