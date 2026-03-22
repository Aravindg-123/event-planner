import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Backgrounds
  static const Color background = Color(0xFF000000);
  static const Color surfaceDark = Color(0xFF050510);
  static const Color cardSurface = Color(0x1AFFFFFF); // ~10% white for glass effect

  // Neon accents
  static const Color neonBlue = Color(0xFF00D4FF);
  static const Color neonPink = Color(0xFFFF2D78);
  static const Color neonCyan = Color(0xFF00FFEA);
  static const Color neonPurple = Color(0xFF8B5CF6);

  // Glow colors (with opacity)
  static Color neonBlueGlow = const Color(0xFF00D4FF).withOpacity(0.35);
  static Color neonPinkGlow = const Color(0xFFFF2D78).withOpacity(0.35);
  static Color neonCyanGlow = const Color(0xFF00FFEA).withOpacity(0.4);

  // Text
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB0B8D0);
  static const Color textMuted = Color(0xFF5A6180);

  // Status
  static const Color online = Color(0xFF00FFEA);
  static const Color offline = Color(0xFF555567);
}

class AppTheme {
  static ThemeData get dark {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: AppColors.background,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.neonBlue,
        secondary: AppColors.neonPink,
        surface: AppColors.surfaceDark,
      ),
      textTheme: GoogleFonts.outfitTextTheme(
        const TextTheme(
          displayLarge: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w700),
          displayMedium: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
          bodyLarge: TextStyle(color: AppColors.textPrimary),
          bodyMedium: TextStyle(color: AppColors.textSecondary),
          labelLarge: TextStyle(color: AppColors.textPrimary, fontWeight: FontWeight.w600),
        ),
      ),
      useMaterial3: true,
    );
  }
}
