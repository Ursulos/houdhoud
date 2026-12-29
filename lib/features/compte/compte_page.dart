import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/database/database.dart';
import '../../core/sync/sync.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseCle = String.fromEnvironment('SUPABASE_KEY');
const supabaseConfigure = supabaseUrl != '' && supabaseCle != '';

class ComptePage extends ConsumerStatefulWidget {
  const ComptePage({super.key});

  @override
  ConsumerState<ComptePage> createState() => _ComptePageState();
}

class _ComptePageState extends ConsumerState<ComptePage> {
  final _email = TextEditingController();
  final _motDePasse = TextEditingController();
  bool _enCours = false;

  @override
  void dispose() {
    _email.dispose();
    _motDePasse.dispose();
    super.dispose();
  }

  Future<void> _faire(Future<void> Function() action, String succes) async {
    if (Supabase.instance.client.auth.currentUser == null &&
        (!_email.text.contains('@') || _motDePasse.text.length < 6)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Saisissez un e-mail et au moins 6 caractères.')));
      return;
    }
    setState(() => _enCours = true);
    var message = succes;
    try {
      await action();
    } catch (e) {
      message = 'Echec : $e';
    }
    if (!mounted) return;
    setState(() => _enCours = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _quitter() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text('Les données seront sauvegardées, puis effacées '
            'de ce téléphone. Internet est nécessaire.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Non')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Oui')),
        ],
      ),
    );
    if (ok == true && mounted) {
      await _faire(() => quitterCompte(ref.read(databaseProvider)),
          'Déconnecté');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!supabaseConfigure) {
      return const Scaffold(
          body: Center(child: Text('Supabase n’est pas configuré.')));
    }
    final auth = Supabase.instance.client.auth;
    final utilisateur = auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Compte')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        if (utilisateur == null) ...[
          TextField(
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'E-mail'),
          ),
          TextField(
            controller: _motDePasse,
            obscureText: true,
            decoration: const InputDecoration(labelText: 'Mot de passe'),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _enCours
                ? null
                : () => _faire(
                    () => auth.signInWithPassword(
                        email: _email.text.trim(), password: _motDePasse.text),
                    'Connecté'),
            child: const Text('Se connecter'),
          ),
          TextButton(
            onPressed: _enCours
                ? null
                : () => _faire(
                    () => auth.signUp(
                        email: _email.text.trim(), password: _motDePasse.text),
                    'Compte créé'),
            child: const Text('Créer un compte'),
          ),
        ] else ...[
          Text('Connecté : ${utilisateur.email}'),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _enCours
                ? null
                : () => _faire(
                    () => synchroniser(ref.read(databaseProvider)),
                    'Synchronisation terminée'),
            child: Text(_enCours ? 'Patientez…' : 'Synchroniser'),
          ),
          FutureBuilder<String?>(
            future: SharedPreferencesAsync().getString('derniere_synchro'),
            builder: (context, s) {
              final d = DateTime.tryParse(s.data ?? '');
              return Padding(
                padding: const EdgeInsets.all(12),
                child: Text(d == null
                    ? 'Jamais sauvegardé.'
                    : 'Dernière sauvegarde : ${d.day}/${d.month} à '
                        '${d.hour}h${'${d.minute}'.padLeft(2, '0')}'),
              );
            },
          ),
          TextButton(
            onPressed: _enCours ? null : _quitter,
            child: const Text('Se déconnecter'),
          ),
        ],
      ]),
    );
  }
}
