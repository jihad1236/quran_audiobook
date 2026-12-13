import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/shared/widgets/quran_mini_player.dart';
import '../../features/audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../router/route_names.dart';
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
        const _MiniPlayerHost(),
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

/// Rebuilds only when what the bar *shows* changes (track, reciter, playing) -
/// progress ticks are handled by the inner selector so the shell tree is
/// untouched during playback.
class _MiniPlayerHost extends StatelessWidget {
  const _MiniPlayerHost();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      AudioPlayerBloc,
      AudioPlayerState,
      ({String? title, String? arabic, String? reciter, bool playing})
    >(
      selector: (s) => (
        title: s.currentSurah?.nameEnglish,
        arabic: s.currentSurah?.nameArabic,
        reciter: s.selectedReciter?.name,
        playing: s.isPlaying,
      ),
      builder: (context, v) {
        if (v.title == null) return const SizedBox.shrink();
        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppDimensions.readingMaxWidth,
            ),
            child: BlocSelector<AudioPlayerBloc, AudioPlayerState, double>(
              selector: (s) => s.progress,
              builder: (context, progress) => QuranMiniPlayer(
                title: v.title!,
                arabicTitle: v.arabic,
                subtitle: v.reciter ?? 'Mishary Alafasy',
                isPlaying: v.playing,
                progress: progress,
                onPlayPause: () => context.read<AudioPlayerBloc>().add(
                  const TogglePlayPauseEvent(),
                ),
                onTap: () => context.push(RouteNames.player),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Keeps the mint scaffold colour behind letterboxed content on huge windows.
Color shellBackground(bool isDark) => isDark ? AppColors.night : AppColors.mist;
