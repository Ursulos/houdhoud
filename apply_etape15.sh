#!/usr/bin/env bash
set -e
[ -f lib/features/produits/fiche_page.dart ] || { echo "Appliquez l etape 14, depuis le dossier houdhoud."; exit 1; }
mkdir -p supabase

cat > supabase/etape15.sql <<'FIN_FICHIER'
-- A executer une fois dans SQL Editor
alter table produits
  add column unite text not null default 'pièce',
  add column paquet text not null default '',
  add column contenance bigint not null default 1;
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
  int get schemaVersion => 8;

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
            0, (s, p) => s + p.prixVente * panier[p.id]!);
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
              prixAchat: p.prixAchat));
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
              prixAchat: l.prixAchat));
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
          String id, String unite, String paquet, int contenance) =>
      (update(produits)..where((p) => p.id.equals(id))).write(ProduitsCompanion(
          unite: Value(unite),
          paquet: Value(paquet),
          contenance: Value(contenance),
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
  await db.reglerUnites(p.id, unite, paquet, n < 1 ? 1 : n);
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

cat > lib/features/produits/fiche_page.dart <<'FIN_FICHIER'
import 'package:drift/drift.dart' hide Column, Table;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/format.dart';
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
                          ar(produit.prixVente * (_panier[produit.id] ?? 0))),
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
      0, (s, l) => s + l.produit.prixVente * (_panier[l.produit.id] ?? 0));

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
dart run build_runner build
flutter analyze || true
echo "Etape 15 appliquee. Executez supabase/etape15.sql dans Supabase."
