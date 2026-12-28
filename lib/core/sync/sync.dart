import 'package:drift/drift.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../database/database.dart';

/// Toutes les tables ne font qu'ajouter des lignes : on fusionne sans conflit.
/// A revoir avant de permettre la modification ou la suppression.
Future<void> synchroniser(AppDatabase db) async {
  final serveur = Supabase.instance.client;
  const noms = [
    'produits', 'mouvements', 'ventes', 'lignes_vente', 'clients', 'dettes', 'depenses',
  ];
  for (final nom in noms) {
    final table = db.allTables.firstWhere((t) => t.actualTableName == nom);

    Future<void> envoyer() async {
    final locales = await db.customSelect('SELECT * FROM $nom').get();
    for (var i = 0; i < locales.length; i += 500) {
      await serveur.from(nom).upsert(
          [for (final l in locales.skip(i).take(500)) l.data],
          onConflict: 'user_id,id', ignoreDuplicates: nom != 'produits');
    }
    }

    // Les produits peuvent changer : on reçoit d'abord, le plus récent gagne.
    if (nom != 'produits') await envoyer();

    // Réception, par pages
    var debut = 0;
    while (true) {
      final page =
          await serveur.from(nom).select().order('id').range(debut, debut + 499);
      if (page.isEmpty) break;
      await db.transaction(() async {
        for (final ligne in page) {
          final l = {...ligne}..remove('user_id');
          final suite = nom == 'produits'
              ? ' ON CONFLICT(id) DO UPDATE SET '
                  '${l.keys.map((k) => '$k=excluded.$k').join(',')} '
                  'WHERE excluded.maj > produits.maj'
              : ' ON CONFLICT DO NOTHING';
          await db.customInsert(
            'INSERT INTO $nom (${l.keys.join(',')}) '
            'VALUES (${List.filled(l.length, '?').join(',')})$suite',
            variables: [for (final v in l.values) Variable<Object>(v as Object)],
            updates: {table},
          );
        }
      });
      debut += page.length;
    }
    if (nom == 'produits') await envoyer();
  }
}
