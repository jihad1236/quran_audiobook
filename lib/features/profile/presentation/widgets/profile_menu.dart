import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import 'profile_decoration.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';

enum _MenuEntry {
  bookmarks(AppIcons.bookmark, 'My Bookmarks'),
  history(Icons.history_rounded, 'Reading History'),
  memorization(Icons.psychology_rounded, 'Memorization'),
  tools(Icons.explore_rounded, 'Islamic Tools'),
  downloads(Icons.download_rounded, 'Downloads');

  const _MenuEntry(this.icon, this.title);

  final Object icon;
  final String title;

  void open(BuildContext context) {
    switch (this) {
      case bookmarks:
        context.goToTab(2);
      case history:
        context.push(RouteNames.progress);
      case memorization:
        context.push(RouteNames.memorization);
      case tools:
        context.goToTab(3);
      case downloads:
        context.push(RouteNames.downloads);
    }
  }
}

/// Static navigation card; never rebuilds from bloc state.
class ProfileMenu extends StatelessWidget {
  const ProfileMenu({super.key});

  @override
  Widget build(BuildContext context) {
    const entries = _MenuEntry.values;
    return Container(
      decoration: profileCardDecoration(context, 24),
      child: Column(
        children: [
          for (final e in entries) _MenuRow(entry: e, last: e == entries.last),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.entry, required this.last});

  final _MenuEntry entry;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: () => entry.open(context),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          border: last
              ? null
              : Border(
                  bottom: BorderSide(
                    color: isDark
                        ? AppColors.darkBorder
                        : AppColors.lightBorder,
                  ),
                ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isDark ? AppColors.glass : AppColors.mint,
                shape: BoxShape.circle,
              ),
              child: AppIcon(
                entry.icon,
                color: isDark ? AppColors.softGold : AppColors.primary,
                size: 20,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                entry.title,
                style: AppTextStyles.body(context).copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : AppColors.darkText,
                ),
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDark ? Colors.white70 : AppColors.slate,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }
}
