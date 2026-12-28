import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReglagesPage extends StatefulWidget {
  const ReglagesPage({super.key});

  @override
  State<ReglagesPage> createState() => _ReglagesPageState();
}

class _ReglagesPageState extends State<ReglagesPage> {
  static const _libelles = {
    'commerce_nom': 'Nom du commerce',
    'commerce_telephone': 'Téléphone',
    'commerce_adresse': 'Adresse',
  };
  final _prefs = SharedPreferencesAsync();
  final _champs = {for (final k in _libelles.keys) k: TextEditingController()};
  bool _pret = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  Future<void> _charger() async {
    for (final e in _champs.entries) {
      e.value.text = await _prefs.getString(e.key) ?? '';
    }
    if (mounted) setState(() => _pret = true);
  }

  Future<void> _enregistrer() async {
    for (final e in _champs.entries) {
      await _prefs.setString(e.key, e.value.text.trim());
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    for (final c in _champs.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Mon commerce')),
        body: ListView(padding: const EdgeInsets.all(16), children: [
          for (final e in _libelles.entries)
            TextField(
              controller: _champs[e.key],
              enabled: _pret,
              decoration: InputDecoration(labelText: e.value),
            ),
          const SizedBox(height: 24),
          FilledButton(
              onPressed: _pret ? _enregistrer : null,
              child: const Text('Enregistrer')),
        ]),
      );
}
