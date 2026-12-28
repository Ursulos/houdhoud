import 'package:drift/drift.dart' hide Column, Table;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';

final historiqueProvider = StreamProvider.autoDispose<List<Vente>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.ventes)
        ..orderBy([(v) => OrderingTerm.desc(v.date)])
        ..limit(100))
      .watch();
});

class HistoriquePage extends ConsumerWidget {
  const HistoriquePage({super.key});

  Future<void> _annuler(BuildContext context, WidgetRef ref, Vente v) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler cette vente ?'),
        content: Text('${v.total} Ar. Le stock sera remis.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Non')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Oui, annuler')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(databaseProvider).annulerVente(v);
    } on StateError catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ventes = ref.watch(historiqueProvider).value ?? <Vente>[];
    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: ListView(children: [
        for (final v in ventes)
          ListTile(
            title: Text('${v.total} Ar'),
            subtitle: Text(
                '${v.date.day}/${v.date.month} ${v.date.hour}h'
                '${'${v.date.minute}'.padLeft(2, '0')}, '
                '${v.paiement.split(':').first}'),
            trailing: v.total > 0
                ? IconButton(
                    tooltip: 'Annuler la vente',
                    icon: const Icon(Icons.undo),
                    onPressed: () => _annuler(context, ref, v),
                  )
                : null,
          ),
      ]),
    );
  }
}
