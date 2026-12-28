#!/usr/bin/env bash
set -e
G=android/app/build.gradle.kts
[ -f $G ] && [ -f supabase.json ] || { echo "Lancez ce script depuis le dossier houdhoud."; exit 1; }

if [ ! -f android/app/houdhoud.jks ]; then
  KT="/c/Program Files/Android/Android Studio/jbr/bin/keytool.exe"
  [ -f "$KT" ] || KT=keytool
  read -rsp "Choisissez un mot de passe (lettres et chiffres, 8 minimum) : " MDP; echo
  [[ "$MDP" =~ ^[A-Za-z0-9]{8,}$ ]] || { echo "Mot de passe invalide."; exit 1; }
  "$KT" -genkeypair -keystore android/app/houdhoud.jks -storetype PKCS12 \
    -alias houdhoud -keyalg RSA -keysize 2048 -validity 10000 \
    -storepass "$MDP" -keypass "$MDP" -dname "CN=Parallelium, C=MG"
  printf 'storePassword=%s\nkeyPassword=%s\nkeyAlias=houdhoud\nstoreFile=houdhoud.jks\n' "$MDP" "$MDP" > android/key.properties
fi
[ -f android/key.properties ] || { echo "android/key.properties est manquant."; exit 1; }

for f in android/key.properties android/app/houdhoud.jks; do
  grep -qx "$f" .gitignore || printf '\n%s\n' "$f" >> .gitignore
done

if ! grep -q 'create("release")' $G; then
  sed -i '1i import java.util.Properties' $G
  sed -i '0,/buildTypes {/s//signingConfigs {\
        create("release") {\
            val p = Properties()\
            rootProject.file("key.properties").inputStream().use { p.load(it) }\
            keyAlias = p.getProperty("keyAlias")\
            keyPassword = p.getProperty("keyPassword")\
            storeFile = file(p.getProperty("storeFile"))\
            storePassword = p.getProperty("storePassword")\
        }\
    }\
\
    buildTypes {/' $G
  sed -i 's/signingConfigs.getByName("debug")/signingConfigs.getByName("release")/' $G
fi

sed -i 's/android:label="houdhoud"/android:label="Houdhoud"/' android/app/src/main/AndroidManifest.xml
flutter build apk --release --dart-define-from-file=supabase.json
echo "APK : build/app/outputs/flutter-apk/app-release.apk"
