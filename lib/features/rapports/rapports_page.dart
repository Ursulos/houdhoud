import 'package:drift/drift.dart' hide Column, Table;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/format.dart';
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

typedef _Vendu = ({LigneVente ligne, Vente vente, String nom});

final _periodeProvider = StreamProvider.autoDispose
    .family<List<_Vendu>, DateTimeRange>((ref, p) {
  final db = ref.watch(databaseProvider);
  final f = p.end;
  final q = db.select(db.lignesVente).join([
    innerJoin(db.ventes, db.ventes.id.equalsExp(db.lignesVente.venteId)),
    innerJoin(db.produits, db.produits.id.equalsExp(db.lignesVente.produitId)),
  ])
    ..where(db.ventes.date.isBiggerOrEqualValue(p.start) &
        db.ventes.date.isSmallerThanValue(DateTime(f.year, f.month, f.day + 1)));
  return q.watch().map((res) => [
        for (final r in res)
          (
            ligne: r.readTable(db.lignesVente),
            vente: r.readTable(db.ventes),
            nom: r.readTable(db.produits).nom,
          ),
      ]);
});

class _Bilan {
  _Bilan(List<_Vendu> lignes) {
    final tickets = <String, int>{};
    for (final (:ligne, :vente, :nom) in lignes) {
      final montant = ligne.quantite * ligne.prixVente - ligne.remise;
      total += montant;
      benefice += montant - ligne.quantite * ligne.prixAchat;
      tickets[vente.id] = vente.total < 0 ? -1 : 1;
      void ajouter(Map<String, int> m, String cle) =>
          m[cle] = (m[cle] ?? 0) + montant;
      ajouter(produits, nom);
      ajouter(vendeurs, vente.vendeur.isEmpty ? 'Non précisé' : vente.vendeur);
      ajouter(modes, vente.paiement.split(':').first);
      ajouter(jours, '${vente.date.day}/${vente.date.month}');
    }
    ventes = tickets.values.fold(0, (s, n) => s + n);
  }
  int total = 0, benefice = 0, ventes = 0;
  final produits = <String, int>{}, vendeurs = <String, int>{};
  final modes = <String, int>{}, jours = <String, int>{};
  int get panier => ventes > 0 ? total ~/ ventes : 0;
}

DateTimeRange _derniers(int n) {
  final t = DateTime.now();
  return DateTimeRange(
      start: DateTime(t.year, t.month, t.day - n + 1),
      end: DateTime(t.year, t.month, t.day));
}

String _texte(DateTimeRange p) =>
    '${p.start.day}/${p.start.month}/${p.start.year} au '
    '${p.end.day}/${p.end.month}/${p.end.year}';

class RapportsPage extends ConsumerStatefulWidget {
  const RapportsPage({super.key});

  @override
  ConsumerState<RapportsPage> createState() => _RapportsPageState();
}

class _RapportsPageState extends ConsumerState<RapportsPage> {
  DateTimeRange? _a, _b;
  bool _comparer = false;

  Future<DateTimeRange?> _choisir(DateTimeRange actuel) => showDateRangePicker(
      context: context,
      initialDateRange: actuel,
      firstDate: DateTime(2025),
      lastDate: DateTime.now());

  @override
  Widget build(BuildContext context) {
    final a = _a ?? _derniers(7);
    // Par défaut : la période de même durée juste avant.
    final jours = DateUtils.dateOnly(a.end)
            .difference(a.start)
            .inHours ~/ 24 + 1;
    final avant = DateTimeRange(
        start: DateTime(a.start.year, a.start.month, a.start.day - jours),
        end: DateTime(a.start.year, a.start.month, a.start.day - 1));
    final b = _b ?? avant;
    final x = _Bilan(ref.watch(_periodeProvider(a)).value ?? []);
    final y = _Bilan(
        _comparer ? ref.watch(_periodeProvider(b)).value ?? [] : <_Vendu>[]);
    final theme = Theme.of(context);

    Widget chiffre(String titre, int valeur, int ancien, {bool argent = true}) {
      final ecart = ancien > 0
          ? '${valeur >= ancien ? '+' : ''}'
              '${((valeur - ancien) * 100 / ancien).round()} %'
          : 'pas de base';
      return ListTile(
        title: Text(titre),
        subtitle: _comparer
            ? Text('Avant : ${argent ? ar(ancien) : ancien} ($ecart)')
            : null,
        trailing: Text(argent ? ar(valeur) : '$valeur',
            style: theme.textTheme.titleLarge),
      );
    }

    List<Widget> barres(String titre, Map<String, int> m,
        [Map<String, int>? autre, bool trier = true]) {
      final e = m.entries.toList();
      if (trier) e.sort((p, q) => q.value.compareTo(p.value));
      final max = e.fold<int>(1, (s, v) => v.value > s ? v.value : s);
      return [
        Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
            child: Text(titre, style: theme.textTheme.titleMedium)),
        for (final v in e.take(trier ? 8 : 62))
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 5),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('${v.key} : ${ar(v.value)}'
                  '${_comparer && autre != null ? ' (avant ${ar(autre[v.key] ?? 0)})' : ''}'),
              const SizedBox(height: 4),
              LinearProgressIndicator(
                  value: (v.value / max).clamp(0.0, 1.0),
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(8)),
            ]),
          ),
      ];
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Analyses'), actions: [
        TextButton(
          onPressed: () => Navigator.push(context,
              MaterialPageRoute<void>(builder: (_) => const CaissePage())),
          child: const Text('Caisse'),
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(12), children: [
        Wrap(spacing: 8, children: [
          for (final (nom, p) in [
            ('Aujourd’hui', _derniers(1)),
            ('7 jours', _derniers(7)),
            ('30 jours', _derniers(30)),
          ])
            ChoiceChip(
                label: Text(nom),
                selected: a == p,
                onSelected: (_) => setState(() {
                      _a = p;
                      _b = null;
                    })),
          ActionChip(
              avatar: const Icon(Icons.calendar_month),
              label: const Text('Dates'),
              onPressed: () async {
                final p = await _choisir(a);
                if (p != null && mounted) {
                  setState(() {
                    _a = p;
                    _b = null;
                  });
                }
              }),
        ]),
        Padding(padding: const EdgeInsets.all(8), child: Text(_texte(a))),
        SwitchListTile(
            title: const Text('Comparer'),
            subtitle: _comparer ? Text('avec ${_texte(b)}') : null,
            value: _comparer,
            onChanged: (v) => setState(() => _comparer = v)),
        if (_comparer)
          TextButton.icon(
              icon: const Icon(Icons.edit_calendar),
              label: const Text('Choisir l’autre période'),
              onPressed: () async {
                final p = await _choisir(b);
                if (p != null && mounted) setState(() => _b = p);
              }),
        chiffre('Ventes', x.total, y.total),
        chiffre('Bénéfice brut', x.benefice, y.benefice),
        chiffre('Nombre de ventes', x.ventes, y.ventes, argent: false),
        chiffre('Panier moyen', x.panier, y.panier),
        ...barres('Par vendeur', x.vendeurs, y.vendeurs),
        ...barres('Produits les plus vendus', x.produits, y.produits),
        ...barres('Par mode de paiement', x.modes, y.modes),
        if (jours <= 62) ...barres('Jour par jour', x.jours, null, false),
      ]),
    );
  }
}
