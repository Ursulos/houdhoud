#!/usr/bin/env bash
set -e
[ -f lib/core/logo.dart ] && [ -d android ] || { echo "Lancez depuis houdhoud, apres les etapes 22 a 27."; exit 1; }

cat > lib/core/theme.dart <<'FIN_DART'
import 'package:flutter/material.dart';

import 'logo.dart';

const _carte = Color(0xFF8F1FD9);
const _fonce = Color(0xFF5B0794);
const _rose = Color(0xFFFFD6E0);

ThemeData themeHoudhoud() {
  final couleurs = ColorScheme.fromSeed(
          seedColor: violet, brightness: Brightness.dark)
      .copyWith(
    primary: Colors.white,
    onPrimary: violet,
    primaryContainer: _fonce,
    onPrimaryContainer: Colors.white,
    secondaryContainer: _fonce,
    onSecondaryContainer: Colors.white,
    surface: violet,
    onSurface: Colors.white,
    onSurfaceVariant: const Color(0xFFF3E3FF),
    surfaceContainerLowest: _carte,
    surfaceContainerLow: _carte,
    surfaceContainer: _fonce,
    surfaceContainerHigh: _fonce,
    surfaceContainerHighest: _fonce,
    outline: const Color(0xFFE4BFFF),
    outlineVariant: const Color(0xFFB266E6),
    error: _rose,
  );
  final base = ThemeData(colorScheme: couleurs);
  TextStyle? gras(TextStyle? s, [FontWeight w = FontWeight.w600]) =>
      s?.copyWith(fontWeight: w);
  final t = base.textTheme;
  final forme =
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(18));
  const libelle = TextStyle(fontSize: 16, fontWeight: FontWeight.w800);

  return base.copyWith(
    scaffoldBackgroundColor: violet,
    textTheme: t.copyWith(
      bodyLarge: gras(t.bodyLarge),
      bodyMedium: gras(t.bodyMedium),
      bodySmall: gras(t.bodySmall),
      titleMedium: gras(t.titleMedium, FontWeight.w800),
      titleLarge: gras(t.titleLarge, FontWeight.w900),
      headlineSmall: gras(t.headlineSmall, FontWeight.w900),
      headlineMedium: gras(t.headlineMedium, FontWeight.w900),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: violet,
      foregroundColor: Colors.white,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _fonce,
      border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(18)),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            minimumSize: const Size(64, 56),
            shape: forme,
            textStyle: libelle)),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: libelle)),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: Colors.white, foregroundColor: violet),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: _fonce,
      indicatorColor: Colors.white,
      iconTheme: WidgetStateProperty.fromMap({
        WidgetState.selected: IconThemeData(color: violet),
        WidgetState.any: IconThemeData(color: Colors.white),
      }),
    ),
  );
}
FIN_DART

cat > lib/core/logo.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

const violet = Color(0xFF780AC2);
const encre = violet;

const _houdhoud =
    '<svg width="240" height="240" viewBox="0 0 240 224" fill="none" stroke="#FFFFFF" stroke-width="6.5" stroke-linecap="round" stroke-linejoin="round" role="img" aria-label="Huppe houdhoud"><path d="M149 69Q160 37 154 14Q144 35 149 69"/><path d="M157 31L148 30"/><path d="M157 25L149 25"/><path d="M144 66Q145 30 133 9Q130 33 144 66"/><path d="M141 25L131 27"/><path d="M139 20L131 21"/><path d="M138 66Q129 31 111 14Q115 38 138 66"/><path d="M124 27L115 32"/><path d="M120 23L113 26"/><path d="M133 68Q113 37 90 26Q102 49 133 68"/><path d="M106 35L99 42"/><path d="M101 32L96 37"/><path d="M129 72Q100 48 75 44Q93 62 129 72"/><path d="M94 48L89 57"/><path d="M88 46L84 53"/><path d="M127 77Q93 63 68 66Q90 78 127 77"/><path d="M87 64L85 74"/><path d="M81 64L79 72"/><path d="M127 77C129 68 144 62 153 69Q158 73 159 78"/><path d="M159 77C184 78 208 90 226 113C205 98 184 89 158 85"/><path d="M158 85C155 92 147 93 146 100C143 112 154 128 147 148C138 173 113 183 90 174"/><path d="M127 77C119 86 120 99 110 106C98 113 86 125 76 142"/><path d="M158 80C149 82 139 77 130 81"/><path d="M114 108C137 108 145 129 134 145C118 163 86 174 42 197C55 170 76 126 114 108"/><path d="M102 116Q124 121 138 135M98 121Q119 127 135 141M91 130Q111 137 127 150M87 137Q105 144 120 156M80 148Q96 154 108 164M75 156Q89 162 99 170M67 167Q76 171 83 177"/><path d="M76 142L18 199L31 214L49 213L90 174"/><path d="M31 186L52 206M25 192L44 211"/><path d="M143 118q5 6 2 12M146 135q2 6 -3 11M132 165q-4 5 -10 5"/><path d="M122 171L120 198L134 201M120 198L108 202M103 177L99 198L112 202M99 198L88 201"/><path d="M62 204Q130 197 206 203"/><circle cx="146" cy="76" r="3.5"/></svg>';

