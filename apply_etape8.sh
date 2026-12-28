#!/usr/bin/env bash
set -e
[ -f lib/features/reglages/reglages_page.dart ] || { echo "Appliquez l etape 7, depuis le dossier houdhoud."; exit 1; }
mkdir -p lib/features/abonnement supabase

cat > supabase/abonnement.sql <<'FIN_FICHIER'
-- A executer une fois dans SQL Editor
create table abonnements (
  user_id uuid primary key references auth.users on delete cascade,
  fin timestamptz not null
);
alter table abonnements enable row level security;
grant select on abonnements to authenticated;
create policy "lire" on abonnements for select to authenticated
  using ((select auth.uid()) = user_id);

-- Pour activer 1 mois apres un paiement (changez l'e-mail) :
-- insert into abonnements (user_id, fin)
--   select id, now() + interval '1 month' from auth.users
--   where email = 'client@exemple.com'
-- on conflict (user_id) do update
--   set fin = greatest(abonnements.fin, now()) + interval '1 month';
FIN_FICHIER

cat > lib/features/abonnement/abonnement.dart <<'FIN_FICHIER'
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../compte/compte_page.dart' show supabaseConfigure;

const essai = Duration(days: 14);

/// Fin de l'accès. Le serveur n'est consulté que si [actualiser] est vrai.
Future<DateTime> finAcces({bool actualiser = false}) async {
  final prefs = SharedPreferencesAsync();
  var debut = DateTime.tryParse(await prefs.getString('essai_debut') ?? '');
  if (debut == null) {
    debut = DateTime.now();
    await prefs.setString('essai_debut', debut.toIso8601String());
  }
  final user =
      supabaseConfigure ? Supabase.instance.client.auth.currentUser : null;
  if (user == null) return debut.add(essai);

  final cle = 'abo_fin_${user.id}';
  var paye = DateTime.tryParse(await prefs.getString(cle) ?? '');
  if (actualiser) {
    try {
      final ligne = await Supabase.instance.client
          .from('abonnements')
          .select('fin')
          .maybeSingle()
          .timeout(const Duration(seconds: 8));
      paye = ligne == null ? null : DateTime.parse(ligne['fin'] as String);
      await prefs.setString(cle, paye?.toIso8601String() ?? '');
    } catch (_) {
      // Hors ligne : on garde la dernière date connue.
    }
  }
  final finEssai = DateTime.parse(user.createdAt).add(essai);
  return paye != null && paye.isAfter(finEssai) ? paye : finEssai;
}

Future<bool> accesValide() async {
  if ((await finAcces()).isAfter(DateTime.now())) return true;
  return (await finAcces(actualiser: true)).isAfter(DateTime.now());
}

class AbonnementPage extends StatefulWidget {
  const AbonnementPage({super.key});

  @override
  State<AbonnementPage> createState() => _AbonnementPageState();
}

class _AbonnementPageState extends State<AbonnementPage> {
  late Future<DateTime> _fin = finAcces(actualiser: true);

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Abonnement')),
        body: Center(
          child: FutureBuilder<DateTime>(
            future: _fin,
            builder: (context, s) {
              final fin = s.data?.toLocal();
              if (fin == null) return const CircularProgressIndicator();
              final date = '${fin.day}/${fin.month}/${fin.year}';
              return Column(mainAxisSize: MainAxisSize.min, children: [
                Text(fin.isAfter(DateTime.now())
                    ? 'Accès actif jusqu’au $date'
                    : 'Accès expiré depuis le $date'),
                TextButton(
                  onPressed: () => setState(() {
                    _fin = finAcces(actualiser: true);
                  }),
                  child: const Text('Actualiser'),
                ),
              ]);
            },
          ),
        ),
      );
}
FIN_FICHIER

cat > lib/features/ventes/ventes_page.dart <<'FIN_FICHIER'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../abonnement/abonnement.dart';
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
    if (!await accesValide()) {
      if (!mounted) return;
      setState(() => _enCours = false);
      await Navigator.push(context,
          MaterialPageRoute<void>(builder: (_) => const AbonnementPage()));
      return;
    }
    if (!mounted) return;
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
FIN_FICHIER
echo "Etape 8 appliquee. Executez supabase/abonnement.sql dans Supabase."
