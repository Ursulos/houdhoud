import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../rapports/rapports_page.dart';

final _ventes = StreamProvider.autoDispose((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.ventes).watch();
});
final _dettes = StreamProvider.autoDispose((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.dettes).watch();
});
final _depenses = StreamProvider.autoDispose((ref) {
  final db = ref.watch(databaseProvider);
  return db.select(db.depenses).watch();
});

class CaissePage extends ConsumerStatefulWidget {
  const CaissePage({super.key});

  @override
  ConsumerState<CaissePage> createState() => _CaissePageState();
}

class _CaissePageState extends ConsumerState<CaissePage> {
  int _fond = 0;
  int? _compte;

  Future<void> _nouvelleDepense() async {
    var motif = '';
    var montant = '';
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dépense payée avec la caisse'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              decoration: const InputDecoration(labelText: 'Motif'),
              onChanged: (t) => motif = t.trim()),
          TextField(
              decoration: const InputDecoration(labelText: 'Montant (Ar)'),
              keyboardType: TextInputType.number,
              onChanged: (t) => montant = t.trim()),
        ]),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enregistrer')),
        ],
      ),
    );
    final n = int.tryParse(montant) ?? 0;
    if (ok != true || !mounted) return;
    if (motif.isNotEmpty && n > 0) {
      await ref.read(databaseProvider).ajouterDepense(motif, n);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Saisie invalide, rien n’a été enregistré.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final debut = DateTime(now.year, now.month, now.day);
    final ventes = ref.watch(_ventes).value ?? <Vente>[];
    final modes = {for (final v in ventes) v.id: v.paiement};

    var especes = 0;
    var creditAnnule = 0;
    for (final v in ventes.where((v) => !v.date.isBefore(debut))) {
      final origine = v.paiement.startsWith('Annulation:')
          ? modes[v.paiement.substring(11)] ?? ''
          : v.paiement;
      if (origine == 'Espèces') especes += v.total;
      if (v.total < 0 && origine.startsWith('Crédit')) creditAnnule -= v.total;
    }
    var remboursements = -creditAnnule;
    for (final d in ref.watch(_dettes).value ?? <Dette>[]) {
      if (d.montant < 0 && !d.date.isBefore(debut)) remboursements -= d.montant;
    }
    final depenses = (ref.watch(_depenses).value ?? <Depense>[])
        .where((d) => !d.date.isBefore(debut))
        .toList();
    final sorties = depenses.fold<int>(0, (s, d) => s + d.montant);
    final brut = (ref.watch(rapportProvider(debut)).value ?? <LigneRapport>[])
        .fold<int>(
            0,
            (s, l) =>
                s +
                l.ligne.quantite * (l.ligne.prixVente - l.ligne.prixAchat) -
                l.ligne.remise);
    final attendu = _fond + especes + remboursements - sorties;

    Widget ligne(String titre, int valeur) =>
        ListTile(dense: true, title: Text(titre), trailing: Text('$valeur Ar'));
    Widget saisie(String titre, void Function(int?) suite) => TextField(
          decoration: InputDecoration(labelText: titre),
          keyboardType: TextInputType.number,
          onChanged: (t) => setState(() => suite(int.tryParse(t))),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Caisse du jour')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        saisie('Fond de caisse ce matin (Ar)', (n) => _fond = n ?? 0),
        ligne('Ventes en espèces', especes),
        ligne('Remboursements reçus', remboursements),
        ligne('Dépenses', sorties),
        ligne('Argent attendu dans la caisse', attendu),
        saisie('Argent compté (Ar)', (n) => _compte = n),
        if (_compte != null) ligne('Écart', _compte! - attendu),
        ligne('Bénéfice après dépenses', brut - sorties),
        const Divider(),
        FilledButton(
            onPressed: _nouvelleDepense,
            child: const Text('Ajouter une dépense')),
        for (final d in depenses)
          ListTile(
            title: Text(d.montant < 0 ? 'Dépense annulée' : d.motif),
            subtitle:
                d.montant > 0 ? const Text('Appui long pour annuler') : null,
            trailing: Text('${d.montant} Ar'),
            onLongPress: d.montant > 0 &&
                    !depenses.any((x) => x.motif == 'Annulation ${d.id}')
                ? () => ref
                    .read(databaseProvider)
                    .ajouterDepense('Annulation ${d.id}', -d.montant)
                : null,
          ),
      ]),
    );
  }
}
