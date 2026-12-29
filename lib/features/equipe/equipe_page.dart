import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/database/database.dart';
import '../../core/sync/sync.dart';
import '../compte/compte_page.dart' show supabaseConfigure;

class EquipePage extends ConsumerStatefulWidget {
  const EquipePage({super.key});

  @override
  ConsumerState<EquipePage> createState() => _EquipePageState();
}

class _EquipePageState extends ConsumerState<EquipePage> {
  String _code = '';
  String _info = '';
  List<dynamic> _employes = [];

  @override
  void initState() {
    super.initState();
    _faire(() async {});
  }

  Future<void> _faire(Future<void> Function() action) async {
    if (!supabaseConfigure ||
        Supabase.instance.client.auth.currentUser == null) {
      _info = 'Connectez-vous d’abord dans Compte.';
      return;
    }
    try {
      await action();
      final liste = await Supabase.instance.client.rpc('mes_employes');
      _employes = liste as List<dynamic>;
    } catch (e) {
      _info = 'Échec : $e';
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final sb = supabaseConfigure ? Supabase.instance.client : null;
    return Scaffold(
      appBar: AppBar(title: const Text('Équipe')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Text(_info),
        FilledButton(
          onPressed: () => _faire(() async {
            final code = await sb!.rpc('creer_invitation');
            _info = 'Code pour votre employé (24 h) : $code';
          }),
          child: const Text('Inviter un employé'),
        ),
        for (final e in _employes)
          ListTile(
            title: Text('${e['email']}'),
            trailing: TextButton(
              onPressed: () => _faire(() async {
                await sb!.rpc('retirer_employe', params: {'p_id': e['id']});
              }),
              child: const Text('Retirer'),
            ),
          ),
        const Divider(height: 40),
        const Text('Vous êtes employé ? Entrez le code du patron.'),
        const SizedBox(height: 8),
        TextField(onChanged: (t) => _code = t.trim()),
        TextButton(
          onPressed: () => _faire(() async {
            final db = ref.read(databaseProvider);
            if ((await db.select(db.produits).get()).isNotEmpty) {
              _info = 'Ce téléphone contient déjà un stock.';
              return;
            }
            await sb!.rpc('rejoindre', params: {'p_code': _code});
            await synchroniser(db);
            _info = 'Vous avez rejoint le commerce.';
          }),
          child: const Text('Rejoindre'),
        ),
      ]),
    );
  }
}
