import 'package:flutter/widgets.dart';

/// Card background artwork paths and pre-resized [ImageProvider]s.
///
/// Using [ResizeImage] ensures the 1774px source PNGs are decoded at a compact
/// target width once and cached in memory, preventing image decode jank while
/// scrolling lists of Surah and Ayat cards.
class AppBackgrounds {
  AppBackgrounds._();

  static const String _dir = 'assets/backgrouds';

  static const String emeraldGradientPath =
      '$_dir/Emerald Gradient UI Card Background.png';
  static const String islamicOrnamentalPath =
      '$_dir/Emerald Islamic Ornamental Card Background.png';
  static const String mosqueGradientPath =
      '$_dir/Emerald Mosque Gradient Card.png';
  static const String quranMosquePortraitPath =
      '$_dir/Emerald Quran Mosque Card Background.png';
  static const String quranRehalPath =
      '$_dir/Emerald Quran on Wooden Rehal.png';
  static const String playerMandalaPath =
      '$_dir/d852880b-a56d-4312-b121-32f77ac5286c.jpg';
  static const String appLogoPath = 'assets/logo/app_logo.png';

  /// Resized providers shared across cards (decoded once, cached by Flutter).
  static final ImageProvider emeraldGradient = ResizeImage(
    const AssetImage(emeraldGradientPath),
    width: 720,
  );
  static final ImageProvider islamicOrnamental = ResizeImage(
    const AssetImage(islamicOrnamentalPath),
    width: 800,
  );
  static final ImageProvider mosqueGradient = ResizeImage(
    const AssetImage(mosqueGradientPath),
    width: 720,
  );
  static final ImageProvider quranMosquePortrait = ResizeImage(
    const AssetImage(quranMosquePortraitPath),
    width: 640,
  );
  static final ImageProvider quranRehal = ResizeImage(
    const AssetImage(quranRehalPath),
    width: 800,
  );
  static final ImageProvider playerMandala = ResizeImage(
    const AssetImage(playerMandalaPath),
    width: 720,
  );
  static final ImageProvider appLogo = ResizeImage(
    const AssetImage(appLogoPath),
    width: 512,
  );
}
