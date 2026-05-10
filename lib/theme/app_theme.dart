
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {

  static const Color primary = Color(0xFFE53935); // Rouge
  static const Color secondary  = Color(0xFF43E6C5); // Turquoise
  static const Color accent     = Color(0xFFFFB347); // Orange doux
  static const Color bg         = Color(0xFFF4F6FB); // Fond gris clair
  static const Color card       = Color(0xFFFFFFFF); // Blanc
  static const Color dark       = Color(0xFF1E1E2E); // Bleu très sombre
  static const Color textMain   = Color(0xFF1E1E2E);
  static const Color textSub    = Color(0xFF6B7280);
  static const Color border     = Color(0xFFE5E7EB);
  static const Color success    = Color(0xFF10B981);
  static const Color warning    = Color(0xFFF59E0B);
  static const Color error      = Color(0xFFEF4444);

  static const LinearGradient primaryGrad = LinearGradient(
    colors: [Color(0xFFE53935), Color(0xFFB71C1C)],
  );
  static const LinearGradient secondaryGrad = LinearGradient(
    colors: [Color(0xFF43E6C5), Color(0xFF06B6D4)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const LinearGradient cardGrad = LinearGradient(
    colors: [Color(0xFF6C63FF), Color(0xFF43E6C5)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get theme => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: AppColors.bg,
    colorScheme: ColorScheme.light(
      primary: AppColors.primary,
      secondary: AppColors.secondary,
      surface: AppColors.card,
    ),
    textTheme: GoogleFonts.poppinsTextTheme(),
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.bg,
      elevation: 0,
      titleTextStyle: GoogleFonts.poppins(
        color: AppColors.textMain, fontWeight: FontWeight.w700, fontSize: 20),
      iconTheme: const IconThemeData(color: AppColors.textMain),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        padding: const EdgeInsets.symmetric(vertical: 15),
        textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600, fontSize: 15),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 2),
      ),
      hintStyle: GoogleFonts.poppins(color: AppColors.textSub, fontSize: 14),
    ),
  );
}
