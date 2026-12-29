#!/usr/bin/env bash
set -e
[ -f lib/features/equipe/equipe_page.dart ] || { echo "Appliquez l etape 25, depuis le dossier houdhoud."; exit 1; }
cat > lib/features/produits/fiche_page.dart <<'FIN_DART'
import 'package:drift/drift.dart' hide Column, Table;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/format.dart';
import '../scanner/scanner_page.dart';
import 'saisie.dart';
import 'unites.dart';

final _historique =
    StreamProvider.autoDispose.family<List<Mouvement>, String>((ref, id) {
  final db = ref.watch(databaseProvider);
  return (db.select(db.mouvements)
        ..where((m) => m.produitId.equals(id))
        ..orderBy([(m) => OrderingTerm.desc(m.date)]))
      .watch();
});

class FichePage extends ConsumerWidget {
  const FichePage({super.key, required this.id});
  final String id;

  Future<String?> _motif(BuildContext context, List<String> choix) =>
      showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(title: const Text('Motif'), children: [
          for (final c in choix)
            SimpleDialogOption(
                padding: const EdgeInsets.all(16),
                onPressed: () => Navigator.pop(context, c),
                child: Text(c)),
        ]),
      );

  Future<void> _bouger(BuildContext context, AppDatabase db, int stock,
      String type, Produit p) async {
    final compter = type == 'compter';
    var facteur = 1;
    if (type == 'entree') {
      final f = await choisirConditionnement(context, p);
      if (f == null || !context.mounted) return;
      facteur = f;
    }
    final n = await saisirNombre(
        context,
        compter
            ? 'Quantité réellement comptée'
            : type == 'entree'
                ? 'Quantité reçue'
                : 'Quantité sortie');
    if (n == null || !context.mounted) return;
    var delta = compter ? n - stock : n * facteur;
    var motif = 'Inventaire';
    if (!compter) {
      final choix = await _motif(
          context,
          type == 'entree'
              ? ['Achat fournisseur', 'Retour client', 'Autre entrée']
              : ['Casse', 'Périmé', 'Perte ou vol', 'Usage personnel']);
      if (choix == null) return;
      motif = choix;
      if (type == 'sortie') {
        if (n > stock) {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Stock insuffisant.')));
          }
          return;
        }
        delta = -n;
      }
    }
    if (delta != 0) await db.ajouterMouvement(id, delta, motif: motif);
  }

  Future<void> _codeBarres(BuildContext context, AppDatabase db) async {
    final code = await Navigator.push<String>(context,
        MaterialPageRoute(builder: (_) => const ScannerPage()));
    if (code == null) return;
    final autres = await (db.select(db.produits)
          ..where((p) => p.codeBarres.equals(code) & p.id.equals(id).not()))
        .get();
    // Un code ne désigne qu'un seul produit.
    for (final autre in autres) {
      await db.associerCode(autre.id, '');
    }
    await db.associerCode(id, code);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(autres.isEmpty
              ? 'Code enregistré : $code'
              : 'Code repris à « ${autres.first.nom} ».')));
    }
  }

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
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextFormField(
                initialValue: v[i],
                decoration: InputDecoration(labelText: titres[i]),
                keyboardType:
                    i == 0 ? TextInputType.text : TextInputType.number,
                onChanged: (t) => v[i] = t.trim(),
              ),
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
    final ligne = ref
        .watch(stockProvider)
        .value
        ?.where((l) => l.produit.id == id)
        .firstOrNull;
    if (ligne == null) return Scaffold(appBar: AppBar());
    final (:produit, :stock) = ligne;
    final mouvements = ref.watch(_historique(id)).value ?? <Mouvement>[];
    return Scaffold(
      appBar: AppBar(title: Text(produit.nom), actions: [
        IconButton(
            tooltip: 'Unités',
            icon: const Icon(Icons.straighten),
            onPressed: () => reglerUnites(context, db, produit)),
        IconButton(
            tooltip: 'Modifier',
            icon: const Icon(Icons.edit),
            onPressed: () => _modifier(context, db, produit)),
      ]),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text('En stock : $stock ${produit.unite}',
            style: Theme.of(context).textTheme.headlineMedium),
        Text('Achat ${ar(produit.prixAchat)}, vente ${ar(produit.prixVente)}'),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.qr_code_scanner),
          title: Text(produit.codeBarres.isEmpty
              ? 'Ajouter un code-barres'
              : 'Code : ${produit.codeBarres}'),
          subtitle: produit.codeBarres.isEmpty
              ? null
              : const Text('Toucher pour le remplacer'),
          trailing: produit.codeBarres.isEmpty
              ? null
              : IconButton(
                  tooltip: 'Retirer le code',
                  icon: const Icon(Icons.close),
                  onPressed: () => db.associerCode(id, '')),
          onTap: () => _codeBarres(context, db),
        ),
        const SizedBox(height: 12),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (type, nom, icone) in [
            ('entree', 'Entrée', Icons.add),
            ('sortie', 'Sortie', Icons.remove),
            ('compter', 'Compter', Icons.fact_check),
          ])
            FilledButton.tonalIcon(
                icon: Icon(icone),
                label: Text(nom),
                onPressed: () => _bouger(context, db, stock, type, produit)),
        ]),
        const Divider(height: 32),
        for (final m in mouvements)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(m.motif.isEmpty ? 'Mouvement' : m.motif),
            subtitle: Text('${m.date.day}/${m.date.month}/${m.date.year} '
                '${m.date.hour}h${'${m.date.minute}'.padLeft(2, '0')}'),
            trailing: Text('${m.quantite > 0 ? '+' : ''}${m.quantite}',
                style: Theme.of(context).textTheme.titleMedium),
          ),
      ]),
    );
  }
}
FIN_DART
flutter analyze || true
echo "Etape 26 appliquee."
