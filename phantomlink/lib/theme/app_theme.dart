import 'package:flutter/material.dart';

class AppTheme {
  static const Color voidBlack = Color(0xFF050507);
  static const Color obsidian = Color(0xFF08080A);
  static const Color charcoal = Color(0xFF101014);
  static const Color iron = Color(0xFF202027);
  static const Color silver = Color(0xFFF1F0F3);
  static const Color mutedSilver = Color(0xFFA7A5AD);
  static const Color chrome = Color(0xFFCAC7D0);
  static const Color purple = Color(0xFF7E55C8);
  static const Color deepPurple = Color(0xFF211334);
  static const Color danger = Color(0xFFFF4D64);
  static const Color success = Color(0xFFEDEAF1);

  static ThemeData dark() {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: purple,
      brightness: Brightness.dark,
      surface: charcoal,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: voidBlack,
      colorScheme: colorScheme.copyWith(
        primary: purple,
        secondary: silver,
        surface: charcoal,
        onSurface: silver,
        error: danger,
      ),
      fontFamily: 'Roboto',
      textTheme: const TextTheme(
        displaySmall: TextStyle(
          color: silver,
          fontSize: 44,
          fontWeight: FontWeight.w900,
          letterSpacing: 0,
        ),
        headlineMedium: TextStyle(
          color: silver,
          fontSize: 28,
          fontWeight: FontWeight.w800,
          letterSpacing: 0,
        ),
        titleLarge: TextStyle(
          color: silver,
          fontSize: 20,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
        titleMedium: TextStyle(
          color: silver,
          fontSize: 16,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
        bodyLarge: TextStyle(
          color: mutedSilver,
          fontSize: 16,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
        bodyMedium: TextStyle(
          color: mutedSilver,
          fontSize: 14,
          fontWeight: FontWeight.w500,
          letterSpacing: 0,
        ),
        labelLarge: TextStyle(
          color: silver,
          fontSize: 14,
          fontWeight: FontWeight.w700,
          letterSpacing: 0,
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: silver,
        elevation: 0,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: charcoal,
        elevation: 0,
        margin: EdgeInsets.zero,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected) ? silver : mutedSilver;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? purple.withValues(alpha: 0.55)
              : iron;
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: silver,
          foregroundColor: voidBlack,
          minimumSize: const Size(112, 48),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: silver,
          minimumSize: const Size(112, 48),
          side: BorderSide(color: silver.withValues(alpha: 0.28)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          textStyle: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }
}
