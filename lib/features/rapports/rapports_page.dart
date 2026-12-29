import 'package:drift/drift.dart' hide Column, Table;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../caisse/caisse_page.dart';

typedef LigneRapport = ({LigneVente ligne, String nom});

final rapportProvider = StreamProvider.autoDispose
    .family<List<LigneRapport>, DateTime>((ref, debut) {
  final db = ref.watch(databaseProvider);
  final requete = db.select(db.lignesVente).join([
    innerJoin(db.ventes, db.ventes.id.equalsExp(db.lignesVente.venteId)),
    innerJoin(
        db.produits, db.produits.id.equalsExp(db.lignesVente.produitId)),
  ])
    ..where(db.ventes.date.isBiggerOrEqualValue(debut));
  return requete.watch().map((resultats) => [
        for (final r in resultats)
          (
            ligne: r.readTable(db.lignesVente),
            nom: r.readTable(db.produits).nom,
          ),
      ]);
});

class RapportsPage extends ConsumerStatefulWidget {
  const RapportsPage({super.key});

  @override
  ConsumerState<RapportsPage> createState() => _RapportsPageState();
}

class _RapportsPageState extends ConsumerState<RapportsPage> {
  bool _mois = false;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final debut = DateTime(now.year, now.month, _mois ? 1 : now.day);
    final lignes =
        ref.watch(rapportProvider(debut)).value ?? <LigneRapport>[];

    var chiffre = 0;
    var benefice = 0;
    final ventes = <String>{};
    final quantites = <String, int>{};
    for (final (:ligne, :nom) in lignes) {
      chiffre += ligne.quantite * ligne.prixVente - ligne.remise;
      benefice +=
          ligne.quantite * (ligne.prixVente - ligne.prixAchat) - ligne.remise;
      ventes.add('${ligne.quantite > 0 ? '+' : '-'}${ligne.venteId}');
      quantites[nom] = (quantites[nom] ?? 0) + ligne.quantite;
    }
    final meilleurs = quantites.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    Widget chiffreCle(String titre, String valeur) => ListTile(
          title: Text(titre),
          trailing:
              Text(valeur, style: Theme.of(context).textTheme.titleLarge),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Rapports'), actions: [
        TextButton(
          style: TextButton.styleFrom(foregroundColor: Colors.white),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const CaissePage())),
          child: const Text('Caisse'),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        SegmentedButton<bool>(
          segments: const [
            ButtonSegment(value: false, label: Text('Aujourd’hui')),
            ButtonSegment(value: true, label: Text('Ce mois')),
          ],
          selected: {_mois},
          onSelectionChanged: (s) => setState(() => _mois = s.first),
        ),
        chiffreCle('Total des ventes', '$chiffre Ar'),
        chiffreCle('Bénéfice brut estimé', '$benefice Ar'),
        chiffreCle('Nombre de ventes', '${ventes.fold<int>(0, (n, v) => n + (v.startsWith('+') ? 1 : -1))}'),
        const Divider(),
        const ListTile(title: Text('Produits les plus vendus')),
        for (final e in meilleurs.take(5))
          ListTile(title: Text(e.key), trailing: Text('${e.value}')),
      ]),
    );
  }
}
