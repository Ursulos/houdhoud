import 'package:flutter/material.dart';

import '../../core/database/database.dart';

const _unites = [
  'pièce', 'kg', 'kapoaka', 'litre', 'verre', 'mètre', 'sachet', 'paire',
];

Future<void> reglerUnites(
    BuildContext context, AppDatabase db, Produit p) async {
  var unite = p.unite;
  var paquet = p.paquet;
  var contenance = '${p.contenance}';
  var gros = p.prixGros > 0 ? '${p.prixGros}' : '';
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, rafraichir) => AlertDialog(
        title: const Text('Unités'),
        scrollable: true,
        content: Column(children: [
          const Text('Le stock et les prix sont comptés dans cette unité.'),
          Wrap(spacing: 6, children: [
            for (final u in _unites)
              ChoiceChip(
                  label: Text(u),
                  selected: unite == u,
                  onSelected: (_) => rafraichir(() => unite = u)),
          ]),
          const SizedBox(height: 16),
          TextFormField(
              initialValue: paquet,
              decoration: const InputDecoration(
                  labelText: 'Achat en gros (sac, carton…)'),
              onChanged: (t) => paquet = t.trim()),
          const SizedBox(height: 8),
          TextFormField(
              initialValue: contenance,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Nombre d’unités par gros'),
              onChanged: (t) => contenance = t.trim()),
          const SizedBox(height: 8),
          TextFormField(
              initialValue: gros,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Prix de vente du lot (facultatif)'),
              onChanged: (t) => gros = t.trim()),
        ]),
        actions: [
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Enregistrer')),
        ],
      ),
    ),
  );
  if (ok != true) return;
  final n = int.tryParse(contenance) ?? 1;
  await db.reglerUnites(p.id, unite, paquet, n < 1 ? 1 : n,
      int.tryParse(gros) ?? 0);
}

/// Combien d'unités vaut chaque quantité saisie (1, ou la contenance).
Future<int?> choisirConditionnement(BuildContext context, Produit p) async {
  if (p.contenance <= 1 || p.paquet.isEmpty) return 1;
  return showDialog<int>(
    context: context,
    builder: (context) => SimpleDialog(title: const Text('Reçu en'), children: [
      for (final (nom, n) in [
        ('${p.paquet} (${p.contenance} ${p.unite})', p.contenance),
        (p.unite, 1),
      ])
        SimpleDialogOption(
            padding: const EdgeInsets.all(16),
            onPressed: () => Navigator.pop(context, n),
            child: Text(nom)),
    ]),
  );
}
