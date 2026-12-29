import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../database/database.dart';
import '../role.dart';

/// Toutes les tables ne font qu'ajouter des lignes : on fusionne sans conflit.
/// A revoir avant de permettre la modification ou la suppression.
Future<void> _synchroniser(AppDatabase db) async {
  final serveur = Supabase.instance.client;
  final employe = await serveur.rpc('est_employe') as bool;
  if (estEmploye.value && !employe) {
    // Retiré de l'équipe : les données du patron quittent ce téléphone.
    await viderTelephone(db);
    await fixerRole(false);
    return;
  }
  await fixerRole(employe);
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
          onConflict: 'user_id,id', ignoreDuplicates: nom != 'produits' || employe);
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

Future<void>? _enCours;

/// Une seule synchronisation à la fois.
Future<void> synchroniser(AppDatabase db) =>
    _enCours ??= _synchroniser(db).then((_) async {
      await SharedPreferencesAsync()
          .setString('derniere_synchro', DateTime.now().toIso8601String());
    }).whenComplete(() => _enCours = null);

/// Envoie tout, puis efface ce téléphone. Rien n'est effacé si l'envoi échoue.
Future<void> quitterCompte(AppDatabase db) async {
  await synchroniser(db);
  await synchroniser(db);
  await viderTelephone(db);
  await fixerRole(false);
  final prefs = SharedPreferencesAsync();
  for (final cle in [
    'commerce_nom', 'commerce_telephone', 'commerce_adresse',
    'derniere_synchro',
  ]) {
    await prefs.remove(cle);
  }
  await Supabase.instance.client.auth.signOut();
}

Future<void> viderTelephone(AppDatabase db) => db.transaction(() async {
      for (final nom in [
        'depenses', 'dettes', 'clients', 'lignes_vente', 'ventes',
        'mouvements', 'produits',
      ]) {
        await db
            .delete(db.allTables.firstWhere((t) => t.actualTableName == nom))
            .go();
      }
    });
