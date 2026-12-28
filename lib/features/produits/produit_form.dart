import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/database/database.dart';

class ProduitForm extends ConsumerStatefulWidget {
  const ProduitForm({super.key});

  @override
  ConsumerState<ProduitForm> createState() => _ProduitFormState();
}

class _ProduitFormState extends ConsumerState<ProduitForm> {
  final _form = GlobalKey<FormState>();
  final _champs = List.generate(4, (_) => TextEditingController());
  bool _enCours = false;

  @override
  void dispose() {
    for (final c in _champs) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _enregistrer() async {
    if (_enCours || !_form.currentState!.validate()) return;
    setState(() => _enCours = true);
    final [nom, achat, vente, quantite] = [for (final c in _champs) c.text];
    await ref.read(databaseProvider).ajouterProduit(
        nom.trim(), int.parse(achat), int.parse(vente), int.parse(quantite));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    const libelles = [
      'Nom',
      'Prix d’achat (Ar)',
      'Prix de vente (Ar)',
      'Quantité initiale',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Nouveau produit')),
      body: Form(
        key: _form,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          for (var i = 0; i < 4; i++)
            TextFormField(
              controller: _champs[i],
              decoration: InputDecoration(labelText: libelles[i]),
              keyboardType: i == 0 ? TextInputType.text : TextInputType.number,
              inputFormatters: [
                if (i > 0) FilteringTextInputFormatter.digitsOnly,
                if (i > 0) LengthLimitingTextInputFormatter(12),
              ],
              validator: (v) =>
                  (v ?? '').trim().isEmpty ? 'Remplissez ce champ' : null,
            ),
          const SizedBox(height: 24),
          FilledButton(
              onPressed: _enregistrer, child: const Text('Enregistrer')),
        ]),
      ),
    );
  }
}
