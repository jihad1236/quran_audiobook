import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../app/theme/app_colors.dart';
import '../../constants/app_vectors.dart';

/// Decorative SVG pattern behind [child]. The pattern is static, so it lives
/// in its own repaint layer and uses an alpha tint instead of an `Opacity`
/// (no `saveLayer`).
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
    final tint = isDark ? AppColors.softGold : AppColors.emerald;
    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: SvgPicture.asset(
                AppVectors.geometricPattern,
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  tint.withValues(alpha: opacity),
                  BlendMode.srcIn,
                ),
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
              child: RepaintBoundary(
                child: SvgPicture.asset(
                  AppVectors.mosqueSilhouette,
                  fit: BoxFit.fitWidth,
                  colorFilter: ColorFilter.mode(
                    tint.withValues(alpha: (opacity * 1.4).clamp(0.0, 1.0)),
                    BlendMode.srcIn,
                  ),
                ),
              ),
            ),
          ),
        child,
      ],
    );
  }
}
