import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const background = Color(0xFFFFFDF5);
  static const foreground = Color(0xFF1E293B);
  static const muted = Color(0xFFF1F5F9);
  static const mutedForeground = Color(0xFF64748B);
  static const accent = Color(0xFF8B5CF6);
  static const accentForeground = Colors.white;
  static const secondary = Color(0xFFF472B6);
  static const tertiary = Color(0xFFFBBF24);
  static const quaternary = Color(0xFF34D399);
  static const border = Color(0xFFE2E8F0);
  static const input = Colors.white;
  static const card = Colors.white;
  static const ring = accent;
  static const brick = Color(0xFFA13D2E);
  static const navy = Color(0xFF2B4C5C);
}

class AppTheme {
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.light(
        primary: AppColors.accent,
        onPrimary: AppColors.accentForeground,
        secondary: AppColors.secondary,
        surface: AppColors.card,
        onSurface: AppColors.foreground,
        outline: AppColors.foreground,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.outfit(fontSize: 32, fontWeight: FontWeight.w800, color: AppColors.foreground),
        displayMedium: GoogleFonts.outfit(fontSize: 24, fontWeight: FontWeight.w700, color: AppColors.foreground),
        displaySmall: GoogleFonts.outfit(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.foreground),
        headlineMedium: GoogleFonts.outfit(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.foreground, letterSpacing: 0.08),
        bodyLarge: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w400, color: AppColors.foreground),
        bodyMedium: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.foreground),
        bodySmall: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w400, color: AppColors.mutedForeground),
        labelLarge: GoogleFonts.outfit(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.foreground, letterSpacing: 0.06),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.foreground,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.outfit(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.foreground, letterSpacing: 0.12),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.background,
        selectedItemColor: AppColors.accent,
        unselectedItemColor: AppColors.mutedForeground,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.input,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.foreground, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.foreground, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.accent, width: 2),
        ),
        labelStyle: GoogleFonts.outfit(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.mutedForeground, letterSpacing: 0.06),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.accent,
          foregroundColor: AppColors.accentForeground,
          textStyle: GoogleFonts.outfit(fontSize: 13, fontWeight: FontWeight.w700, letterSpacing: 0.06),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(9999), side: const BorderSide(color: AppColors.foreground, width: 2)),
          elevation: 0,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.card,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.foreground, width: 2)),
        margin: const EdgeInsets.symmetric(vertical: 8),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: AppColors.foreground, width: 2)),
      ),
    );
  }
}
