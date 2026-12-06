import 'package:flutter/material.dart';

class AppleMusicTheme {
  static const Color background = Color(0xFF000000);
  static const Color surface = Color(0xFF121214);
  static const Color elevatedSurface = Color(0xFF1C1C1E);
  static const Color cardSurface = Color(0xFF242426);
  static const Color accent = Color(0xFFFA2D48);
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFF8E8E93);
  static const Color textTertiary = Color(0xFF636366);
  static const Color divider = Color(0x24FFFFFF);

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: background,
      canvasColor: background,
      primaryColor: accent,
      splashColor: Colors.white10,
      highlightColor: Colors.white10,
      colorScheme: const ColorScheme.dark(
        primary: accent,
        secondary: accent,
        surface: surface,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textPrimary,
          fontSize: 34,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.8,
        ),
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
