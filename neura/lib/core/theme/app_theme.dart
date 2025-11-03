import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Central hub for the application's theme and styling.
///
/// This class provides static methods to get the ThemeData for both light and dark
/// modes. Using a central theme class ensures a consistent look and feel across
/// the entire application, making it professional and easy to maintain.
class AppTheme {
  // Private constructor to prevent instantiation.
  AppTheme._();

  // --- Core Colors --- //
  // These are the primary brand colors.
  static const Color _primaryColor = Color(
    0xFF3A76F0,
  ); // A vibrant, modern blue
  static const Color _accentColor = Color(
    0xFF00D1FF,
  ); // A bright, techy cyan for highlights

  // --- Light Theme Colors --- //
  static const Color _lightScaffoldBackground = Color(0xFFF4F6F8);
  static const Color _lightCardColor = Colors.white;
  static const Color _lightTextColor = Color(0xFF2D3748);

  // --- Dark Theme Colors --- //
  static const Color _darkScaffoldBackground = Color(0xFF0D1B2A);
  static const Color _darkCardColor = Color(0xFF1B263B);
  static const Color _darkTextColor = Color(0xFFE0E0E0);

  /// Generates the base text theme using the "Poppins" font from Google Fonts.
  static TextTheme _getTextTheme(Color textColor) {
    final baseTextTheme = GoogleFonts.poppinsTextTheme();
    return baseTextTheme.copyWith(
      headlineLarge: baseTextTheme.headlineLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
      headlineMedium: baseTextTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.bold,
        color: textColor,
      ),
      titleLarge: baseTextTheme.titleLarge?.copyWith(
        fontWeight: FontWeight.w600,
        color: textColor,
      ),
      bodyLarge: baseTextTheme.bodyLarge?.copyWith(
        color: textColor,
        fontSize: 16,
      ),
      bodyMedium: baseTextTheme.bodyMedium?.copyWith(
        color: textColor.withOpacity(0.8),
        fontSize: 14,
      ),
      labelLarge: baseTextTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }

  /// The light theme configuration for the application.
  static ThemeData get lightTheme {
    return ThemeData(
      brightness: Brightness.light,
      primaryColor: _primaryColor,
      scaffoldBackgroundColor: _lightScaffoldBackground,
      colorScheme: const ColorScheme.light(
        primary: _primaryColor,
        secondary: _accentColor,
        onPrimary: Colors.white,
        background: _lightScaffoldBackground,
      ),
      textTheme: _getTextTheme(_lightTextColor),

      // --- Component Themes --- //
      appBarTheme: const AppBarTheme(
        backgroundColor: _lightScaffoldBackground,
        elevation: 0,
        iconTheme: IconThemeData(color: _lightTextColor),
        titleTextStyle: TextStyle(
          color: _lightTextColor,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        color: _lightCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  /// The dark theme configuration for the application.
  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      primaryColor: _primaryColor,
      scaffoldBackgroundColor: _darkScaffoldBackground,
      colorScheme: const ColorScheme.dark(
        primary: _primaryColor,
        secondary: _accentColor,
        onPrimary: Colors.white,
        background: _darkScaffoldBackground,
      ),
      textTheme: _getTextTheme(_darkTextColor),

      // --- Component Themes --- //
      appBarTheme: const AppBarTheme(
        backgroundColor: _darkScaffoldBackground,
        elevation: 0,
        iconTheme: IconThemeData(color: _darkTextColor),
        titleTextStyle: TextStyle(
          color: _darkTextColor,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 4, // Higher elevation for better contrast in dark mode
        color: _darkCardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: _primaryColor,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
