#!/usr/bin/env bash
set -e
grep -q "Partager le re" lib/features/historique/historique_page.dart || { echo "Appliquez l etape 17, depuis le dossier houdhoud."; exit 1; }
mkdir -p supabase

cat > supabase/etape18.sql <<'FIN_FICHIER'
-- A executer une fois dans SQL Editor
alter table produits add column prix_gros bigint not null default 0;
alter table lignes_vente add column remise bigint not null default 0;
FIN_FICHIER

cat > lib/core/database/database.dart <<'FIN_FICHIER'
import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

part 'database.g.dart';

class Produits extends Table {
  TextColumn get id => text()();
  TextColumn get nom => text()();
  IntColumn get prixAchat => integer()(); // ariary
  IntColumn get prixVente => integer()(); // ariary
  IntColumn get seuil => integer().withDefault(const Constant(5))();
  TextColumn get codeBarres => text().withDefault(const Constant(''))();
  TextColumn get unite => text().withDefault(const Constant('pièce'))();
  TextColumn get paquet => text().withDefault(const Constant(''))();
  IntColumn get contenance => integer().withDefault(const Constant(1))();
  IntColumn get prixGros => integer().withDefault(const Constant(0))();
  IntColumn get maj => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Chaque entrée (+) ou sortie (-) de stock.
class Mouvements extends Table {
  TextColumn get id => text()();
  TextColumn get produitId => text().references(Produits, #id)();
  IntColumn get quantite => integer()();
  TextColumn get motif => text().withDefault(const Constant(''))();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

class Ventes extends Table {
  TextColumn get id => text()();
  IntColumn get total => integer()();
  TextColumn get paiement => text()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Les prix sont copiés : un changement de tarif ne modifie pas l'historique.
@DataClassName('LigneVente')
class LignesVente extends Table {
  TextColumn get id => text()();
  TextColumn get venteId => text().references(Ventes, #id)();
  TextColumn get produitId => text().references(Produits, #id)();
  IntColumn get quantite => integer()();
  IntColumn get prixVente => integer()();
  IntColumn get prixAchat => integer()();
  IntColumn get remise => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

class Clients extends Table {
  TextColumn get id => text()();
  TextColumn get nom => text()();
  TextColumn get telephone => text()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Montant positif : vente à crédit. Négatif : remboursement.
class Dettes extends Table {
  TextColumn get id => text()();
  TextColumn get clientId => text().references(Clients, #id)();
  IntColumn get montant => integer()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

/// Montant négatif : annulation d'une dépense.
class Depenses extends Table {
  TextColumn get id => text()();
  TextColumn get motif => text()();
  IntColumn get montant => integer()();
  DateTimeColumn get date => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}

typedef LigneClient = ({Client client, int dette});

typedef LigneStock = ({Produit produit, int stock});

@DriftDatabase(tables: [Produits, Mouvements, Ventes, LignesVente, Clients, Dettes, Depenses])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'houdhoud'));

  @override
  int get schemaVersion => 9;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(ventes);
            await m.createTable(lignesVente);
          }
          if (from < 4) await m.addColumn(produits, produits.maj);
          if (from < 5) await m.createTable(depenses);
          if (from < 6) await m.addColumn(produits, produits.codeBarres);
          if (from < 7) await m.addColumn(mouvements, mouvements.motif);
          if (from < 8) {
            await m.addColumn(produits, produits.unite);
            await m.addColumn(produits, produits.paquet);
            await m.addColumn(produits, produits.contenance);
          }
          if (from < 9) {
            await m.addColumn(produits, produits.prixGros);
            if (from >= 2) await m.addColumn(lignesVente, lignesVente.remise);
          }
          if (from < 3) {
            await m.createTable(clients);
            await m.createTable(dettes);
          }
        },
      );

  /// Enregistre la vente et retire le stock, tout ou rien.
  Future<void> encaisser(Map<String, int> panier, String paiement,
          {String? clientId}) =>
      transaction(() async {
        final venteId = const Uuid().v4();
        final articles = await (select(produits)
              ..where((p) => p.id.isIn(panier.keys)))
            .get();
        final total = articles.fold<int>(
            0, (s, p) => s + p.prixVente * panier[p.id]! - p.remise(panier[p.id]!));
        await into(ventes).insert(VentesCompanion.insert(
            id: venteId, total: total,
            paiement: clientId == null ? paiement : 'Crédit:$clientId'));
        if (clientId != null) await ajouterDette(clientId, total);
        for (final p in articles) {
          final quantite = panier[p.id]!;
          final somme = mouvements.quantite.sum();
          final ligne = await (selectOnly(mouvements)
                ..addColumns([somme])
                ..where(mouvements.produitId.equals(p.id)))
              .getSingle();
          if ((ligne.read(somme) ?? 0) < quantite) {
            throw StateError('Stock insuffisant : ${p.nom}');
          }
          await into(lignesVente).insert(LignesVenteCompanion.insert(
              id: const Uuid().v4(),
              venteId: venteId,
              produitId: p.id,
              quantite: quantite,
              prixVente: p.prixVente,
              prixAchat: p.prixAchat,
              remise: Value(p.remise(quantite))));
          await ajouterMouvement(p.id, -quantite, motif: 'Vente');
        }
      });

  Future<void> modifierProduit(
          String id, String nom, int achat, int vente, int seuil) =>
      (update(produits)..where((p) => p.id.equals(id))).write(ProduitsCompanion(
          nom: Value(nom),
          prixAchat: Value(achat),
          prixVente: Value(vente),
          seuil: Value(seuil),
          maj: Value(DateTime.now().millisecondsSinceEpoch)));

  /// Rien n'est effacé : on ajoute une écriture inverse.
  Future<void> annulerVente(Vente v) => transaction(() async {
        final marque = 'Annulation:${v.id}';
        final deja = await (select(ventes)
              ..where((x) => x.paiement.equals(marque)))
            .get();
        if (deja.isNotEmpty) throw StateError('Vente déjà annulée.');
        if (v.paiement == 'Crédit') {
          throw StateError('Ancienne vente à crédit : annulation impossible.');
        }
        final id = const Uuid().v4();
        await into(ventes).insert(VentesCompanion.insert(
            id: id, total: -v.total, paiement: marque));
        final lignes = await (select(lignesVente)
              ..where((l) => l.venteId.equals(v.id)))
            .get();
        for (final l in lignes) {
          await into(lignesVente).insert(LignesVenteCompanion.insert(
              id: const Uuid().v4(),
              venteId: id,
              produitId: l.produitId,
              quantite: -l.quantite,
              prixVente: l.prixVente,
              prixAchat: l.prixAchat,
              remise: Value(-l.remise)));
          await ajouterMouvement(l.produitId, l.quantite, motif: 'Annulation');
        }
        if (v.paiement.startsWith('Crédit:')) {
          await ajouterDette(v.paiement.substring(7), -v.total);
        }
      });

  Future<void> ajouterDepense(String motif, int montant) =>
      into(depenses).insert(DepensesCompanion.insert(
          id: const Uuid().v4(), motif: motif, montant: montant));

  Future<void> associerCode(String id, String code) =>
      (update(produits)..where((p) => p.id.equals(id))).write(ProduitsCompanion(
          codeBarres: Value(code),
          maj: Value(DateTime.now().millisecondsSinceEpoch)));

  Future<void> reglerUnites(
          String id, String unite, String paquet, int contenance,
          int prixGros) =>
      (update(produits)..where((p) => p.id.equals(id))).write(ProduitsCompanion(
          unite: Value(unite),
          paquet: Value(paquet),
          contenance: Value(contenance),
          prixGros: Value(prixGros),
          maj: Value(DateTime.now().millisecondsSinceEpoch)));

  Future<void> ajouterClient(String nom, String telephone) =>
      into(clients).insert(ClientsCompanion.insert(
          id: const Uuid().v4(), nom: nom, telephone: telephone));

  Future<void> ajouterDette(String clientId, int montant) =>
      into(dettes).insert(DettesCompanion.insert(
          id: const Uuid().v4(), clientId: clientId, montant: montant));

  Stream<List<LigneClient>> suivreClients() {
    final total = dettes.montant.sum();
    final requete = select(clients).join([
      leftOuterJoin(dettes, dettes.clientId.equalsExp(clients.id),
          useColumns: false),
    ])
      ..addColumns([total])
      ..groupBy([clients.id])
      ..orderBy([OrderingTerm.asc(clients.nom)]);
    return requete.watch().map((lignes) => [
          for (final l in lignes)
            (client: l.readTable(clients), dette: l.read(total) ?? 0),
        ]);
  }

  Stream<List<LigneStock>> suivreStock() {
    final total = mouvements.quantite.sum();
    final requete = select(produits).join([
      leftOuterJoin(mouvements, mouvements.produitId.equalsExp(produits.id),
          useColumns: false),
    ])
      ..addColumns([total])
      ..groupBy([produits.id])
      ..orderBy([OrderingTerm.asc(produits.nom)]);
    return requete.watch().map((lignes) => [
          for (final l in lignes)
            (produit: l.readTable(produits), stock: l.read(total) ?? 0),
        ]);
  }

  Future<void> ajouterProduit(
          String nom, int achat, int vente, int quantite) =>
      transaction(() async {
        final id = const Uuid().v4();
        await into(produits).insert(ProduitsCompanion.insert(
            id: id, nom: nom, prixAchat: achat, prixVente: vente));
        await ajouterMouvement(id, quantite, motif: 'Stock initial');
      });

  Future<void> ajouterMouvement(String produitId, int quantite,
          {String motif = ''}) =>
      into(mouvements).insert(MouvementsCompanion.insert(
          id: const Uuid().v4(),
          produitId: produitId,
          quantite: quantite,
          motif: Value(motif)));
}

final databaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final stockProvider = StreamProvider<List<LigneStock>>(
    (ref) => ref.watch(databaseProvider).suivreStock());

final clientsProvider = StreamProvider<List<LigneClient>>(
    (ref) => ref.watch(databaseProvider).suivreClients());

extension PrixDeGros on Produit {
  /// Montant retiré pour chaque lot complet vendu au prix de gros.
  int remise(int quantite) {
    final ecart = contenance * prixVente - prixGros;
    if (prixGros <= 0 || contenance <= 1 || ecart <= 0) return 0;
    return (quantite ~/ contenance) * ecart;
  }
}
FIN_FICHIER

cat > lib/features/produits/unites.dart <<'FIN_FICHIER'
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
FIN_FICHIER

cat > lib/features/factures/recu.dart <<'FIN_FICHIER'
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shared_preferences/shared_preferences.dart';

typedef Article = ({String nom, int quantite, int prix, int remise});

Future<void> partagerRecu(
    List<Article> articles, String paiement, DateTime date) async {
  final total = articles.fold<int>(0, (s, a) => s + a.prix * a.quantite - a.remise);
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
          for (final a in articles) ...[
            pw.Row(children: [
              pw.Expanded(child: pw.Text('${a.quantite} x ${a.nom}')),
              pw.Text('${a.quantite * a.prix} Ar'),
            ]),
            if (a.remise != 0) pw.Text('  Prix de gros : -${a.remise} Ar'),
          ],
          pw.Divider(),
          pw.Text('Total : $total Ar',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
          pw.Text('Paiement : $paiement'),
        ],
      ),
    ));
  await Printing.sharePdf(bytes: await doc.save(), filename: 'recu.pdf');
}
FIN_FICHIER

cat > lib/features/ventes/ventes_page.dart <<'FIN_FICHIER'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/format.dart';
import '../../core/langue.dart';
import '../abonnement/abonnement.dart';
import '../factures/recu.dart';
import '../produits/saisie.dart';
import '../scanner/scanner_page.dart';

class VentesPage extends ConsumerStatefulWidget {
  const VentesPage({super.key});

