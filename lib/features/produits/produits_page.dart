import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import 'produit_form.dart';

class ProduitsPage extends ConsumerWidget {
  const ProduitsPage({super.key});

  Future<void> _modifier(
      BuildContext context, AppDatabase db, Produit p) async {
    final v = [p.nom, '${p.prixAchat}', '${p.prixVente}', '${p.seuil}'];
    const titres = ['Nom', 'Prix d’achat', 'Prix de vente', 'Alerte stock'];
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Modifier le produit'),
        scrollable: true,
        content: Column(children: [
          for (var i = 0; i < 4; i++)
            TextFormField(
              initialValue: v[i],
              decoration: InputDecoration(labelText: titres[i]),
              keyboardType: i == 0 ? TextInputType.text : TextInputType.number,
              onChanged: (t) => v[i] = t.trim(),
            ),
        ]),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enregistrer')),
        ],
      ),
    );
    if (ok != true) return;
    final n = [for (final t in v.skip(1)) int.tryParse(t) ?? -1];
    if (v[0].isNotEmpty && n.every((x) => x >= 0)) {
      await db.modifierProduit(p.id, v[0], n[0], n[1], n[2]);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saisie invalide, rien n’a changé.')));
    }
  }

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
                          onTap: () => _modifier(context, db, produit),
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
