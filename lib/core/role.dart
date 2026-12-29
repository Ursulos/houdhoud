import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Partie de l'e-mail avant le @. Vide sans compte connecté.
String nomVendeur() {
  try {
    final email = Supabase.instance.client.auth.currentUser?.email ?? '';
    return email.split('@').first;
  } catch (_) {
    return ''; // Supabase non configuré.
  }
}

final estEmploye = ValueNotifier<bool>(false);

Future<void> chargerRole() async => estEmploye.value =
    await SharedPreferencesAsync().getBool('employe') ?? false;

Future<void> fixerRole(bool employe) async {
  estEmploye.value = employe;
  await SharedPreferencesAsync().setBool('employe', employe);
}
