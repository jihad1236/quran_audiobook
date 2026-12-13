import 'package:flutter/material.dart';

/// Tilawa palette, sampled from the UX Pilot design ("Tilawa" page).
class AppColors {
  AppColors._();

  // Brand greens (dark -> light).
  static const night = Color(0xFF03241A); // player / splash gradient start
  static const deepGreen = Color(0xFF03241A);
  static const emerald = Color(0xFF06422D); // hero card start
  static const primaryDark = Color(0xFF095238); // mini player, selected text
  static const primary = Color(0xFF157D55); // main accent / active nav
  static const green = Color(0xFF188158);
  static const greenBright = Color(0xFF31AC79); // gradient end of pills
  static const greenLight = Color(0xFF35B27E); // hero card gradient end
  static const playerEnd = Color(0xFF0E8959); // player / splash gradient end

  // Gold accents.
  static const gold = Color(0xFFC9A45C); // labels, bookmark, arabic accents
  static const softGold = Color(0xFFE8CF98); // arabic on dark backgrounds

  // Mint surfaces (light theme).
  static const mist = Color(0xFFEEFBF4); // scaffold
  static const mintWash = Color(0xFFE3F7ED); // top of scaffold wash
  static const mint = Color(0xFFDCF5E8); // chips, badges, borders
  static const mintSoft = Color(0xFFEFFBF5); // unselected chip fill
  static const paper = Color(0xFFFFFFFF);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightBorder = Color(0xFFE3F5EC);

  // Neutrals (slate), as used for text in the design.
  static const darkText = Color(0xFF0F172A);
  static const slate = Color(0xFF475569); // body copy
  static const muted = Color(0xFF94A3B8); // captions, inactive icons

  // Dark theme surfaces.
  static const darkSurface = Color(0xFF07382A);
  static const darkSurfaceElevated = Color(0xFF0C5038);
  static const darkBorder = Color(0x1FFFFFFF);
  static const glass = Color(0x29FFFFFF); // translucent tiles on dark gradients
}

/// Shared gradients so every screen uses the same ones.
class AppGradients {
  AppGradients._();

  /// "Continue reading" hero card.
  static const hero = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.emerald, AppColors.greenLight],
  );

  /// Full-screen dark backgrounds: splash, onboarding, player.
  static const night = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [AppColors.night, AppColors.playerEnd],
  );

  /// Active nav pill, primary buttons, selected chips.
  static const brand = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.primaryDark, AppColors.greenBright],
  );

  /// Mini player bar.
  static const miniPlayer = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [AppColors.primaryDark, AppColors.playerEnd],
  );

  /// Light scaffold wash behind screens (subtle darker greenish tint).
  static const scaffold = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFCDEEE0), Color(0xFFE0F4EA), Color(0xFFD4EEE2)],
    stops: [0.0, 0.5, 1.0],
  );
}
