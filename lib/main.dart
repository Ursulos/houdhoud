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
