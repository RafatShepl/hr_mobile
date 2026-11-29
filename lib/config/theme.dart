import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Anvil Healthcare Solutions brand palette.
class AppColors {
  // Brand
  static const Color primary = Color(0xFF30B0F8);      // Anvil Blue
  static const Color primaryDark = Color(0xFF1E8FCC);
  static const Color primaryLight = Color(0xFFD8F0FE);

  static const Color accent = Color(0xFFA8E000);       // Anvil Green
  static const Color accentDark = Color(0xFF85B300);
  static const Color accentLight = Color(0xFFEEFAC8);

  // Semantic — keep alongside brand colors
  static const Color success = Color(0xFFA8E000);      // Reuse the brand green
  static const Color successLight = Color(0xFFEEFAC8);

  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);

  static const Color danger = Color(0xFFEF4444);
  static const Color dangerLight = Color(0xFFFEE2E2);

  // Neutrals — slightly cooler to match the brand
  static const Color gray50 = Color(0xFFF8FAFC);
  static const Color gray100 = Color(0xFFF1F5F9);
  static const Color gray200 = Color(0xFFE2E8F0);
  static const Color gray400 = Color(0xFF94A3B8);
  static const Color gray500 = Color(0xFF64748B);
  static const Color gray700 = Color(0xFF334155);
  static const Color gray900 = Color(0xFF0F172A);

  // Anvil brand surfaces
  static const Color brandDark = Color(0xFF000000);    // Logo background
}

class AppBrand {
  static const String name = 'Anvil';
  static const String tagline = 'Healthcare Solutions';
  static const String nameAr = 'أنفيل';
  static const String taglineAr = 'حلول الرعاية الصحية';

  static const String iconAsset = 'assets/images/anvil_icon.png';
  static const String fullLogoAsset = 'assets/images/anvil_logo_full.png';
  static const String darkLogoAsset = 'assets/images/anvil_logo_dark.png';
}

class AppTheme {
  static final ThemeData light = ThemeData(
    useMaterial3: true,
    primaryColor: AppColors.primary,
    scaffoldBackgroundColor: AppColors.gray50,

    textTheme: GoogleFonts.tajawalTextTheme(),

    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      secondary: AppColors.success,
      error: AppColors.danger,
    ),

    appBarTheme: AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.gray900,
      elevation: 0,
      centerTitle: true,
      titleTextStyle: GoogleFonts.tajawal(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppColors.gray900,
      ),
      iconTheme: const IconThemeData(color: AppColors.gray700),
    ),

    cardTheme: CardThemeData(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: Colors.white,
    ),

    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.gray200, width: 1.5),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.gray200, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    ),

    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: GoogleFonts.tajawal(fontSize: 14, fontWeight: FontWeight.w700),
      ),
    ),
  );
}
