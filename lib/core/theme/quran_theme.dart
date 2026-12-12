import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class QuranAppColors {
  static const emerald = Color(0xFF064E3B);
  static const deepGreen = Color(0xFF022C22);
  static const darkSurface = Color(0xFF073B2F);
  static const darkSurfaceElevated = Color(0xFF0A5A43);
  static const green = Color(0xFF047857);
  static const gold = Color(0xFFD4AF37);
  static const softGold = Color(0xFFF5D98B);
  static const cream = Color(0xFFF8F5EB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE4EEE6);
  static const darkBorder = Color(0x1FFFFFFF);
  static const muted = Color(0xFF94A3A1);
  static const darkText = Color(0xFF0F2922);
  // Light-theme palette (green / mint, per the new design).
  static const primary = Color(0xFF0B5D3B);
  static const primaryDark = Color(0xFF07452B);
  static const mint = Color(0xFFDCF1E3);
  static const mist = Color(0xFFF3F8F2);
  static const paper = Color(0xFFFBF8F1);
}

class QuranAppTextStyles {
  QuranAppTextStyles._();

  static TextStyle headingLarge(BuildContext context) => GoogleFonts.manrope(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: Theme.of(context).colorScheme.onSurface,
    letterSpacing: -0.3,
  );

  static TextStyle headingMedium(BuildContext context) => GoogleFonts.manrope(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: Theme.of(context).colorScheme.onSurface,
  );

  static TextStyle headingSmall(BuildContext context) => GoogleFonts.manrope(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: Theme.of(context).colorScheme.onSurface,
  );

  static TextStyle body(BuildContext context) => GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: Theme.of(context).colorScheme.onSurface,
  );

  static TextStyle caption(BuildContext context) => GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: QuranAppColors.muted,
  );

  static TextStyle arabicQuran({
    double fontSize = 28,
    String fontFamily = 'Amiri Quran',
    Color? color,
  }) {
    if (fontFamily == 'Scheherazade New') {
      return GoogleFonts.scheherazadeNew(
        fontSize: fontSize,
        height: 2.0,
        color: color,
      );
    }
    return GoogleFonts.amiriQuran(
      fontSize: fontSize,
      height: 2.0,
      color: color,
    );
  }

  static TextStyle bangla(BuildContext context, {double fontSize = 14}) =>
      GoogleFonts.notoSansBengali(
        fontSize: fontSize,
        height: 1.6,
        color: Theme.of(context).colorScheme.onSurface,
      );
}

class QuranAppTheme {
  static TextTheme _interTextTheme(TextTheme base, Color color) {
    TextStyle inter(TextStyle? s) =>
        GoogleFonts.inter(textStyle: s, color: color);
    return base.copyWith(
      displayLarge: inter(base.displayLarge),
      displayMedium: inter(base.displayMedium),
      displaySmall: inter(base.displaySmall),
      headlineLarge: inter(base.headlineLarge),
      headlineMedium: inter(base.headlineMedium),
      headlineSmall: inter(base.headlineSmall),
      titleLarge: inter(base.titleLarge),
      titleMedium: inter(base.titleMedium),
      titleSmall: inter(base.titleSmall),
      bodyLarge: inter(base.bodyLarge),
      bodyMedium: inter(base.bodyMedium),
      bodySmall: inter(base.bodySmall),
      labelLarge: inter(base.labelLarge),
      labelMedium: inter(base.labelMedium),
      labelSmall: inter(base.labelSmall),
    );
  }

  static ThemeData dark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: QuranAppColors.deepGreen,
      colorScheme: const ColorScheme.dark(
        primary: QuranAppColors.green,
        onPrimary: Colors.white,
        secondary: QuranAppColors.gold,
        onSecondary: QuranAppColors.deepGreen,
        surface: QuranAppColors.darkSurface,
        onSurface: Colors.white,
      ),
      textTheme: _interTextTheme(base.textTheme, Colors.white),
      appBarTheme: AppBarTheme(
        backgroundColor: QuranAppColors.deepGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.manrope(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: QuranAppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: QuranAppColors.darkBorder),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: QuranAppColors.emerald,
        selectedItemColor: QuranAppColors.gold,
        unselectedItemColor: QuranAppColors.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: QuranAppColors.darkSurface,
        hintStyle: const TextStyle(color: QuranAppColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: QuranAppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: QuranAppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: QuranAppColors.gold, width: 1.4),
        ),
      ),
      dividerTheme: const DividerThemeData(color: QuranAppColors.darkBorder),
    );
  }

  static ThemeData light() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.light,
      scaffoldBackgroundColor: QuranAppColors.mist,
      colorScheme: const ColorScheme.light(
        primary: QuranAppColors.primary,
        onPrimary: Colors.white,
        secondary: QuranAppColors.gold,
        onSecondary: QuranAppColors.deepGreen,
        surface: QuranAppColors.lightSurface,
        onSurface: QuranAppColors.darkText,
      ),
      textTheme: _interTextTheme(base.textTheme, QuranAppColors.darkText),
      appBarTheme: AppBarTheme(
        backgroundColor: QuranAppColors.mist,
        surfaceTintColor: Colors.transparent,
        foregroundColor: QuranAppColors.darkText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.manrope(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: QuranAppColors.darkText,
        ),
      ),
      cardTheme: CardThemeData(
        color: QuranAppColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: QuranAppColors.lightBorder),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: QuranAppColors.lightSurface,
        selectedItemColor: QuranAppColors.primary,
        unselectedItemColor: QuranAppColors.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 4,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: QuranAppColors.lightSurface,
        hintStyle: const TextStyle(color: QuranAppColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: QuranAppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: QuranAppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(
            color: QuranAppColors.primary,
            width: 1.4,
          ),
        ),
      ),
      dividerTheme: const DividerThemeData(color: QuranAppColors.lightBorder),
    );
  }
}