class Logo extends StatelessWidget {
  const Logo({super.key, this.taille = 40});
  final double taille;

  @override
  Widget build(BuildContext context) => SvgPicture.string(_houdhoud,
      width: taille, height: taille, semanticsLabel: 'Houdhoud');
}
FIN_DART

cat > lib/main.dart <<'FIN_DART'
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'core/langue.dart';
import 'core/role.dart';
import 'core/theme.dart';
import 'core/sync/auto.dart';
import 'features/clients/clients_page.dart';
import 'features/compte/compte_page.dart';
import 'features/plus/plus_page.dart';
import 'features/produits/produits_page.dart';
import 'features/rapports/rapports_page.dart';
import 'features/ventes/ventes_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  if (supabaseConfigure) {
    await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseCle);
  }
  await chargerLangue();
  await chargerRole();
  runApp(const ProviderScope(child: HoudhoudApp()));
}

class HoudhoudApp extends StatelessWidget {
  const HoudhoudApp({super.key});

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
        valueListenable: enMalgache,
        builder: (context, mg, _) => MaterialApp(
          title: 'Houdhoud',
          debugShowCheckedModeBanner: false,
          theme: themeHoudhoud(),
          home: const SyncAuto(child: Accueil()),
        ),
      );
}

class Accueil extends StatefulWidget {
  const Accueil({super.key});

  @override
  State<Accueil> createState() => _AccueilState();
}

class _AccueilState extends State<Accueil> {
  final _contenu = GlobalKey();
  int _page = 0;

