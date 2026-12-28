#!/usr/bin/env bash
set -e
[ -f lib/features/compte/compte_page.dart ] || { echo "Appliquez l etape 6, depuis le dossier houdhoud."; exit 1; }
mkdir -p lib/features/reglages

cat > lib/features/reglages/reglages_page.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReglagesPage extends StatefulWidget {
  const ReglagesPage({super.key});

  @override
  State<ReglagesPage> createState() => _ReglagesPageState();
}

class _ReglagesPageState extends State<ReglagesPage> {
  static const _libelles = {
    'commerce_nom': 'Nom du commerce',
    'commerce_telephone': 'Téléphone',
    'commerce_adresse': 'Adresse',
  };
  final _prefs = SharedPreferencesAsync();
  final _champs = {for (final k in _libelles.keys) k: TextEditingController()};
  bool _pret = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    for (final e in _champs.entries) {
      e.value.text = await _prefs.getString(e.key) ?? '';
    }
    if (mounted) setState(() => _pret = true);
  }

  Future<void> _enregistrer() async {
    for (final e in _champs.entries) {
      await _prefs.setString(e.key, e.value.text.trim());
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    for (final c in _champs.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mon commerce')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          for (final e in _libelles.entries)
            TextField(
              controller: _champs[e.key],
              enabled: _pret,
              decoration: InputDecoration(labelText: e.value),
            ),
          const SizedBox(height: 24),
          FilledButton(
              onPressed: _pret ? _enregistrer : null,
              child: const Text('Enregistrer')),
        ]),
      );
}
FIN_DART

cat > lib/features/factures/recu.dart <<'FIN_DART'
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Article = ({String nom, int quantite, int prix});

Future<void> partagerRecu(
    List<Article> articles, String paiement, DateTime date) async {
  final total = articles.fold<int>(0, (s, a) => s + a.prix * a.quantite);
  final prefs = SharedPreferencesAsync();
  var nomCommerce = await prefs.getString('commerce_nom') ?? '';
  if (nomCommerce.isEmpty) nomCommerce = 'Mon commerce';
  final contacts = [
    await prefs.getString('commerce_telephone') ?? '',
    await prefs.getString('commerce_adresse') ?? '',
  ].where((t) => t.isNotEmpty).toList();
  String deux(int n) => '$n'.padLeft(2, '0');
  final doc = pw.Document()
    ..addPage(pw.Page(
      pageFormat: PdfPageFormat.roll80,
      build: (_) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Text(nomCommerce,
              style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          for (final c in contacts) pw.Text(c),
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
import '../reglages/reglages_page.dart';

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

  Future<void> _encaisser(String paiement, {String? clientId}) async {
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
      await ref.read(databaseProvider).encaisser({..._panier}, paiement, clientId: clientId);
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

  Future<void> _aCredit() async {
    final clients = ref.read(clientsProvider).value ?? <LigneClient>[];
    if (clients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Ajoutez d’abord un client dans l’onglet Clients.')));
      return;
    }
    final id = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Crédit pour quel client ?'),
        children: [
          for (final (:client, :dette) in clients)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, client.id),
              child: Text('${client.nom} (doit $dette Ar)'),
            ),
        ],
      ),
    );
    if (id != null && mounted) await _encaisser('Crédit', clientId: id);
  }

  @override
  Widget build(BuildContext context) {
    final lignes = ref.watch(stockProvider).value ?? [];
    final total = lignes.fold<int>(
        0, (s, l) => s + l.produit.prixVente * (_panier[l.produit.id] ?? 0));
    ref.watch(clientsProvider); // garde la liste prête
    final actif = _panier.isNotEmpty && !_enCours;
    return Scaffold(
      appBar: AppBar(title: const Text('Nouvelle vente'), actions: [
        IconButton(
          tooltip: 'Réglages du commerce',
          icon: const Icon(Icons.settings),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const ReglagesPage())),
        ),
      ]),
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
          TextButton(
            onPressed: actif ? _aCredit : null,
            child: const Text('Vendre à crédit'),
          ),
        ]),
      ),
    );
  }
}
FIN_DART

flutter pub add shared_preferences
echo "Etape 7 appliquee."
