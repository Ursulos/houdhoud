#!/usr/bin/env bash
set -e
[ -f pubspec.yaml ] || { echo "Lancez ce script depuis le dossier houdhoud."; exit 1; }
mkdir -p lib/features/factures lib/features/ventes

cat > lib/features/factures/recu.dart <<'FIN_DART'
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

typedef Article = ({String nom, int quantite, int prix});

/// À remplacer par le nom du commerce (bientôt dans les réglages).
const nomCommerce = 'Mon commerce';

Future<void> partagerRecu(
    List<Article> articles, String paiement, DateTime date) async {
  final total = articles.fold<int>(0, (s, a) => s + a.prix * a.quantite);
  String deux(int n) => '$n'.padLeft(2, '0');
  final doc = pw.Document()
    ..addPage(pw.Page(
      pageFormat: PdfPageFormat.roll80,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(nomCommerce,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.Text('${deux(date.day)}/${deux(date.month)}/${date.year} '
              '${deux(date.hour)}:${deux(date.minute)}'),
          pw.Divider(),
          for (final a in articles)
            pw.Row(children: [
              pw.Expanded(child: pw.Text('${a.quantite} x ${a.nom}')),
              pw.Text('${a.quantite * a.prix} Ar'),
            ]),
          pw.Divider(),
          pw.Text('Total : $total Ar',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text('Paiement : $paiement'),
        ],
      ),
    ));
  await Printing.sharePdf(bytes: await doc.save(), filename: 'recu.pdf');
}
FIN_DART

cat > lib/features/ventes/ventes_page.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../factures/recu.dart';

class VentesPage extends ConsumerStatefulWidget {
  const VentesPage({super.key});

  @override
  ConsumerState<VentesPage> createState() => _VentesPageState();
}

class _VentesPageState extends ConsumerState<VentesPage> {
  final _panier = <String, int>{};
  bool _enCours = false;

  void _changer(String id, int delta) => setState(() {
        final n = (_panier[id] ?? 0) + delta;
        n > 0 ? _panier[id] = n : _panier.remove(id);
      });

  Future<void> _encaisser(String paiement) async {
    setState(() => _enCours = true);
    var message = 'Vente enregistrée';
    // Copie du panier pour le reçu, avant de le vider.
    final articles = <Article>[
      for (final (:produit, stock: _) in ref.read(stockProvider).value ?? <LigneStock>[])
        if (_panier.containsKey(produit.id))
          (
            nom: produit.nom,
            quantite: _panier[produit.id]!,
            prix: produit.prixVente,
          ),
    ];
    SnackBarAction? action;
    try {
      await ref.read(databaseProvider).encaisser({..._panier}, paiement);
      _panier.clear();
      final date = DateTime.now();
      action = SnackBarAction(
          label: 'Reçu',
          onPressed: () => partagerRecu(articles, paiement, date));
    } on StateError catch (e) {
      message = e.message;
    }
    if (!mounted) return;
    setState(() => _enCours = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(
            content: Text(message), action: action, showCloseIcon: true));
  }

  @override
  Widget build(BuildContext context) {
    final lignes = ref.watch(stockProvider).value ?? [];
    final total = lignes.fold<int>(
        0, (s, l) => s + l.produit.prixVente * (_panier[l.produit.id] ?? 0));
    final actif = _panier.isNotEmpty && !_enCours;
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle vente')),
      body: ListView(children: [
        for (final (:produit, :stock) in lignes)
          ListTile(
            title: Text(produit.nom),
            subtitle: Text('${produit.prixVente} Ar, stock : $stock'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: 'Retirer',
                icon: const Icon(Icons.remove),
                onPressed: _enCours || !_panier.containsKey(produit.id)
                    ? null
                    : () => _changer(produit.id, -1),
              ),
              Text('${_panier[produit.id] ?? 0}'),
              IconButton(
                tooltip: 'Ajouter',
                icon: const Icon(Icons.add),
                onPressed: _enCours || (_panier[produit.id] ?? 0) >= stock
                    ? null
                    : () => _changer(produit.id, 1),
              ),
            ]),
          ),
      ]),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('Total : $total Ar',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Row(children: [
            for (final mode in ['Espèces', 'Mobile Money'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilledButton(
                    onPressed: actif ? () => _encaisser(mode) : null,
                    child: Text(mode),
                  ),
                ),
              ),
          ]),
        ]),
      ),
    );
  }
}
FIN_DART

flutter pub add pdf printing
echo "Etape 3 appliquee. Lancez : flutter run -d R8YL40EAXGX"
