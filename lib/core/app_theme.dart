import 'package:flutter/material.dart';

class AppTheme {
  static final TextTheme textTheme = ThemeData.light().textTheme;

  static const Color primaryColor = Color(0xFF006C75); // Teal-ish Blue
  static const Color secondaryColor = Color(0xFF4C662B); // Muted Green
  static const Color tertiaryColor = Color(0xFF3F5F90); // Slate Blue
  static const Color errorColor = Color(0xFFBA1A1A);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        secondary: secondaryColor,
        tertiary: tertiaryColor,
        error: errorColor,
        brightness: Brightness.light,
      ),
      textTheme: textTheme,
      // cardTheme: CardThemeData(
      //   elevation: 2,
      //   shadowColor: Colors.black.withValues(alpha: 0.1),
      //   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      //   surfaceTintColor: Colors.white,
      // ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey.shade50,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: primaryColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}
