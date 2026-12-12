import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/quran_mini_player.dart';
import '../../audio_player/bloc/audio_player_bloc.dart';
import '../../audio_player/screens/audio_player_screen.dart';
import '../../bookmarks/screens/bookmarks_screen.dart';
import '../../home/screens/home_screen.dart';
import '../../profile/screens/profile_screen.dart';
import '../../quran/screens/quran_library_screen.dart';
import '../bloc/navigation_cubit.dart';

class MainShellScreen extends StatelessWidget {
  const MainShellScreen({super.key});

  static const List<Widget> _pages = [
    HomeScreen(),
    QuranLibraryScreen(),
    BookmarksScreen(),
    ProfileScreen(),
  ];

  static const _items = [
    (Icons.home_rounded, 'Home'),
    (Icons.menu_book_rounded, 'Quran'),
    (Icons.bookmark_rounded, 'Bookmarks'),
    (Icons.settings_rounded, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<NavigationCubit, int>(
      builder: (context, currentIndex) {
        final isDark = Theme.of(context).brightness == Brightness.dark;
        return Scaffold(
          body: IndexedStack(index: currentIndex, children: _pages),
          bottomNavigationBar: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              BlocBuilder<AudioPlayerBloc, AudioPlayerState>(
                builder: (context, audio) {
                  if (audio.currentSurah == null) {
                    return const SizedBox.shrink();
                  }
                  return QuranMiniPlayer(
                    title: audio.currentSurah!.nameEnglish,
                    subtitle: audio.selectedReciter?.name ?? 'Mishary Alafasy',
                    isPlaying: audio.isPlaying,
                    progress: audio.progress,
                    onPlayPause: () => context.read<AudioPlayerBloc>().add(
                      const TogglePlayPauseEvent(),
                    ),
                    onPrevious: () => context.read<AudioPlayerBloc>().add(
                      const PreviousAyatEvent(),
                    ),
                    onNext: () => context.read<AudioPlayerBloc>().add(
                      const NextAyatEvent(),
                    ),
                    onTap: () => openAudioPlayer(context),
                  );
                },
              ),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(26),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 18,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 10, 8, 6),
                    child: Row(
                      children: [
                        for (var i = 0; i < _items.length; i++)
                          Expanded(
                            child: _NavButton(
                              icon: _items[i].$1,
                              label: _items[i].$2,
                              selected: i == currentIndex,
                              isDark: isDark,
                              onTap: () =>
                                  context.read<NavigationCubit>().selectTab(i),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.icon,
    required this.label,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final active = isDark ? QuranAppColors.gold : QuranAppColors.primary;
    final color = selected ? active : QuranAppColors.muted;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 26, color: color),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: selected ? active : const Color(0xFF55615E),
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            height: 3,
            width: selected ? 52 : 0,
            decoration: BoxDecoration(
              color: active,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
        ],
      ),
    );
  }
}
