import 'package:flutter/widgets.dart';

/// Card background artwork paths and pre-resized [ImageProvider]s.
///
/// Using [ResizeImage] ensures the 1774px source PNGs are decoded at a compact
/// target width once and cached in memory, preventing image decode jank while
/// scrolling lists of Surah and Ayat cards.
class AppBackgrounds {
  AppBackgrounds._();

  static const String _dir = 'assets/backgrouds';

  static const String quranMosquePortraitPath = '$_dir/splash_background.png';

  static const String playerMandalaPath = '$_dir/card_background.jpg';
  /// Cover of the recitation notification and lock screen.
  static const String mediaArtworkPath = '$_dir/media_artwork.png';
  static const String onboardingPath = '$_dir/onboarding.png';
  static const String appLogoPath = 'assets/logo/app_logo.png';

  /// Resized providers shared across cards (decoded once, cached by Flutter).
  static final ImageProvider quranMosquePortrait = ResizeImage(
    const AssetImage(quranMosquePortraitPath),
    width: 640,
  );
  static final ImageProvider playerMandala = ResizeImage(
    const AssetImage(playerMandalaPath),
    width: 800,
  );
  static const ImageProvider onboarding = AssetImage(onboardingPath);
  static final ImageProvider appLogo = ResizeImage(
    const AssetImage(appLogoPath),
    width: 512,
  );
}
