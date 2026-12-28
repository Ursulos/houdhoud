import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import 'produit_form.dart';

class ProduitsPage extends ConsumerWidget {
  const ProduitsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Mon stock')),
      body: ref.watch(stockProvider).when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, _) => Center(child: Text('Lecture impossible : $e')),
            data: (lignes) => lignes.isEmpty
                ? const Center(child: Text('Ajoutez votre premier produit.'))
                : ListView(
                    padding: const EdgeInsets.only(bottom: 88),
                    children: [
                      for (final (:produit, :stock) in lignes)
                        ListTile(
                          title: Text(produit.nom),
                          subtitle: Text(
                            '${produit.prixVente} Ar, stock : $stock'
                            '${stock <= produit.seuil ? ' (bas)' : ''}',
                          ),
                          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                            IconButton(
                              tooltip: 'Sortie de 1',
                              icon: const Icon(Icons.remove),
                              onPressed: stock > 0
                                  ? () => db.ajouterMouvement(produit.id, -1)
                                  : null,
                            ),
                            IconButton(
                              tooltip: 'Entrée de 1',
                              icon: const Icon(Icons.add),
                              onPressed: () =>
                                  db.ajouterMouvement(produit.id, 1),
                            ),
                          ]),
                        ),
                    ],
                  ),
          ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.add),
        label: const Text('Produit'),
        onPressed: () => Navigator.push(context,
            MaterialPageRoute<void>(builder: (_) => const ProduitForm())),
      ),
    );
  }
}
