import 'package:flutter/material.dart';

import 'logo.dart';

const fond = Color(0xFF151021);
const _carte = Color(0xFF261D38);
const _fonce = Color(0xFF322648);
const lilas = Color(0xFFD6A6FF);
const creme = Color(0xFFFBE2B4);
const _rose = Color(0xFFFF9DB0);

ThemeData themeHoudhoud() {
  final couleurs = ColorScheme.fromSeed(
          seedColor: violet, brightness: Brightness.dark)
      .copyWith(
    primary: lilas,
    onPrimary: fond,
    primaryContainer: violet,
    onPrimaryContainer: Colors.white,
    secondaryContainer: violet,
    tertiary: creme,
    onSecondaryContainer: Colors.white,
    surface: fond,
    onSurface: Colors.white,
    onSurfaceVariant: const Color(0xFFB9AECB),
    surfaceContainerLowest: _carte,
    surfaceContainerLow: _carte,
    surfaceContainer: _fonce,
    surfaceContainerHigh: _fonce,
    surfaceContainerHighest: _fonce,
    outline: const Color(0xFF6A5A85),
    outlineVariant: const Color(0xFF3A2D52),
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
    scaffoldBackgroundColor: fond,
    chipTheme: const ChipThemeData(
        shape: StadiumBorder(), side: BorderSide.none,
        backgroundColor: _carte, selectedColor: violet, showCheckmark: false),
    listTileTheme: ListTileThemeData(
        tileColor: _carte,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: const BorderSide(color: fond, width: 4))),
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
      backgroundColor: fond,
      foregroundColor: Colors.white,
      scrolledUnderElevation: 0,
      titleTextStyle: TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: _carte,
      border: OutlineInputBorder(
          borderSide: BorderSide.none,
          borderRadius: BorderRadius.circular(18)),
    ),
    filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
            backgroundColor: violet,
            foregroundColor: Colors.white,
            minimumSize: const Size(64, 56),
            shape: forme,
            textStyle: libelle)),
    textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(textStyle: libelle)),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: violet, foregroundColor: Colors.white),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: _carte,
      indicatorColor: violet,
      iconTheme: WidgetStateProperty.fromMap({
        WidgetState.selected: IconThemeData(color: Colors.white),
        WidgetState.any: IconThemeData(color: Color(0xFFB9AECB)),
      }),
    ),
  );
}
