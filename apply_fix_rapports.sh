#!/usr/bin/env bash
set -e
F=lib/features/rapports/rapports_page.dart
[ -f $F ] || { echo "Lancez ce script depuis le dossier houdhoud."; exit 1; }
sed -i "s|^import 'package:drift/drift.dart' show innerJoin;|import 'package:drift/drift.dart' hide Column, Table;|" $F
grep -q "hide Column, Table" $F && echo "Correctif applique."
