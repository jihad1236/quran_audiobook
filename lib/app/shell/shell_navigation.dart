import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import 'nav_destinations.dart';
import '../../core/constants/app_icons.dart';
import '../../core/shared/widgets/app_icon.dart';

class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.isDark,
    required this.onSelect,
  });

  final int currentIndex;
  final bool isDark;
  final ValueChanged<int> onSelect;

  static final _shadow = [
    BoxShadow(
      color: AppColors.primaryDark.withValues(alpha: 0.08),
      blurRadius: 20,
      offset: const Offset(0, -4),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        boxShadow: _shadow,
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
          child: Row(
            children: [
              for (var i = 0; i < navDestinations.length; i++)
                Expanded(
                  child: NavButton(
                    icon: navDestinations[i].icon,
                    label: navDestinations[i].label,
                    selected: i == currentIndex,
                    isDark: isDark,
                    onTap: () => onSelect(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class NavButton extends StatelessWidget {
  const NavButton({
    super.key,
    required this.icon,
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final Object icon;
  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = isDark ? AppColors.softGold : AppColors.primary;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 52,
              height: 34,
              decoration: BoxDecoration(
                gradient: selected ? AppGradients.brand : null,
                borderRadius: BorderRadius.circular(20),
              ),
              child: AppIcon(
                icon,
                size: 24,
                color: selected ? Colors.white : AppColors.muted,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11.5,
                color: selected ? active : AppColors.muted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Vertical navigation for tablet / desktop / web windows.
class SideRail extends StatelessWidget {
  const SideRail({
    super.key,
    required this.currentIndex,
    required this.isDark,
    required this.extended,
    required this.onSelect,
  });

  final int currentIndex;
  final bool isDark;
  final bool extended;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final width = extended ? 232.0 : 96.0;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(
          right: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: SizedBox(
        width: width,
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 20, 12, 16),
            child: Column(
              crossAxisAlignment: extended
                  ? CrossAxisAlignment.stretch
                  : CrossAxisAlignment.center,
              children: [
                _Brand(extended: extended, isDark: isDark),
                const SizedBox(height: 28),
                for (var i = 0; i < navDestinations.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: _RailItem(
                      icon: navDestinations[i].icon,
                      label: navDestinations[i].label,
                      selected: i == currentIndex,
                      extended: extended,
                      isDark: isDark,
                      onTap: () => onSelect(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  const _Brand({required this.extended, required this.isDark});

  final bool extended;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final mark = Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        gradient: AppGradients.brand,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const AppIcon(AppIcons.quran, color: Colors.white),
    );
    if (!extended) return mark;
    return Row(
      children: [
        mark,
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            'Quran Audiobook',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.headingMedium(context),
          ),
        ),
      ],
    );
  }
}

class _RailItem extends StatelessWidget {
  const _RailItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.extended,
    required this.isDark,
    required this.onTap,
  });

  final Object icon;
  final String label;
  final bool selected;
  final bool extended;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = isDark ? AppColors.softGold : AppColors.primary;
    final iconBox = AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: extended ? 40 : 52,
      height: extended ? 40 : 34,
      decoration: BoxDecoration(
        gradient: selected ? AppGradients.brand : null,
        borderRadius: BorderRadius.circular(extended ? 14 : 20),
      ),
      child: AppIcon(
        icon,
        size: 22,
        color: selected ? Colors.white : AppColors.muted,
      ),
    );
    final textStyle = TextStyle(
      fontSize: extended ? 14.5 : 11.5,
      color: selected ? active : AppColors.muted,
      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
    );
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: Tooltip(
        message: label,
        child: InkWell(
          onTap: onTap,
          focusColor: active.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
            child: extended
                ? Row(
                    children: [
                      iconBox,
                      const SizedBox(width: 14),
                      Text(label, style: textStyle),
                    ],
                  )
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      iconBox,
                      const SizedBox(height: 4),
                      Text(label, style: textStyle),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
