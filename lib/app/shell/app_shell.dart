import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/audio_player/presentation/widgets/mini_player_host.dart';
import '../theme/app_colors.dart';
import '../theme/app_dimensions.dart';
import 'shell_navigation.dart';

/// Hosts the five tabs. Phones get a bottom bar; tablets/desktop/web get a
/// side rail so wide windows are used properly. The mini-player is docked
/// above the bar / at the bottom of the content area.
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  void _select(int index) => navigationShell.goBranch(
    index,
    initialLocation: index == navigationShell.currentIndex,
  );

  @override
  Widget build(BuildContext context) {
    final wide = context.isExpanded;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final body = Column(
      children: [
        Expanded(child: navigationShell),
        MiniPlayerHost(safeBottom: wide),
        if (!wide)
          BottomNavBar(
            currentIndex: navigationShell.currentIndex,
            isDark: isDark,
            onSelect: _select,
          ),
      ],
    );
    return Scaffold(
      body: wide
          ? Row(
              children: [
                SideRail(
                  currentIndex: navigationShell.currentIndex,
                  isDark: isDark,
                  extended: context.screenWidth >= Breakpoints.expanded,
                  onSelect: _select,
                ),
                Expanded(child: body),
              ],
            )
          : body,
    );
  }
}

// Keeps the mint scaffold colour behind letterboxed content on huge windows.
Color shellBackground(bool isDark) => isDark ? AppColors.night : AppColors.mist;
