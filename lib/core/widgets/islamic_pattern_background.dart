import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../constants/app_vectors.dart';
import '../theme/quran_theme.dart';

class IslamicPatternBackground extends StatelessWidget {
  const IslamicPatternBackground({
    super.key,
    required this.child,
    this.opacity = 0.08,
    this.showMosque = false,
  });

  final Widget child;
  final double opacity;
  final bool showMosque;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final tint = isDark ? QuranAppColors.softGold : QuranAppColors.emerald;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: Opacity(
              opacity: opacity,
              child: SvgPicture.asset(
                AppVectors.geometricPattern,
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
              ),
            ),
          ),
        ),
        if (showMosque)
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: IgnorePointer(
              child: Opacity(
                opacity: opacity * 1.4,
                child: SvgPicture.asset(
                  AppVectors.mosqueSilhouette,
                  fit: BoxFit.fitWidth,
                  colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
                ),
              ),
            ),
          ),
        child,
      ],
    );
  }
}
