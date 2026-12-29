import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/format.dart';
import 'fiche_page.dart';
import 'produit_form.dart';

class ProduitsPage extends ConsumerStatefulWidget {
  const ProduitsPage({super.key});

  @override
  ConsumerState<ProduitsPage> createState() => _ProduitsPageState();
}

class _ProduitsPageState extends ConsumerState<ProduitsPage> {
  String _recherche = '';
  bool _basSeul = false;

  void _ouvrir(Widget page) =>
      Navigator.push(context, MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final lignes = (ref.watch(stockProvider).value ?? <LigneStock>[])
        .where((l) =>
            l.produit.nom.toLowerCase().contains(_recherche) &&
            (!_basSeul || l.stock <= l.produit.seuil))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Mon stock')),
      body: ListView(padding: const EdgeInsets.only(bottom: 88), children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search), hintText: 'Chercher'),
            onChanged: (t) => setState(() => _recherche = t.toLowerCase()),
          ),
        ),
        SwitchListTile(
          title: const Text('À racheter seulement'),
          value: _basSeul,
          onChanged: (v) => setState(() => _basSeul = v),
        ),
        for (final (:produit, :stock) in lignes)
          ListTile(
            title: Text(produit.nom),
            subtitle: Text(ar(produit.prixVente)),
            trailing: Text('$stock',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: stock <= produit.seuil
                        ? Theme.of(context).colorScheme.error
                        : null)),
            onTap: () => _ouvrir(FichePage(id: produit.id)),
          ),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Produit'),
        onPressed: () => _ouvrir(const ProduitForm()),
      ),
    );
  }
}
