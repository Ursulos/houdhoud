#!/usr/bin/env bash
set -e
grep -q "PrixDeGros" lib/core/database/database.dart || { echo "Appliquez l etape 18, depuis le dossier houdhoud."; exit 1; }
mkdir -p lib/features/achats

cat > lib/features/achats/achats_page.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';
import '../../core/format.dart';
import '../rapports/rapports_page.dart';

typedef Achat = ({String texte, int cout});

class AchatsPage extends ConsumerWidget {
  const AchatsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = DateTime.now();
    final debut = DateTime(now.year, now.month, now.day - 13);
    final vendus = <String, int>{};
    for (final l
        in ref.watch(rapportProvider(debut)).value ?? <LigneRapport>[]) {
      vendus[l.ligne.produitId] =
          (vendus[l.ligne.produitId] ?? 0) + l.ligne.quantite;
    }

    final achats = <Achat>[];
    for (final (:produit, :stock)
        in ref.watch(stockProvider).value ?? <LigneStock>[]) {
      if (stock > produit.seuil) continue;
      // Viser deux semaines de ventes, et au moins le double du seuil.
      final vente = vendus[produit.id] ?? 0;
      final cible = vente > produit.seuil * 2 ? vente : produit.seuil * 2;
      var quantite = cible - stock;
      if (quantite <= 0) continue;
      var libelle = '$quantite ${produit.unite}';
      if (produit.contenance > 1 && produit.paquet.isNotEmpty) {
        final lots = (quantite / produit.contenance).ceil();
        quantite = lots * produit.contenance;
        libelle = '$lots ${produit.paquet}';
      }
      achats.add((
        texte: '${produit.nom} : $libelle',
        cout: quantite * produit.prixAchat,
      ));
    }
    final total = achats.fold<int>(0, (s, a) => s + a.cout);

    return Scaffold(
      appBar: AppBar(title: const Text('À racheter')),
      body: achats.isEmpty
          ? const Center(child: Text('Rien à racheter pour l’instant.'))
          : ListView(padding: const EdgeInsets.all(16), children: [
              Text('Budget estimé : ${ar(total)}',
                  style: Theme.of(context).textTheme.headlineSmall),
              for (final a in achats)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(a.texte),
                  trailing: Text(ar(a.cout)),
                ),
              FilledButton.icon(
                icon: const Icon(Icons.copy),
                label: const Text('Copier la liste'),
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(
                      text: achats.map((a) => a.texte).join('\n')));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Liste copiée.')));
                  }
                },
              ),
            ]),
    );
  }
}
FIN_DART

cat > lib/features/plus/plus_page.dart <<'FIN_DART'
import 'package:flutter/material.dart';

import '../../core/langue.dart';
import '../abonnement/abonnement.dart';
import '../achats/achats_page.dart';
import '../caisse/caisse_page.dart';
import '../compte/compte_page.dart';
import '../historique/historique_page.dart';
import '../reglages/reglages_page.dart';

class PlusPage extends StatelessWidget {
  const PlusPage({super.key});

  @override
  Widget build(BuildContext context) {
    Widget entree(IconData icone, String titre, Widget page) => ListTile(
          leading: Icon(icone),
          title: Text(titre),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => Navigator.push(
              context, MaterialPageRoute<void>(builder: (_) => page)),
        );
    return Scaffold(
      appBar: AppBar(title: Text(tr('Plus'))),
      body: ListView(children: [
        entree(Icons.shopping_cart, 'À racheter', const AchatsPage()),
        entree(Icons.history, 'Historique des ventes', const HistoriquePage()),
        entree(Icons.savings, 'Caisse du jour', const CaissePage()),
        entree(Icons.storefront, 'Mon commerce', const ReglagesPage()),
        entree(Icons.sync, 'Compte et synchronisation', const ComptePage()),
        entree(Icons.workspace_premium, 'Abonnement', const AbonnementPage()),
        const ListTile(
          leading: Icon(Icons.language),
          title: Text('Malagasy / Français'),
          onTap: changerLangue,
        ),
      ]),
    );
  }
}
FIN_DART
flutter analyze || true
echo "Etape 19 appliquee."
