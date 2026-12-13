import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTheme {
  AppTheme._();

  static final ThemeData _light = _buildLight();
  static final ThemeData _dark = _buildDark();

  /// Built once and cached (rebuilding ThemeData is expensive).
  static ThemeData light() => _light;
  static ThemeData dark() => _dark;

  // Android/iOS keep their native transitions; desktop/web get a fade-based
  // one instead of the stretchy mobile slide.
  static const _pageTransitions = PageTransitionsTheme(
    builders: {
      TargetPlatform.android: ZoomPageTransitionsBuilder(),
      TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
      TargetPlatform.macOS: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.windows: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.linux: FadeForwardsPageTransitionsBuilder(),
      TargetPlatform.fuchsia: ZoomPageTransitionsBuilder(),
    },
  );

  static const _scrollbarTheme = ScrollbarThemeData(
    thickness: WidgetStatePropertyAll(6),
    radius: Radius.circular(8),
    thumbVisibility: WidgetStatePropertyAll(false),
  );

  static TextTheme _interTextTheme(TextTheme base, Color color) {
    TextStyle inter(TextStyle? s) =>
        GoogleFonts.plusJakartaSans(textStyle: s, color: color);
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

  static ThemeData _buildDark() {
    final base = ThemeData.dark(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.dark,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      pageTransitionsTheme: _pageTransitions,
      scrollbarTheme: _scrollbarTheme,
      scaffoldBackgroundColor: AppColors.deepGreen,
      colorScheme: const ColorScheme.dark(
        primary: AppColors.greenBright,
        onPrimary: Colors.white,
        secondary: AppColors.softGold,
        onSecondary: AppColors.deepGreen,
        surface: AppColors.darkSurface,
        onSurface: Colors.white,
      ),
      textTheme: _interTextTheme(base.textTheme, Colors.white),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.darkBorder),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.emerald,
        selectedItemColor: AppColors.softGold,
        unselectedItemColor: AppColors.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.darkSurface,
        hintStyle: const TextStyle(color: AppColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.gold, width: 1.4),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.darkBorder),
    );
  }

  static ThemeData _buildLight() {
    final base = ThemeData.light(useMaterial3: true);
    return base.copyWith(
      brightness: Brightness.light,
      visualDensity: VisualDensity.adaptivePlatformDensity,
      pageTransitionsTheme: _pageTransitions,
      scrollbarTheme: _scrollbarTheme,
      scaffoldBackgroundColor: AppColors.mist,
      colorScheme: const ColorScheme.light(
        primary: AppColors.primary,
        onPrimary: Colors.white,
        primaryContainer: AppColors.mint,
        onPrimaryContainer: AppColors.primaryDark,
        secondary: AppColors.gold,
        onSecondary: AppColors.deepGreen,
        surface: AppColors.lightSurface,
        onSurface: AppColors.darkText,
        onSurfaceVariant: AppColors.slate,
        outline: AppColors.lightBorder,
      ),
      textTheme: _interTextTheme(base.textTheme, AppColors.darkText),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.darkText,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: GoogleFonts.plusJakartaSans(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: AppColors.darkText,
        ),
      ),
      cardTheme: CardThemeData(
        color: AppColors.lightSurface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: AppColors.lightBorder),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.lightSurface,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.muted,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.lightSurface,
        hintStyle: const TextStyle(color: AppColors.muted),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
        ),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.lightBorder),
    );
  }
}
