#!/usr/bin/env bash
set -e
[ -f lib/core/theme.dart ] || { echo "Appliquez l etape 28, depuis le dossier houdhoud."; exit 1; }

cat > lib/core/theme.dart <<'FIN_DART'
import 'package:flutter/material.dart';

import 'logo.dart';

const fond = Color(0xFF151021);
const _carte = Color(0xFF261D38);
const _fonce = Color(0xFF322648);
const lilas = Color(0xFFD6A6FF);
const creme = Color(0xFFFBE2B4);
const _rose = Color(0xFFFF9DB0);

ThemeData themeHoudhoud() {
  final couleurs = ColorScheme.fromSeed(
          seedColor: violet, brightness: Brightness.dark)
      .copyWith(
    primary: lilas,
    onPrimary: fond,
    primaryContainer: violet,
    onPrimaryContainer: Colors.white,
    secondaryContainer: violet,
    tertiary: creme,
    onSecondaryContainer: Colors.white,
    surface: fond,
    onSurface: Colors.white,
    onSurfaceVariant: const Color(0xFFB9AECB),
    surfaceContainerLowest: _carte,
    surfaceContainerLow: _carte,
    surfaceContainer: _fonce,
    surfaceContainerHigh: _fonce,
    surfaceContainerHighest: _fonce,
    outline: const Color(0xFF6A5A85),
    outlineVariant: const Color(0xFF3A2D52),
    error: _rose,
  );
  final base = ThemeData(colorScheme: couleurs);
  TextStyle? gras(TextStyle? s, [FontWeight w = FontWeight.w600]) =>
      s?.copyWith(fontWeight: w);
  final t = base.textTheme;
  final forme =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
  const libelle = TextStyle(fontSize: 16, fontWeight: FontWeight.w800);

  return base.copyWith(
    scaffoldBackgroundColor: fond,
    chipTheme: const ChipThemeData(
        shape: StadiumBorder(), side: BorderSide.none,
        backgroundColor: _carte, selectedColor: violet, showCheckmark: false),
    listTileTheme: ListTileThemeData(
        tileColor: _carte,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: fond, width: 4))),
    textTheme: t.copyWith(
      bodyLarge: gras(t.bodyLarge),
      bodyMedium: gras(t.bodyMedium),
      bodySmall: gras(t.bodySmall),
      titleMedium: gras(t.titleMedium, FontWeight.w800),
      titleLarge: gras(t.titleLarge, FontWeight.w900),
      headlineSmall: gras(t.headlineSmall, FontWeight.w900),
      headlineMedium: gras(t.headlineMedium, FontWeight.w900),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: fond,
      foregroundColor: Colors.white,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _carte,
      border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(18)),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: violet,
            foregroundColor: Colors.white,
            minimumSize: const Size(64, 56),
            shape: forme,
            textStyle: libelle)),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: libelle)),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: violet, foregroundColor: Colors.white),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: _carte,
      indicatorColor: violet,
      iconTheme: WidgetStateProperty.fromMap({
        WidgetState.selected: IconThemeData(color: Colors.white),
        WidgetState.any: IconThemeData(color: Color(0xFFB9AECB)),
      }),
    ),
  );
}
FIN_DART

cat > lib/features/ventes/resume.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/format.dart';
import '../../core/logo.dart';
import '../../core/role.dart';
import '../rapports/rapports_page.dart';

const _degrade = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFA23BE8), violet, Color(0xFF52068A)]);

/// Carte arrondie d'un produit ; en dégradé quand il est au panier.
class Tuile extends StatelessWidget {
  const Tuile({super.key, required this.active, required this.child});
  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(5),
        child: Material(
          color: Theme.of(context).colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(22),
          clipBehavior: Clip.antiAlias,
          child: Ink(
              decoration:
                  BoxDecoration(gradient: active ? _degrade : null),
              child: child),
        ),
      );
}

class Resume extends ConsumerWidget {
  const Resume({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final lignes = ref
            .watch(rapportProvider(DateTime(now.year, now.month, now.day)))
            .value ??
        <LigneRapport>[];
    final total = lignes.fold<int>(0,
        (s, l) => s + l.ligne.quantite * l.ligne.prixVente - l.ligne.remise);
    final bas = (ref.watch(stockProvider).value ?? <LigneStock>[])
        .where((l) => l.stock <= l.produit.seuil)
        .length;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          gradient: _degrade, borderRadius: BorderRadius.circular(26)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (!estEmploye.value) ...[
          const Text('Ventes du jour'),
          Text(ar(total),
              style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900)),
        ],
        Text('$bas produit(s) à racheter',
            style: TextStyle(color: Theme.of(context).colorScheme.tertiary)),
      ]),
    );
  }
}
FIN_DART

cat > lib/features/ventes/ventes_page.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/format.dart';
import '../../core/langue.dart';
import '../../core/logo.dart';
import 'resume.dart';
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
  int _filtre = 0;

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
        .where((l) =>
            l.produit.nom.toLowerCase().contains(_recherche) &&
            (_filtre != 1 || l.stock <= l.produit.seuil) &&
            (_filtre != 2 || _panier.containsKey(l.produit.id)))
        .toList();
    final couleurs = Theme.of(context).colorScheme;
    final nombre = _panier.values.fold<int>(0, (s, n) => s + n);
    return Scaffold(
      appBar: AppBar(
          leading: const Padding(padding: EdgeInsets.all(6), child: Logo()),
          title: Text(tr('Nouvelle vente'))),
      body: LayoutBuilder(builder: (context, c) => Column(children: [
        if (c.maxHeight >= 560) const Resume(),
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(spacing: 8, children: [
            for (final (i, nom) in ['Tous', 'Stock bas', 'Au panier'].indexed)
              ChoiceChip(
                  label: Text(nom),
                  selected: _filtre == i,
                  onSelected: (_) => setState(() => _filtre = i)),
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
                    return Tuile(
                      active: n > 0,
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
      ])),
    );
  }
}
FIN_DART
flutter analyze || true
echo "Etape 29 appliquee."
