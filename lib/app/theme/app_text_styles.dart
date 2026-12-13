import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';

class AppTextStyles {
  AppTextStyles._();

  // Cached base styles so GoogleFonts isn't invoked on every build() call.
  static final TextStyle _jakarta = GoogleFonts.plusJakartaSans();
  static final TextStyle _amiriQuran = GoogleFonts.amiriQuran();
  static final TextStyle _scheherazade = GoogleFonts.scheherazadeNew();
  static final TextStyle _notoBengali = GoogleFonts.notoSansBengali();

  static TextStyle headingLarge(BuildContext context) => _jakarta.copyWith(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    color: Theme.of(context).colorScheme.onSurface,
    letterSpacing: -0.3,
  );

  static TextStyle headingMedium(BuildContext context) => _jakarta.copyWith(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: Theme.of(context).colorScheme.onSurface,
  );

  static TextStyle headingSmall(BuildContext context) => _jakarta.copyWith(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: Theme.of(context).colorScheme.onSurface,
  );

  static TextStyle body(BuildContext context) => _jakarta.copyWith(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.5,
    color: Theme.of(context).colorScheme.onSurface,
  );

  static TextStyle caption(BuildContext context) => _jakarta.copyWith(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: AppColors.muted,
  );

  static TextStyle arabicQuran({
    double fontSize = 28,
    String fontFamily = 'Amiri Quran',
    Color? color,
  }) {
    final base = fontFamily == 'Scheherazade New'
        ? _scheherazade
        : _amiriQuran;
    return base.copyWith(fontSize: fontSize, height: 2.0, color: color);
  }

  static TextStyle bangla(BuildContext context, {double fontSize = 14}) =>
      _notoBengali.copyWith(
        fontSize: fontSize,
        height: 1.6,
        color: Theme.of(context).colorScheme.onSurface,
      );
}
