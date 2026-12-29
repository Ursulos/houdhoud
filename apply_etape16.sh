#!/usr/bin/env bash
set -e
[ -f lib/features/produits/unites.dart ] || { echo "Appliquez l etape 15, depuis le dossier houdhoud."; exit 1; }
cat > lib/features/clients/clients_page.dart <<'FIN_DART'
import 'package:drift/drift.dart' hide Column, Table;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/database/database.dart';
import '../../core/format.dart';
import '../produits/saisie.dart';

final _historique =
    StreamProvider.autoDispose.family<List<Dette>, String>((ref, id) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.dettes)
        ..where((d) => d.clientId.equals(id))
        ..orderBy([(d) => OrderingTerm.desc(d.date)]))
      .watch();
});

class ClientsPage extends ConsumerStatefulWidget {
  const ClientsPage({super.key});

  @override
  ConsumerState<ClientsPage> createState() => _ClientsPageState();
}

class _ClientsPageState extends ConsumerState<ClientsPage> {
  String _recherche = '';

  Future<void> _nouveau() async {
    var nom = '';
    var telephone = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nouveau client'),
        scrollable: true,
        content: Column(children: [
          TextField(
              decoration: const InputDecoration(labelText: 'Nom'),
              onChanged: (v) => nom = v.trim()),
          const SizedBox(height: 8),
          TextField(
              decoration: const InputDecoration(labelText: 'Téléphone'),
              keyboardType: TextInputType.phone,
              onChanged: (v) => telephone = v.trim()),
        ]),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enregistrer')),
        ],
      ),
    );
    if (ok == true && nom.isNotEmpty && mounted) {
      await ref.read(databaseProvider).ajouterClient(nom, telephone);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tous = ref.watch(clientsProvider).value ?? <LigneClient>[];
    final total =
        tous.fold<int>(0, (s, l) => s + (l.dette > 0 ? l.dette : 0));
    final lignes = tous
        .where((l) =>
            l.client.nom.toLowerCase().contains(_recherche) ||
            l.client.telephone.contains(_recherche))
        .toList()
      ..sort((a, b) => b.dette.compareTo(a.dette));
    return Scaffold(
      appBar: AppBar(title: const Text('Clients')),
      body: ListView(padding: const EdgeInsets.only(bottom: 88), children: [
        ListTile(
          title: const Text('On vous doit'),
          trailing:
              Text(ar(total), style: Theme.of(context).textTheme.headlineSmall),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: TextField(
            decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search), hintText: 'Nom ou téléphone'),
            onChanged: (t) => setState(() => _recherche = t.toLowerCase()),
          ),
        ),
        for (final (:client, :dette) in lignes)
          ListTile(
            title: Text(client.nom),
            subtitle: Text(client.telephone),
            trailing: Text(ar(dette)),
            onTap: () => Navigator.push(context,
                MaterialPageRoute<void>(builder: (_) => _Fiche(client.id))),
          ),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        icon: const Icon(Icons.person_add),
        label: const Text('Client'),
        onPressed: _nouveau,
      ),
    );
  }
}

class _Fiche extends ConsumerWidget {
  const _Fiche(this.id);
  final String id;

  void _message(BuildContext context, String texte) =>
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(texte)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ligne = ref
        .watch(clientsProvider)
        .value
        ?.where((l) => l.client.id == id)
        .firstOrNull;
    if (ligne == null) return Scaffold(appBar: AppBar());
    final (:client, :dette) = ligne;
    final historique = ref.watch(_historique(id)).value ?? <Dette>[];
    return Scaffold(
      appBar: AppBar(title: Text(client.nom)),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('Doit ${ar(dette)}',
            style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 12),
        if (dette > 0) ...[
          FilledButton(
            onPressed: () async {
              final n = await saisirNombre(context, 'Montant remboursé');
              if (n == null || !context.mounted) return;
              if (n > 0 && n <= dette) {
                await ref.read(databaseProvider).ajouterDette(id, -n);
              } else {
                _message(context, 'Montant invalide.');
              }
            },
            child: const Text('Encaisser un remboursement'),
          ),
          TextButton.icon(
            icon: const Icon(Icons.copy),
            label: const Text('Copier un message de rappel'),
            onPressed: () async {
              final commerce = await SharedPreferencesAsync()
                      .getString('commerce_nom') ??
                  '';
              await Clipboard.setData(ClipboardData(
                  text: 'Bonjour ${client.nom}, votre solde'
                      '${commerce.isEmpty ? '' : ' chez $commerce'} '
                      'est de ${ar(dette)}. Merci.'));
              if (context.mounted) _message(context, 'Message copié.');
            },
          ),
        ],
        const Divider(height: 32),
        for (final d in historique)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(d.montant > 0
                ? 'Achat à crédit'
                : 'Remboursement ou annulation'),
            subtitle: Text('${d.date.day}/${d.date.month}/${d.date.year}'),
            trailing: Text(ar(d.montant)),
          ),
      ]),
    );
  }
}
FIN_DART
flutter analyze || true
echo "Etape 16 appliquee."
