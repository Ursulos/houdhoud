import 'package:flutter/material.dart';

import '../../core/langue.dart';
import '../../core/logo.dart';
import '../../core/role.dart';
import '../equipe/equipe_page.dart';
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
        Container(
          color: encre,
          padding: const EdgeInsets.all(24),
          child: const Column(children: [
            Logo(taille: 140),
            Text('houdhoud',
                style: TextStyle(color: Colors.white, fontSize: 28)),
          ]),
        ),
        if (!estEmploye.value)
        entree(Icons.shopping_cart, 'À racheter', const AchatsPage()),
        if (!estEmploye.value)
        entree(Icons.history, 'Historique des ventes', const HistoriquePage()),
        if (!estEmploye.value)
        entree(Icons.savings, 'Caisse du jour', const CaissePage()),
        entree(Icons.group, 'Équipe', const EquipePage()),
        entree(Icons.storefront, 'Mon commerce', const ReglagesPage()),
        entree(Icons.sync, 'Compte et synchronisation', const ComptePage()),
        if (!estEmploye.value)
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
