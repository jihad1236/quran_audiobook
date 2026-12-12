import 'package:flutter/material.dart';

import '../../../core/constants/app_vectors.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/app_svg_icon.dart';

/// Circular night-mosque artwork with a thin gold ring.
class PlayerArtwork extends StatelessWidget {
  const PlayerArtwork({super.key, this.size = 220});
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: QuranAppColors.gold.withValues(alpha: 0.55)),
      ),
      child: ClipOval(
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF0E5A40), Color(0xFF0A3D2D)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: size * 0.12,
                child: Icon(
                  Icons.nightlight_round,
                  size: size * 0.2,
                  color: QuranAppColors.softGold,
                ),
              ),
              Positioned(
                bottom: size * 0.2,
                child: Opacity(
                  opacity: 0.55,
                  child: AppSvgIcon(
                    AppVectors.mosqueSilhouette,
                    size: size * 0.8,
                    color: const Color(0xFFA9C4B7),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                height: size * 0.3,
                child: const DecoratedBox(
                  decoration: BoxDecoration(color: Color(0xFFD9CDAE)),
                ),
              ),
              Positioned(
                bottom: size * 0.07,
                child: AppSvgIcon(
                  AppVectors.quran,
                  size: size * 0.36,
                  color: const Color(0xFF6B4A2B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
