import 'package:drift/drift.dart' hide Column, Table;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/format.dart';
import '../factures/recu.dart';

final historiqueProvider = StreamProvider.autoDispose<List<Vente>>((ref) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.ventes)
        ..orderBy([(v) => OrderingTerm.desc(v.date)])
        ..limit(200))
      .watch();
});

String _quand(DateTime d) =>
    '${d.day}/${d.month} à ${d.hour}h${'${d.minute}'.padLeft(2, '0')}';

class HistoriquePage extends ConsumerWidget {
  const HistoriquePage({super.key});

  Future<void> _detail(BuildContext context, WidgetRef ref, Vente v) async {
    final db = ref.read(databaseProvider);
    final lignes = await (db.select(db.lignesVente).join([
      innerJoin(
          db.produits, db.produits.id.equalsExp(db.lignesVente.produitId)),
    ])
          ..where(db.lignesVente.venteId.equals(v.id)))
        .get();
    if (!context.mounted) return;
    final articles = <Article>[
      for (final r in lignes)
        (
          nom: r.readTable(db.produits).nom,
          quantite: r.readTable(db.lignesVente).quantite,
          prix: r.readTable(db.lignesVente).prixVente,
          remise: r.readTable(db.lignesVente).remise,
        ),
    ];
    final mode = v.paiement.split(':').first;
    final action = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${ar(v.total)}, $mode, ${_quand(v.date)}',
                  style: Theme.of(context).textTheme.titleMedium),
              for (final a in articles)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(a.nom),
                  subtitle: Text('${a.quantite} × ${ar(a.prix)}'),
                  trailing: Text(ar(a.quantite * a.prix - a.remise)),
                ),
              if (v.total > 0) ...[
                FilledButton(
                    onPressed: () => Navigator.pop(context, 'recu'),
                    child: const Text('Partager le reçu')),
                TextButton(
                    onPressed: () => Navigator.pop(context, 'annuler'),
                    child: const Text('Annuler cette vente')),
              ],
            ],
          ),
        ),
      ),
    );
    if (!context.mounted) return;
    if (action == 'recu') await partagerRecu(articles, mode, v.date);
    if (action == 'annuler' && context.mounted) {
      await _annuler(context, db, v);
    }
  }

  Future<void> _annuler(BuildContext context, AppDatabase db, Vente v) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Annuler cette vente ?'),
        content: Text('${ar(v.total)}. Le stock sera remis.'),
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
      await db.annulerVente(v);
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
    final annulees = {
      for (final v in ventes)
        if (v.paiement.startsWith('Annulation:')) v.paiement.substring(11),
    };
    // Total net du jour par vendeur, annulations déduites.
    final now = DateTime.now();
    final debut = DateTime(now.year, now.month, now.day);
    final parVendeur = <String, int>{};
    for (final v in ventes.where((v) => !v.date.isBefore(debut))) {
      final nom = v.vendeur.isEmpty ? 'Non précisé' : v.vendeur;
      parVendeur[nom] = (parVendeur[nom] ?? 0) + v.total;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: ventes.isEmpty
          ? const Center(child: Text('Aucune vente pour l’instant.'))
          : ListView(children: [
              for (final e in parVendeur.entries)
                ListTile(
                  dense: true,
                  leading: const Icon(Icons.person),
                  title: Text('Aujourd’hui, ${e.key}'),
                  trailing: Text(ar(e.value)),
                ),
              const Divider(),
              for (final v in ventes)
                ListTile(
                  leading: Icon(v.total < 0 || annulees.contains(v.id)
                      ? Icons.cancel_outlined
                      : Icons.receipt_long),
                  title: Text(ar(v.total)),
                  subtitle: Text(
                      '${_quand(v.date)}, ${v.paiement.split(':').first}'
                      '${v.vendeur.isEmpty ? '' : ', ${v.vendeur}'}'
                      '${annulees.contains(v.id) ? ' (annulée)' : ''}'),
                  onTap: () => _detail(context, ref, v),
                ),
            ]),
    );
  }
}
