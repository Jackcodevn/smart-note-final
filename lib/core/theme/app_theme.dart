import 'package:flutter/material.dart';

class AppTheme {
  static const seed = Color(0xFF0F766E);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(seedColor: seed, brightness: brightness);
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
      snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
    );
  }
}

/// Note background colors. Stored as an index so they adapt to dark mode.
class NoteColors {
  static const names = ['Yellow', 'Green', 'Blue', 'Pink', 'Purple', 'Orange', 'Gray'];
  static const _light = [
    Color(0xFFFFF3B0),
    Color(0xFFD9F2D0),
    Color(0xFFD3E8FD),
    Color(0xFFFAD7E6),
    Color(0xFFE6DAFB),
    Color(0xFFFFE0C2),
    Color(0xFFE6E6E6),
  ];
  static const _dark = [
    Color(0xFF5C5122),
    Color(0xFF2E4B2A),
    Color(0xFF233F5C),
    Color(0xFF5A2C42),
    Color(0xFF41315E),
    Color(0xFF5E3F1F),
    Color(0xFF3C3C3C),
  ];

  static int get count => _light.length;

  static Color? of(int? index, Brightness brightness) {
    if (index == null || index < 0 || index >= _light.length) return null;
    return brightness == Brightness.dark ? _dark[index] : _light[index];
  }
}

class Breakpoints {
  static const compact = 600.0;
  static const expanded = 1200.0;
}
