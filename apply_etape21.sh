#!/usr/bin/env bash
set -e
[ -f lib/features/achats/achats_page.dart ] || { echo "Appliquez d abord l etape 19, depuis le dossier houdhoud."; exit 1; }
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
        const Padding(
          padding: EdgeInsets.all(24),
          child: Text('powered by Parallelium', textAlign: TextAlign.center),
        ),
      ]),
    );
  }
}
FIN_DART
flutter analyze || true
echo "Etape 21 appliquee."
