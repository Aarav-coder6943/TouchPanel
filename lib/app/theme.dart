import 'package:flutter/material.dart';

class AppTheme {
  static const Color darkBg = Color(0xFF0A0E17);
  static const Color darkSurface = Color(0xFF111827);
  static const Color darkCard = Color(0xFF1A2235);
  static const Color darkBorder = Color(0xFF1E293B);
  static const Color textPrimary = Color(0xFFF1F5F9);
  static const Color textSecondary = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  static Color accentColor = const Color(0xFF3B82F6);

  static void setAccentColor(Color color) {
    accentColor = color;
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: darkBg,
      colorScheme: ColorScheme.dark(
        primary: accentColor,
        secondary: accentColor.withValues(alpha: 0.8),
        surface: darkSurface,
        error: const Color(0xFFEF4444),
      ),
      cardTheme: CardThemeData(
        color: darkCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: darkBorder, width: 1),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: darkSurface,
        indicatorColor: accentColor.withValues(alpha: 0.2),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: accentColor,
        inactiveTrackColor: darkBorder,
        thumbColor: accentColor,
        overlayColor: accentColor.withValues(alpha: 0.2),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
      ),
    );
  }

  static BoxDecoration get cardDecoration => const BoxDecoration(
    color: darkCard,
    borderRadius: BorderRadius.all(Radius.circular(16)),
    border: Border.fromBorderSide(BorderSide(color: darkBorder, width: 1)),
  );

  static BoxDecoration get glowCardDecoration => BoxDecoration(
    color: darkCard,
    borderRadius: BorderRadius.circular(16),
    border: Border.all(color: accentColor.withValues(alpha: 0.3), width: 1),
    boxShadow: [
      BoxShadow(
        color: accentColor.withValues(alpha: 0.1),
        blurRadius: 20,
        spreadRadius: 0,
      ),
    ],
  );

  static TextStyle get sectionTitle => const TextStyle(
    color: textMuted,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 1.2,
  );

  static TextStyle get macropadLabel => const TextStyle(
    color: textSecondary,
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  static TextStyle get macropadValue => TextStyle(
    color: accentColor,
    fontSize: 10,
    fontWeight: FontWeight.w700,
  );
}
