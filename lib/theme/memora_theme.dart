import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../widgets/modern_animations.dart';

class MemoraTheme {
  // Brand Color Palette from Figma Mockup
  static const Color primaryPink = Color(0xFFFF8FA3);
  static const Color primaryDarkPink = Color(0xFFFF6384);
  static const Color primaryLightPink = Color(0xFFFFCCD5);
  static const Color softPinkBg = Color(0xFFFFF0F3);
  static const Color creamyWhite = Color(0xFFFFFDFD);
  static const Color surfacePink = Color(0xFFFFF5F7);
  static const Color pastelBlue = Color(0xFFC7E0FA);
  static const Color pastelLavender = Color(0xFFE2DCFF);
  static const Color pastelMint = Color(0xFFD3F2E3);
  static const Color pastelYellow = Color(0xFFFFF2B2);
  
  // Text Colors
  static const Color textDark = Color(0xFF2D3142);
  static const Color textMedium = Color(0xFF5D647B);
  static const Color textLight = Color(0xFF9CA3AF);
  static const Color borderPink = Color(0xFFFFE0E6);

  static ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: softPinkBg,
      primaryColor: primaryPink,
      fontFamily: GoogleFonts.poppins().fontFamily,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryPink,
        primary: primaryPink,
        secondary: pastelLavender,
        surface: creamyWhite,
      ),
      textTheme: TextTheme(
        displayLarge: GoogleFonts.poppins(
          fontSize: 32,
          fontWeight: FontWeight.bold,
          color: textDark,
        ),
        headlineLarge: GoogleFonts.poppins(
          fontSize: 26,
          fontWeight: FontWeight.bold,
          color: textDark,
        ),
        headlineMedium: GoogleFonts.poppins(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
        titleLarge: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: textDark,
        ),
        titleMedium: GoogleFonts.poppins(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: textDark,
        ),
        bodyLarge: GoogleFonts.nunito(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: textDark,
        ),
        bodyMedium: GoogleFonts.nunito(
          fontSize: 14,
          fontWeight: FontWeight.normal,
          color: textMedium,
        ),
        labelLarge: GoogleFonts.poppins(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryPink,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryDarkPink,
          side: const BorderSide(color: borderPink, width: 1.5),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          textStyle: GoogleFonts.poppins(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      splashFactory: InkSparkle.splashFactory,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: MemoraPageTransitionsBuilder(),
          TargetPlatform.iOS: MemoraPageTransitionsBuilder(),
          TargetPlatform.windows: MemoraPageTransitionsBuilder(),
          TargetPlatform.macOS: MemoraPageTransitionsBuilder(),
          TargetPlatform.linux: MemoraPageTransitionsBuilder(),
          TargetPlatform.fuchsia: MemoraPageTransitionsBuilder(),
        },
      ),
    );
  }
}
