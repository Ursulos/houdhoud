import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

final enMalgache = ValueNotifier<bool>(false);

Future<void> chargerLangue() async =>
    enMalgache.value = await SharedPreferencesAsync().getBool('mg') ?? false;

Future<void> changerLangue() async {
  enMalgache.value = !enMalgache.value;
  await SharedPreferencesAsync().setBool('mg', enMalgache.value);
}

const _mg = {
  'Encaisser': 'Handray vola',
  'Plus': 'Hafa',
  'Vente': 'Varotra',
  'Stock': 'Tahiry',
  'Clients': 'Mpanjifa',
  'Rapports': 'Tatitra',
  'Compte': 'Kaonty',
  'Nouvelle vente': 'Varotra vaovao',
  'Chercher un produit': 'Hikaroka entana',
  'Total': 'Totaliny',
  'stock': 'tahiry',
  'Espèces': 'Lelavola',
  'Vendre à crédit': 'Amidy trosa',
  'Vente enregistrée': 'Voatahiry ny varotra',
  'Reçu': 'Rosia',
  'Retirer': 'Esorina',
  'Ajouter': 'Ampiana',
  'Crédit pour quel client ?': 'Trosan’iza?',
  'doit': 'trosa',
  'Ajoutez d’abord un client dans l’onglet Clients.':
      'Ampidiro ao amin’ny Mpanjifa aloha ny mpanjifa.',
};

/// Sans traduction connue, le texte français est gardé.
String tr(String fr) => enMalgache.value ? _mg[fr] ?? fr : fr;
