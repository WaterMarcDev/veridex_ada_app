import 'package:flutter/material.dart';

/// VeriDex Solutions ADA Brand Theme
/// Matches the exact color palette, typography, and styling of the web client.
class AppTheme {
  // Brand Palette
  static const Color primary = Color(0xFFFF5500);
  static const Color primaryHover = Color(0xFFE64A00);
  static const Color primaryGlow = Color(0x59FF5500);
  static const Color accent = Color(0xFFFFA114);
  static const Color accentOrange = Color(0xFFFF6A00);

  // Surfaces & Backgrounds
  static const Color bgDark = Color(0xFF080D19);
  static const Color bgNav = Color(0xFF0A0F1D);
  static const Color bgCard = Color(0xFF0F172A);
  static const Color bgCardHover = Color(0xFF131E36);
  static const Color bgInput = Color(0xFF090E1A);
  static const Color border = Color(0xFF1E293B);
  static const Color borderSubtle = Color(0x14FFFFFF);
  static const Color borderFocus = Color(0xFFFF6A00);

  // Typography Colors
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textTitle = Color(0xFFF8FAFC);
  static const Color textBody = Color(0xFF94A3B8);
  static const Color textMuted = Color(0xFF64748B);

  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Score Tiers
  static const Color scoreExcellent = Color(0xFF10B981);
  static const Color scoreGood = Color(0xFFF59E0B);
  static const Color scoreFair = Color(0xFFFF6A00);
  static const Color scorePoor = Color(0xFFEF4444);

  static Color getScoreColor(int score) {
    if (score >= 90) return scoreExcellent;
    if (score >= 70) return scoreGood;
    if (score >= 50) return scoreFair;
    return scorePoor;
  }

  static String getScoreDescription(int score) {
    if (score >= 90) return 'Excellent compliance. Few or no critical barriers detected.';
    if (score >= 70) return 'Good compliance. Some moderate or minor issues identified.';
    if (score >= 50) return 'Fair compliance. Several significant barriers require remediation.';
    return 'Poor compliance. Critical accessibility barriers detected that severely degrade access.';
  }

  static ThemeData get darkTheme {
    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: bgDark,
      primaryColor: primary,
      colorScheme: const ColorScheme.dark(
        primary: primary,
        secondary: accent,
        surface: bgCard,
        error: error,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: textBody,
        onError: Colors.white,
      ),
      fontFamily: 'Inter',
      appBarTheme: const AppBarTheme(
        backgroundColor: bgNav,
        foregroundColor: textWhite,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: textWhite,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          letterSpacing: -0.02,
        ),
      ),
      cardTheme: CardThemeData(
        color: bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgInput,
        hintStyle: const TextStyle(color: textMuted, fontSize: 14),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: border, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: borderFocus, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: error, width: 1),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.02,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: textWhite,
          side: const BorderSide(color: border, width: 1),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          textStyle: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(
        color: border,
        thickness: 1,
        space: 1,
      ),
    );
  }
}
