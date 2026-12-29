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
