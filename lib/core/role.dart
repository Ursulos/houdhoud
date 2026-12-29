import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

final estEmploye = ValueNotifier<bool>(false);

Future<void> chargerRole() async => estEmploye.value =
    await SharedPreferencesAsync().getBool('employe') ?? false;

Future<void> fixerRole(bool employe) async {
  estEmploye.value = employe;
  await SharedPreferencesAsync().setBool('employe', employe);
}
