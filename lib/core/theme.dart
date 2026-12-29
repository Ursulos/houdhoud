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
