import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const forest = Color(0xFF14352A);
  static const leaf = Color(0xFF2F6B4F);
  static const citrus = Color(0xFFFF8A3D);
  static const lime = Color(0xFFD4F25A);
  static const cream = Color(0xFFF7F6EE);
  static const ink = Color(0xFF1B2A24);
}

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.cream,
        colorScheme: ColorScheme.fromSeed(
            seedColor: AppColors.leaf,
            primary: AppColors.forest,
            secondary: AppColors.citrus),
        textTheme: GoogleFonts.outfitTextTheme()
            .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink),
      );
}