  @override
  ConsumerState<VentesPage> createState() => _VentesPageState();
}

class _VentesPageState extends ConsumerState<VentesPage> {
  final _panier = <String, int>{};
  bool _enCours = false;
  String _recherche = '';

  void _changer(String id, int delta) => setState(() {
        final n = (_panier[id] ?? 0) + delta;
        n > 0 ? _panier[id] = n : _panier.remove(id);
      });

  Future<void> _encaisser(String paiement, {String? clientId}) async {
    setState(() => _enCours = true);
    if (!await accesValide()) {
      if (!mounted) return;
      setState(() => _enCours = false);
      await Navigator.push(context,
          MaterialPageRoute<void>(builder: (_) => const AbonnementPage()));
      return;
    }
    if (!mounted) return;
    var message = tr('Vente enregistrée');
    // Copie du panier pour le reçu, avant de le vider.
    final articles = <Article>[
      for (final (:produit, stock: _) in ref.read(stockProvider).value ?? <LigneStock>[])
        if (_panier.containsKey(produit.id))
          (
            nom: produit.nom,
            quantite: _panier[produit.id]!,
            prix: produit.prixVente,
            remise: produit.remise(_panier[produit.id]!),
          ),
    ];
    SnackBarAction? action;
    try {
      await ref.read(databaseProvider).encaisser({..._panier}, paiement, clientId: clientId);
      _panier.clear();
      final date = DateTime.now();
      action = SnackBarAction(
          label: tr('Reçu'),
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

  Future<void> _scanner(List<LigneStock> lignes) async {
    final code = await Navigator.push<String>(context,
        MaterialPageRoute(builder: (_) => const ScannerPage()));
    if (code == null || !mounted) return;
    var trouve =
        lignes.where((l) => l.produit.codeBarres == code).firstOrNull;
    if (trouve == null) {
      // Code inconnu : on l'associe une fois pour toutes à un produit.
      trouve = await showDialog<LigneStock>(
        context: context,
        builder: (context) => SimpleDialog(
          title: const Text('Code inconnu. Quel produit est-ce ?'),
          children: [
            for (final l in lignes)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, l),
                child: Text(l.produit.nom),
              ),
          ],
        ),
      );
      if (trouve == null || !mounted) return;
      await ref.read(databaseProvider).associerCode(trouve.produit.id, code);
      if (!mounted) return;
    }
    final id = trouve.produit.id;
    if ((_panier[id] ?? 0) < trouve.stock) {
      _changer(id, 1);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Stock insuffisant : ${trouve.produit.nom}')));
    }
  }

  Future<void> _aCredit() async {
    final clients = ref.read(clientsProvider).value ?? <LigneClient>[];
    if (clients.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(tr('Ajoutez d’abord un client dans l’onglet Clients.'))));
      return;
    }
    final id = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(tr('Crédit pour quel client ?')),
        children: [
          for (final (:client, :dette) in clients)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, client.id),
              child: Text('${client.nom} (${tr('doit')} $dette Ar)'),
            ),
        ],
      ),
    );
    if (id != null && mounted) await _encaisser('Crédit', clientId: id);
  }

  Future<void> _panierOuvert(List<LigneStock> lignes) async {
    final mode = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, rafraichir) {
          final articles =
              lignes.where((l) => _panier.containsKey(l.produit.id)).toList();
          void changer(String id, int delta) {
            _changer(id, delta);
            rafraichir(() {});
          }

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (:produit, :stock) in articles)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(produit.nom),
                      subtitle: Text(
                          ar(produit.prixVente * (_panier[produit.id] ?? 0) -
                          produit.remise(_panier[produit.id] ?? 0))),
                      trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconButton(
                            tooltip: tr('Retirer'),
                            icon: const Icon(Icons.remove),
                            onPressed: () => changer(produit.id, -1)),
                        TextButton(
                          onPressed: () async {
                            final n = await saisirNombre(
                                context, 'Quantité', _panier[produit.id]);
                            if (n == null || !context.mounted) return;
                            changer(produit.id,
                                n.clamp(0, stock) - (_panier[produit.id] ?? 0));
                          },
                          child: Text('${_panier[produit.id] ?? 0}'),
                        ),
                        IconButton(
                            tooltip: tr('Ajouter'),
                            icon: const Icon(Icons.add),
                            onPressed: (_panier[produit.id] ?? 0) < stock
                                ? () => changer(produit.id, 1)
                                : null),
                      ]),
                    ),
                  Text('${tr('Total')} : ${ar(_total(lignes))}',
                      style: Theme.of(context).textTheme.headlineSmall),
                  for (final m in ['Espèces', 'Mobile Money', 'Crédit'])
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: FilledButton(
                        onPressed: _panier.isEmpty
                            ? null
                            : () => Navigator.pop(context, m),
                        child: Text(
                            tr(m == 'Crédit' ? 'Vendre à crédit' : m)),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (mode == null || !mounted) return;
    mode == 'Crédit' ? await _aCredit() : await _encaisser(mode);
  }

  int _total(List<LigneStock> lignes) => lignes.fold<int>(
      0, (s, l) => s +
          l.produit.prixVente * (_panier[l.produit.id] ?? 0) -
          l.produit.remise(_panier[l.produit.id] ?? 0));

  @override
  Widget build(BuildContext context) {
    final lignes = ref.watch(stockProvider).value ?? <LigneStock>[];
    ref.watch(clientsProvider); // garde la liste prête
    final visibles = lignes
        .where((l) => l.produit.nom.toLowerCase().contains(_recherche))
        .toList();
    final couleurs = Theme.of(context).colorScheme;
    final nombre = _panier.values.fold<int>(0, (s, n) => s + n);
    return Scaffold(
      appBar: AppBar(title: Text(tr('Nouvelle vente'))),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(children: [
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search),
                    hintText: tr('Chercher un produit')),
                onChanged: (t) =>
                    setState(() => _recherche = t.toLowerCase()),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              tooltip: 'Scanner',
              iconSize: 32,
              icon: const Icon(Icons.qr_code_scanner),
              onPressed: _enCours ? null : () => _scanner(lignes),
            ),
          ]),
        ),
        Expanded(
          child: visibles.isEmpty
              ? Center(
                  child: Text(lignes.isEmpty
                      ? 'Ajoutez vos produits dans l’onglet Stock.'
                      : 'Aucun produit trouvé.'))
              : GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 200,
                    mainAxisExtent:
                        MediaQuery.textScalerOf(context).scale(136),
                  ),
                  itemCount: visibles.length,
                  itemBuilder: (context, i) {
                    final (:produit, :stock) = visibles[i];
                    final n = _panier[produit.id] ?? 0;
                    return Card(
                      color: n > 0 ? couleurs.primaryContainer : null,
                      clipBehavior: Clip.antiAlias,
                      child: InkWell(
                        onTap: !_enCours && n < stock
                            ? () => _changer(produit.id, 1)
                            : null,
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(produit.nom,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),
                              const Spacer(),
                              Text('${ar(produit.prixVente)} / ${produit.unite}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style:
                                      Theme.of(context).textTheme.titleMedium),
                              Text(
                                stock <= 0
                                    ? 'Rupture'
                                    : '${tr('stock')} : $stock ${produit.unite}'
                                        '${n > 0 ? '  ×$n' : ''}',
                                style: TextStyle(
                                    color: stock <= produit.seuil
                                        ? couleurs.error
                                        : null),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
        if (nombre > 0)
          Padding(
            padding: const EdgeInsets.all(12),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _enCours ? null : () => _panierOuvert(lignes),
                child: Text(
                    '${tr('Encaisser')} ($nombre) : ${ar(_total(lignes))}'),
              ),
            ),
          ),
      ]),
    );
  }
}
FIN_FICHIER

cat > lib/features/historique/historique_page.dart <<'FIN_FICHIER'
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
    return Scaffold(
      appBar: AppBar(title: const Text('Historique')),
      body: ventes.isEmpty
          ? const Center(child: Text('Aucune vente pour l’instant.'))
          : ListView(children: [
              for (final v in ventes)
                ListTile(
                  leading: Icon(v.total < 0 || annulees.contains(v.id)
                      ? Icons.cancel_outlined
                      : Icons.receipt_long),
                  title: Text(ar(v.total)),
                  subtitle: Text(
                      '${_quand(v.date)}, ${v.paiement.split(':').first}'
                      '${annulees.contains(v.id) ? ' (annulée)' : ''}'),
                  onTap: () => _detail(context, ref, v),
                ),
            ]),
    );
  }
}
FIN_FICHIER

cat > lib/features/rapports/rapports_page.dart <<'FIN_FICHIER'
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
FIN_FICHIER

cat > lib/features/caisse/caisse_page.dart <<'FIN_FICHIER'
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
FIN_FICHIER
dart run build_runner build
flutter analyze || true
echo "Etape 18 appliquee. Executez supabase/etape18.sql dans Supabase."
