import 'package:flutter/material.dart';

class AppleMusicTheme {
  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF121214);
  static const Color elevatedSurface = Color(0xFF1C1C1E);
  static const Color cardSurface = Color(0xFF242426);
  static const Color accent = Color(0xFFFA2D48);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF9A9AA1);
  static const Color textTertiary = Color(0xFF6C6C72);
  static const Color divider = Color(0x14FFFFFF);

  static const List<Color> idleGradient = [
    Color(0xFFFA2D48),
    Color(0xFF5B3DF5),
  ];

  static const TextStyle largeTitle = TextStyle(
    color: textPrimary,
    fontSize: 34,
    fontWeight: FontWeight.w800,
    letterSpacing: -1.0,
    height: 1.1,
  );

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      primaryColor: accent,
      splashFactory: NoSplash.splashFactory,
      highlightColor: Colors.white10,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accent,
        surface: surface,
      ),
      dividerTheme: const DividerThemeData(
        color: divider,
        thickness: 0.5,
        space: 1,
      ),
      useMaterial3: true,
    );
  }
}
