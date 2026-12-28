#!/usr/bin/env bash
set -e
[ -f lib/features/historique/historique_page.dart ] || { echo "Appliquez l etape 9, depuis le dossier houdhoud."; exit 1; }
mkdir -p lib/features/caisse supabase

cat > supabase/etape10.sql <<'FIN_FICHIER'
-- A executer une fois dans SQL Editor
create table depenses (
  user_id uuid not null default auth.uid() references auth.users,
  id text not null,
  motif text not null,
  montant bigint not null,
  date bigint not null,
  primary key (user_id, id)
);
alter table depenses enable row level security;
grant select, insert on depenses to authenticated;
create policy "lire" on depenses for select to authenticated using ((select auth.uid()) = user_id);
create policy "ajouter" on depenses for insert to authenticated with check ((select auth.uid()) = user_id);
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
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(ventes);
            await m.createTable(lignesVente);
          }
          if (from < 4) await m.addColumn(produits, produits.maj);
          if (from < 5) await m.createTable(depenses);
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

cat > lib/core/sync/sync.dart <<'FIN_FICHIER'
import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../database/database.dart';

/// Toutes les tables ne font qu'ajouter des lignes : on fusionne sans conflit.
/// A revoir avant de permettre la modification ou la suppression.
Future<void> synchroniser(AppDatabase db) async {
  final serveur = Supabase.instance.client;
  const noms = [
    'produits', 'mouvements', 'ventes', 'lignes_vente', 'clients', 'dettes', 'depenses',
  ];
  for (final nom in noms) {
    final table = db.allTables.firstWhere((t) => t.actualTableName == nom);

    Future<void> envoyer() async {
    final locales = await db.customSelect('SELECT * FROM $nom').get();
    for (var i = 0; i < locales.length; i += 500) {
      await serveur.from(nom).upsert(
          [for (final l in locales.skip(i).take(500)) l.data],
          onConflict: 'user_id,id', ignoreDuplicates: nom != 'produits');
    }
    }

    // Les produits peuvent changer : on reçoit d'abord, le plus récent gagne.
    if (nom != 'produits') await envoyer();

    // Réception, par pages
    var debut = 0;
    while (true) {
      final page =
          await serveur.from(nom).select().order('id').range(debut, debut + 499);
      if (page.isEmpty) break;
      await db.transaction(() async {
        for (final ligne in page) {
          final l = {...ligne}..remove('user_id');
          final suite = nom == 'produits'
              ? ' ON CONFLICT(id) DO UPDATE SET '
                  '${l.keys.map((k) => '$k=excluded.$k').join(',')} '
                  'WHERE excluded.maj > produits.maj'
              : ' ON CONFLICT DO NOTHING';
          await db.customInsert(
            'INSERT INTO $nom (${l.keys.join(',')}) '
            'VALUES (${List.filled(l.length, '?').join(',')})$suite',
            variables: [for (final v in l.values) Variable<Object>(v as Object)],
            updates: {table},
          );
        }
      });
      debut += page.length;
    }
    if (nom == 'produits') await envoyer();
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
      chiffre += ligne.quantite * ligne.prixVente;
      benefice += ligne.quantite * (ligne.prixVente - ligne.prixAchat);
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
                l.ligne.quantite * (l.ligne.prixVente - l.ligne.prixAchat));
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
echo "Etape 10 appliquee. Executez supabase/etape10.sql dans Supabase."
