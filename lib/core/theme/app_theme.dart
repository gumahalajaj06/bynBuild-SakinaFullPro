import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const emerald = Color(0xFF0B6B57);
  static const deepGreen = Color(0xFF053B30);
  static const night = Color(0xFF04201B);
  static const nightCard = Color(0xFF0A2F27);
  static const gold = Color(0xFFD4AF37);
  static const softGold = Color(0xFFE9D8A6);
  static const ivory = Color(0xFFFBF7EC);
}

class AppTheme {
  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness b) {
    final dark = b == Brightness.dark;
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: b,
    ).copyWith(secondary: AppColors.gold);
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: dark ? AppColors.night : AppColors.ivory,
    );
    return base.copyWith(
      textTheme: GoogleFonts.cairoTextTheme(base.textTheme),
      appBarTheme: AppBarTheme(
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: dark ? Colors.white : AppColors.deepGreen,
        titleTextStyle: GoogleFonts.cairo(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: dark ? Colors.white : AppColors.deepGreen,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: dark ? AppColors.nightCard : Colors.white,
        indicatorColor: AppColors.gold.withOpacity(0.28),
        labelTextStyle: WidgetStatePropertyAll(
          GoogleFonts.cairo(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

bool isDark(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
