import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'features/produits/produits_page.dart';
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
            index: _page, children: const [VentesPage(), ProduitsPage()]),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _page,
          onDestinationSelected: (i) => setState(() => _page = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.point_of_sale), label: 'Vente'),
            NavigationDestination(icon: Icon(Icons.inventory_2), label: 'Stock'),
          ],
        ),
      );
}
