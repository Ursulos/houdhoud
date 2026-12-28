# Houdhoud : étapes 1 et 2 (stock et ventes, hors ligne)

Dans un terminal :

    flutter create --platforms=android,ios houdhoud
    cd houdhoud
    flutter pub add flutter_riverpod drift drift_flutter uuid
    flutter pub add dev:drift_dev dev:build_runner

Remplacez le dossier `lib/` par celui-ci, supprimez `test/widget_test.dart`, puis :

    dart run build_runner build
    flutter run

Si l’étape 1 est déjà installée : remplacez `lib/`, puis relancez `dart run build_runner build`.
