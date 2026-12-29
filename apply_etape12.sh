#!/usr/bin/env bash
set -e
[ -f lib/core/langue.dart ] || { echo "Appliquez l etape 11, depuis le dossier houdhoud."; exit 1; }
mkdir -p lib/features/scanner supabase

cat > supabase/etape12.sql <<'FIN_FICHIER'
-- A executer une fois dans SQL Editor
alter table produits add column code_barres text not null default '';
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
  IntColumn get maj => integer().withDefault(const Constant(0))();

  @override
  Set<Column> get primaryKey => {id};
}

/// Chaque entrée (+) ou sortie (-) de stock.
class Mouvements extends Table {
  TextColumn get id => text()();
  TextColumn get produitId => text().references(Produits, #id)();
  IntColumn get quantite => integer()();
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
  int get schemaVersion => 6;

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
          await ajouterMouvement(p.id, -quantite);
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
          await ajouterMouvement(l.produitId, l.quantite);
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
        await ajouterMouvement(id, quantite);
      });

  Future<void> ajouterMouvement(String produitId, int quantite) =>
      into(mouvements).insert(MouvementsCompanion.insert(
          id: const Uuid().v4(), produitId: produitId, quantite: quantite));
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

cat > lib/features/ventes/ventes_page.dart <<'FIN_FICHIER'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/langue.dart';
import '../abonnement/abonnement.dart';
import '../factures/recu.dart';
import '../historique/historique_page.dart';
import '../reglages/reglages_page.dart';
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

  @override
  Widget build(BuildContext context) {
    final lignes = ref.watch(stockProvider).value ?? [];
    final total = lignes.fold<int>(
        0, (s, l) => s + l.produit.prixVente * (_panier[l.produit.id] ?? 0));
    ref.watch(clientsProvider); // garde la liste prête
    final actif = _panier.isNotEmpty && !_enCours;
    return Scaffold(
      appBar: AppBar(title: Text(tr('Nouvelle vente')), actions: [
        TextButton(
          onPressed: changerLangue,
          child: Text(enMalgache.value ? 'FR' : 'MG'),
        ),
        IconButton(
          tooltip: 'Historique des ventes',
          icon: const Icon(Icons.history),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const HistoriquePage())),
        ),
        IconButton(
          tooltip: 'Abonnement',
          icon: const Icon(Icons.workspace_premium),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const AbonnementPage())),
        ),
        IconButton(
          tooltip: 'Réglages du commerce',
          icon: const Icon(Icons.settings),
          onPressed: () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const ReglagesPage())),
        ),
      ]),
      body: ListView(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: tr('Chercher un produit')),
            onChanged: (t) => setState(() => _recherche = t.toLowerCase()),
          ),
        ),
        for (final (:produit, :stock) in lignes.where(
            (l) => l.produit.nom.toLowerCase().contains(_recherche)))
          ListTile(
            title: Text(produit.nom),
            subtitle: Text('${produit.prixVente} Ar, ${tr('stock')} : $stock'),
            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              IconButton(
                tooltip: tr('Retirer'),
                icon: const Icon(Icons.remove),
                onPressed: _enCours || !_panier.containsKey(produit.id)
                    ? null
                    : () => _changer(produit.id, -1),
              ),
              Text('${_panier[produit.id] ?? 0}'),
              IconButton(
                tooltip: tr('Ajouter'),
                icon: const Icon(Icons.add),
                onPressed: _enCours || (_panier[produit.id] ?? 0) >= stock
                    ? null
                    : () => _changer(produit.id, 1),
              ),
            ]),
          ),
      ]),
      floatingActionButton: FloatingActionButton(
        tooltip: 'Scanner',
        onPressed: _enCours ? null : () => _scanner(lignes),
        child: const Icon(Icons.qr_code_scanner),
      ),
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text('${tr('Total')} : $total Ar',
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Row(children: [
            for (final mode in ['Espèces', 'Mobile Money'])
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilledButton(
                    onPressed: actif ? () => _encaisser(mode) : null,
                    child: Text(tr(mode)),
                  ),
                ),
              ),
          ]),
          TextButton(
            onPressed: actif ? _aCredit : null,
            child: Text(tr('Vendre à crédit')),
          ),
        ]),
      ),
    );
  }
}
FIN_FICHIER

cat > lib/features/scanner/scanner_page.dart <<'FIN_FICHIER'
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Renvoie le premier code lu.
class ScannerPage extends StatefulWidget {
  const ScannerPage({super.key});

  @override
  State<ScannerPage> createState() => _ScannerPageState();
}

class _ScannerPageState extends State<ScannerPage> {
  bool _lu = false;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Scanner')),
        body: MobileScanner(
          onDetect: (capture) {
            for (final b in capture.barcodes) {
              final code = b.rawValue;
              if (!_lu && code != null && code.isNotEmpty) {
                _lu = true;
                Navigator.pop(context, code);
              }
            }
          },
        ),
      );
}
FIN_FICHIER
flutter pub add mobile_scanner
dart run build_runner build
flutter analyze || true
echo "Etape 12 appliquee. Executez supabase/etape12.sql dans Supabase."
