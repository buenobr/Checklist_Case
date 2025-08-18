import 'package:flutter/material.dart';

class AppTheme {
  static final Color _primaryColor = const Color.fromARGB(255, 126, 2, 2);
  static final Color _secondaryColor = Colors.amber.shade700;
  static final Color _backgroundColor = Colors.grey.shade100;
  static final Color _surfaceColor = Colors.white;
  static final Color _textColor = Colors.black87;

  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      primaryColor: _primaryColor,
      scaffoldBackgroundColor: _backgroundColor,
      colorScheme: ColorScheme.light(
        primary: _primaryColor,
        secondary: _secondaryColor,
        background: _backgroundColor,
        surface: _surfaceColor,
        onPrimary: Colors.white,
        onSecondary: Colors.black,
        onBackground: _textColor,
        onSurface: _textColor,
        error: Colors.red.shade700,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: _primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        titleTextStyle: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: _primaryColor, width: 2),
        ),
        labelStyle: TextStyle(color: _textColor),
      ),
      // CORREÇÃO FINAL AQUI:
      cardTheme: CardThemeData(
        elevation: 2,
        color: _surfaceColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      textTheme: TextTheme(
        displayLarge: const TextStyle(fontSize: 96, fontWeight: FontWeight.w300, letterSpacing: -1.5),
        displayMedium: const TextStyle(fontSize: 60, fontWeight: FontWeight.w300, letterSpacing: -0.5),
        displaySmall: const TextStyle(fontSize: 48, fontWeight: FontWeight.w400),
        headlineMedium: const TextStyle(fontSize: 34, fontWeight: FontWeight.w400, letterSpacing: 0.25),
        headlineSmall: const TextStyle(fontSize: 24, fontWeight: FontWeight.w400),
        titleLarge: TextStyle(fontSize: 20, fontWeight: FontWeight.w500, letterSpacing: 0.15, color: _textColor),
        bodyLarge: const TextStyle(fontSize: 16, fontWeight: FontWeight.w400, letterSpacing: 0.5),
        bodyMedium: const TextStyle(fontSize: 14, fontWeight: FontWeight.w400, letterSpacing: 0.25),
        labelLarge: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 1.25),
      ),
    );
  }
}