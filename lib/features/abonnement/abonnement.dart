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
