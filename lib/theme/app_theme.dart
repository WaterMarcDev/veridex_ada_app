import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// VeriDex Solutions ADA Brand Theme
/// Refined "Old Money" Clean Minimalistic Obsidian + Warm Alabaster Aesthetics.
class AppTheme {
  // Brand Palette (Refined Minimalistic Copper & Antique Gold)
  static const Color primary = Color(0xFFD95D24);
  static const Color primaryHover = Color(0xFFC44E18);
  static const Color primaryGlow = Color(0x24D95D24);
  static const Color accent = Color(0xFFD4A359);
  static const Color accentOrange = Color(0xFFE06D3B);

  // Obsidian Minimalist Surfaces
  static const Color bgDark = Color(0xFF0A0E17);
  static const Color bgNav = Color(0xFF0A0E17);
  static const Color bgCard = Color(0xFF101624);
  static const Color bgCardHover = Color(0xFF151D2E);
  static const Color bgInput = Color(0xFF080B13);
  static const Color border = Color(0x1AF4F0E8);
  static const Color borderSubtle = Color(0x0FF4F0E8);
  static const Color borderFocus = Color(0xFFD4A359);

  // Warm Alabaster Typography Colors
  static const Color textWhite = Color(0xFFF8F5EF);
  static const Color textTitle = Color(0xFFF4F0E8);
  static const Color textBody = Color(0xFFB8B3A8);
  static const Color textMuted = Color(0xFF7E7A71);

  // Status Colors
  static const Color success = Color(0xFF2EA87E);
  static const Color warning = Color(0xFFD4A359);
  static const Color error = Color(0xFFE05A5A);
  static const Color info = Color(0xFF64748B);

  // Score Tiers
  static const Color scoreExcellent = Color(0xFF2EA87E);
  static const Color scoreGood = Color(0xFFD4A359);
  static const Color scoreFair = Color(0xFFE06D3B);
  static const Color scorePoor = Color(0xFFE05A5A);

  /// Editorial serif font ("Cormorant Garamond") for headings and hero titles.
  static TextStyle displaySerif({
    double fontSize = 26,
    FontWeight fontWeight = FontWeight.w600,
    Color color = textTitle,
    double letterSpacing = -0.3,
    double? height,
  }) {
    return GoogleFonts.cormorantGaramond(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      letterSpacing: letterSpacing,
      height: height,
    );
  }

  /// Architectural tabular monospace font ("IBM Plex Mono") for scores & code.
  static TextStyle mono({
    double fontSize = 13,
    FontWeight fontWeight = FontWeight.w500,
    Color color = textWhite,
    double? height,
  }) {
    return GoogleFonts.ibmPlexMono(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
    );
  }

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
    final baseTextTheme = GoogleFonts.plusJakartaSansTextTheme(
      ThemeData.dark().textTheme,
    ).apply(
      bodyColor: textBody,
      displayColor: textTitle,
    );

    return ThemeData(
      brightness: Brightness.dark,
      useMaterial3: true,
      scaffoldBackgroundColor: bgDark,
      primaryColor: primary,
      textTheme: baseTextTheme.copyWith(
        displayLarge: displaySerif(fontSize: 34),
        displayMedium: displaySerif(fontSize: 28),
        headlineLarge: displaySerif(fontSize: 26),
        headlineMedium: displaySerif(fontSize: 22),
      ),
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
      appBarTheme: AppBarTheme(
        backgroundColor: bgNav,
        foregroundColor: textWhite,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          color: textWhite,
          fontSize: 17,
          fontWeight: FontWeight.w600,
          letterSpacing: -0.02,
        ),
      ),
      cardTheme: CardThemeData(
        color: bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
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
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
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
          textStyle: GoogleFonts.plusJakartaSans(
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