  void _aller(int i) => setState(() => _page = i);

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: Listenable.merge([enMalgache, estEmploye]),
        builder: (context, _) {
          final tousMenus = [
            (Icons.point_of_sale, tr('Vente')),
            (Icons.inventory_2, tr('Stock')),
            (Icons.people, tr('Clients')),
            (Icons.bar_chart, tr('Rapports')),
            (Icons.menu, tr('Plus')),
          ];
          final visibles = estEmploye.value ? [0, 2, 4] : [0, 1, 2, 3, 4];
          final menus = [for (final i in visibles) tousMenus[i]];
          final index = _page.clamp(0, visibles.length - 1);
          final large = MediaQuery.sizeOf(context).width >= 720;
          // Pas de const : les textes doivent suivre la langue.
          final tousEcrans = <Widget>[
            VentesPage(),
            ProduitsPage(),
            ClientsPage(),
            RapportsPage(),
            PlusPage(),
          ];
          final pages = IndexedStack(
              key: _contenu,
              index: index,
              children: [for (final i in visibles) tousEcrans[i]]);
          return Scaffold(
            body: large
                ? Row(children: [
                    SafeArea(
                      child: NavigationRail(
                        selectedIndex: index,
                        onDestinationSelected: _aller,
                        labelType: NavigationRailLabelType.all,
                        destinations: [
                          for (final (icone, nom) in menus)
                            NavigationRailDestination(
                                icon: Icon(icone), label: Text(nom)),
                        ],
                      ),
                    ),
                    Expanded(child: pages),
                  ])
                : pages,
            bottomNavigationBar: large
                ? null
                : NavigationBar(
                    selectedIndex: index,
                    onDestinationSelected: _aller,
                    destinations: [
                      for (final (icone, nom) in menus)
                        NavigationDestination(icon: Icon(icone), label: nom),
                    ],
                  ),
          );
        },
      );
}
FIN_DART
R=android/app/src/main/res
mkdir -p $(dirname $R/drawable-xxxhdpi/ic_fg.png)
base64 -d > $R/drawable-xxxhdpi/ic_fg.png <<'FIN'
iVBORw0KGgoAAAANSUhEUgAAAbAAAAGwCAYAAADITjAqAAAABmJLR0QA/wD/AP+gvaeTAAAgAElE
QVR4nO3dd5gtVZnv8d8i55wNiAFEERUVxQSOOeuIjI46YMI8I+bxjgln7hV1jGNgVETMmMeECRVR
jKAgIEoGicKBQz6cc773j7WP0zYdqvau3bv37u/nefrpPt271nqrdp96u6rWelciSZIkSZIkSZIk
SZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIk
SZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIk
SZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIk
SZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIkSZIk
SWOhjDoASf8LKEnuneR2Sa5Mcnwp5aaRBiVJ0lyA3YET+VuXAE8cdWySJM0I2A64iJndDDxk1DFK
knQLwNtnSV5rnA6sM+o4JUn6G8Dv5klgAAePOk5Jkv4GsKxBAvszsNGoY5UWC0chSg0BOyV5QZL7
JLkxyQ+SHFFKuWHAdjdKcl3Dl7+6lPLOPvtZJ8k/Jnlcks2SnJLkv0spf+qnPUnSGAD2neUq6VRg
5wHbvlODq681LgY26KOPTYAfz9DeDcABg8QvSVqkgC2By+dIKucAtxug/Qe0SGAAL+mjj4/N0d6N
wB37jV+StEgBL2mQVM4Fdumz/Ue3TGDn0mJEIrALsHKeNvu6LSmN0lqjDkAaA3s0eM3OSY6lPidr
a7OWr985SZvJzS9PsvY8r3loyxikkTOBSfO7puHrbpfkO8CWLdtvm8CS5GVNXgRskeQ5DV56N2Dz
PuKQRsYEJs3v1Bav3SPJ12k33L2fCcr7Ans2eN2BSTZp8Lq1k+zTRxzSyJjApPmd1PL1D0jyCWph
3iZo2f4a/wXMd2uwydXXGnv3GYc0EiYwaX6npc77amP/JIc2fO18SWg2D0ryRWDG/8fAvZM0uUpb
4+59xiFJWqyAE1qOFARYDTxjnnY3Bv7UR9tTHThL2+9v2c5Zwzl6kqSRAd7RZ3K5GXgVsO4s7b67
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
HNemnRb9bZ76R8t6SdaUtdosNSmum/+drL1p6u/FOr2v10qyee/nG/c+tkhNjBv1frZp7+s1P1sM
55uvllKa3uXQIrcYfqE0Ta9E0U/TvJrEr5Lst6YM04BJ7B6pw+xnrXO4SNyUmniWTflo9O9SyvKZ
GpwJsF+SZybZOfW54Q+S3CH/uyDoT5J8pJSybMYG9Fe9OwwbpybIqclty97Xm6bOUdxyjs+D/F6e
kfr/5JIB2tAiYgJbpIAHJ/lumv+H/VKSA0opq3vbD5LEduttu5C3ma5PvZK5JLUyycWpVUcuT53A
fXmmJKQuaiZq/PSuUOdKcDN9viLJN5K82wnNk8UEtogBT0stitv0fXpnKeXVU7YfJIndNsm30r7e
3/IkFybZNfX23CX520R0We/j4qlft73VJkla5IA3N1iiY6qXTtt+feBbLdv4I3BPmi09MtVFwF1H
dawkSYsIUIAjWySRlcBjp2y/FrAD8MOWyeiGlq8/E9hllMdK0tLiLcQxQJ2o/O3UQr5N3Jj6rGiz
/O/IsmE6PcnDSikXLUBfkpTEBDY2gC1SRybeZdSxTHNSkkeWUi4fdSCSlhYT2BgBbpc6R2yHEYey
xq9Sq+NfOepAJC09Vl0YI6WUc1PrHS6GEXvHJvk7k5ckqTHgCb3BGqPydWCDUR8HSdIYAl4wouT1
ecDVkCVJ/QPes8DJ6wjqApySJPWPOsfrCwuQuM4DXkRdgVmSFoVJrzo+0Uopq4FnJDk7yUsze+3C
q1KrrC+f8vnqht+/yvldkhYj/6KeEMAmqctvrJ1aGPeaJMtLKVePNDBJkiRJkiRJkiRJkiRJkiRJ
kiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJ
kiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJ
kiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJ
kiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkiRJkjR2
/j+QGu27zdPixwAAAABJRU5ErkJggg==
FIN
mkdir -p $(dirname $R/mipmap-mdpi/ic_launcher.png)
base64 -d > $R/mipmap-mdpi/ic_launcher.png <<'FIN'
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
FIN
mkdir -p $(dirname $R/mipmap-hdpi/ic_launcher.png)
base64 -d > $R/mipmap-hdpi/ic_launcher.png <<'FIN'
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
r+VReQAAAABJRU5ErkJggg==
FIN
mkdir -p $(dirname $R/mipmap-xhdpi/ic_launcher.png)
base64 -d > $R/mipmap-xhdpi/ic_launcher.png <<'FIN'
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
FIN
mkdir -p $(dirname $R/mipmap-xxhdpi/ic_launcher.png)
base64 -d > $R/mipmap-xxhdpi/ic_launcher.png <<'FIN'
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
FIN
mkdir -p $(dirname $R/mipmap-xxxhdpi/ic_launcher.png)
base64 -d > $R/mipmap-xxxhdpi/ic_launcher.png <<'FIN'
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
AElFTkSuQmCC
FIN
mkdir -p $(dirname $R/values/houdhoud_colors.xml)
cat > $R/values/houdhoud_colors.xml <<'FIN'
<?xml version="1.0" encoding="utf-8"?>
<resources><color name="houdhoud">#780AC2</color></resources>
FIN
mkdir -p $(dirname $R/mipmap-anydpi-v26/ic_launcher.xml)
cat > $R/mipmap-anydpi-v26/ic_launcher.xml <<'FIN'
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
  <background android:drawable="@color/houdhoud"/>
  <foreground android:drawable="@drawable/ic_fg"/>
