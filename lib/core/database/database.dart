import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../role.dart';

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
  TextColumn get vendeur => text().withDefault(const Constant(''))();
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
  int get schemaVersion => 10;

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
          if (from >= 2 && from < 10) {
            await m.addColumn(ventes, ventes.vendeur);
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
            paiement: clientId == null ? paiement : 'Crédit:$clientId',
            vendeur: Value(nomVendeur())));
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
            id: id,
            total: -v.total,
            paiement: marque,
            vendeur: Value(nomVendeur())));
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
