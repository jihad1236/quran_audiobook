import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';

enum _QuickAction {
  read('Read Quran', AppIcons.quran),
  listen('Listen', Icons.headphones_rounded),
  bookmarks('Bookmarks', AppIcons.bookmark),
  downloads('Downloads', Icons.download_for_offline_rounded),
  memorize('Memorize', Icons.psychology_rounded),
  search('Search', AppIcons.search);

  const _QuickAction(this.label, this.icon);

  final String label;
  final Object icon;

  void run(BuildContext context) {
    switch (this) {
      case read:
        context.goToTab(1);
      case listen:
        context.push(RouteNames.player);
      case bookmarks:
        context.goToTab(2);
      case downloads:
        context.push(RouteNames.downloads);
      case memorize:
        context.push(RouteNames.memorization);
      case search:
        context.push(RouteNames.search);
    }
  }
}

/// Sliver grid of shortcuts: 3 columns on phones, a single row of 6 when wide.
class QuickActionsGrid extends StatelessWidget {
  const QuickActionsGrid({super.key, this.wide = false});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    return SliverGrid.builder(
      itemCount: _QuickAction.values.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: wide ? 6 : 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: wide ? 1.15 : 1.0,
      ),
      itemBuilder: (context, index) =>
          _QuickActionTile(action: _QuickAction.values[index]),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({required this.action});

  final _QuickAction action;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.glass : AppColors.paper,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: () => action.run(context),
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.06),
                      blurRadius: 14,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(
                action.icon,
                color: isDark ? AppColors.softGold : AppColors.primary,
                size: 28,
              ),
              const SizedBox(height: 10),
              Text(
                action.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption(context).copyWith(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