</adaptive-icon>
FIN
mkdir -p $(dirname $R/drawable/launch_background.xml)
cat > $R/drawable/launch_background.xml <<'FIN'
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
  <item android:drawable="@color/houdhoud"/>
  <item><bitmap android:gravity="center" android:src="@drawable/ic_fg"/></item>
</layer-list>
FIN
mkdir -p $(dirname $R/drawable-v21/launch_background.xml)
cat > $R/drawable-v21/launch_background.xml <<'FIN'
<?xml version="1.0" encoding="utf-8"?>
<layer-list xmlns:android="http://schemas.android.com/apk/res/android">
  <item android:drawable="@color/houdhoud"/>
  <item><bitmap android:gravity="center" android:src="@drawable/ic_fg"/></item>
</layer-list>
FIN
mkdir -p $(dirname $R/values-v31/styles.xml)
cat > $R/values-v31/styles.xml <<'FIN'
<?xml version="1.0" encoding="utf-8"?>
<resources>
  <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
    <item name="android:windowSplashScreenBackground">@color/houdhoud</item>
    <item name="android:windowSplashScreenAnimatedIcon">@drawable/ic_fg</item>
  </style>
</resources>
FIN
mkdir -p $(dirname $R/values-night-v31/styles.xml)
cat > $R/values-night-v31/styles.xml <<'FIN'
<?xml version="1.0" encoding="utf-8"?>
<resources>
  <style name="LaunchTheme" parent="@android:style/Theme.Light.NoTitleBar">
    <item name="android:windowSplashScreenBackground">@color/houdhoud</item>
    <item name="android:windowSplashScreenAnimatedIcon">@drawable/ic_fg</item>
  </style>
</resources>
FIN
flutter analyze || true
echo "Etape 28 appliquee. Lancez flutter clean avant flutter run."
