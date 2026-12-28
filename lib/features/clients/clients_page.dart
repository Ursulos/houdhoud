import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';

class ClientsPage extends ConsumerWidget {
  const ClientsPage({super.key});

  Future<void> _nouveau(BuildContext context, AppDatabase db) async {
    var nom = '';
    var telephone = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouveau client'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            decoration: const InputDecoration(labelText: 'Nom'),
            onChanged: (v) => nom = v.trim(),
          ),
          TextField(
            decoration: const InputDecoration(labelText: 'Téléphone'),
            keyboardType: TextInputType.phone,
            onChanged: (v) => telephone = v.trim(),
          ),
        ]),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enregistrer')),
        ],
      ),
    );
    if (ok == true && nom.isNotEmpty) await db.ajouterClient(nom, telephone);
  }

  Future<void> _rembourser(
      BuildContext context, AppDatabase db, LigneClient ligne) async {
    var saisie = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remboursement de ${ligne.client.nom}'),
        content: TextField(
          decoration:
              InputDecoration(labelText: 'Montant (max ${ligne.dette} Ar)'),
          keyboardType: TextInputType.number,
          onChanged: (v) => saisie = v.trim(),
        ),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enregistrer')),
        ],
      ),
    );
    if (ok != true) return;
    final montant = int.tryParse(saisie) ?? 0;
    if (montant > 0 && montant <= ligne.dette) {
      await db.ajouterDette(ligne.client.id, -montant);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Montant invalide, rien n’a été enregistré.')));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final db = ref.watch(databaseProvider);
    final clients = ref.watch(clientsProvider).value ?? <LigneClient>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Clients')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 88),
        children: [
          for (final ligne in clients)
            ListTile(
              title: Text(ligne.client.nom),
              subtitle: Text(ligne.client.telephone),
              trailing: Text('${ligne.dette} Ar'),
              onTap: ligne.dette > 0
                  ? () => _rembourser(context, db, ligne)
                  : null,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text('Client'),
        onPressed: () => _nouveau(context, db),
      ),
    );
  }
}
