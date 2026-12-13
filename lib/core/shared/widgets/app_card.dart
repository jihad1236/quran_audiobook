import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Rounded themed surface used by most cards in the app.
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.highlight = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final bool highlight;

  static final _shadow = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.05),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];
  static final _radius = BorderRadius.circular(20);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final border = highlight
        ? AppColors.gold
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: _radius,
      child: InkWell(
        borderRadius: _radius,
        onTap: onTap,
        child: Ink(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: _radius,
            border: Border.all(color: border, width: highlight ? 1.4 : 1),
            boxShadow: isDark ? null : _shadow,
          ),
          child: child,
        ),
      ),
    );
  }
}
