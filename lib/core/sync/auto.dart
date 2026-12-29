import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/compte/compte_page.dart' show supabaseConfigure;
import '../database/database.dart';
import 'sync.dart';

/// Synchronise à l'ouverture, au retour dans l'app et toutes les 5 minutes.
class SyncAuto extends ConsumerStatefulWidget {
  const SyncAuto({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<SyncAuto> createState() => _SyncAutoState();
}

class _SyncAutoState extends ConsumerState<SyncAuto> {
  late final AppLifecycleListener _cycle;
  late final Timer _minuteur;

  @override
  void initState() {
    super.initState();
    _cycle = AppLifecycleListener(onResume: _lancer);
    _minuteur = Timer.periodic(const Duration(minutes: 5), (_) => _lancer());
    _lancer();
  }

  Future<void> _lancer() async {
    if (!supabaseConfigure ||
        Supabase.instance.client.auth.currentUser == null) {
      return;
    }
    try {
      await synchroniser(ref.read(databaseProvider));
    } catch (e) {
      // Hors ligne : on réessaiera. La date affichée reste l'ancienne.
      debugPrint('Synchronisation reportée : $e');
    }
  }

  @override
  void dispose() {
    _cycle.dispose();
    _minuteur.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
