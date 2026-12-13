import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';

/// White / glass rounded card decoration shared by the profile sections.
BoxDecoration profileCardDecoration(BuildContext context, double radius) {
  final isDark = Theme.of(context).brightness == Brightness.dark;
  return BoxDecoration(
    color: isDark ? AppColors.glass : Colors.white,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
    ),
    boxShadow: isDark
        ? null
        : [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
  );
}
