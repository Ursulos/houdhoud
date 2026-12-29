import 'package:flutter/material.dart';

/// Demande un nombre entier. Renvoie null si annulé ou invalide.
Future<int?> saisirNombre(BuildContext context, String titre,
    [int? initial]) async {
  var texte = initial?.toString() ?? '';
  final valide = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(titre),
      content: TextFormField(
        initialValue: texte,
        autofocus: true,
        keyboardType: TextInputType.number,
        onChanged: (t) => texte = t.trim(),
        onFieldSubmitted: (_) => Navigator.pop(context, true),
      ),
      actions: [
        FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Valider')),
      ],
    ),
  );
  final n = int.tryParse(texte);
  return valide == true && n != null && n >= 0 ? n : null;
}
