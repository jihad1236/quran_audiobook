import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/islamic_pattern_background.dart';
import '../../../core/widgets/section_header.dart';
import '../../../core/widgets/surah_tile.dart';
import '../../../data/datasources/quran_dummy_data.dart';
import '../../audio_player/bloc/audio_player_bloc.dart';
import '../../audio_player/screens/audio_player_screen.dart';
import '../../bookmarks/bloc/bookmarks_bloc.dart';
import '../../downloads/bloc/downloads_bloc.dart';
import '../../downloads/screens/downloads_screen.dart';
import '../../goals/bloc/goals_cubit.dart';
import '../../memorization/screens/memorization_screen.dart';
import '../../navigation/bloc/navigation_cubit.dart';
import '../../quran/bloc/quran_library_bloc.dart';
import '../../search/screens/search_screen.dart';
import '../../surah/screens/surah_reader_screen.dart';
import '../widgets/continue_reading_card.dart';
import '../widgets/daily_activity_card.dart';
import '../widgets/daily_ayat_card.dart';
import '../widgets/home_greeting_header.dart';
import '../widgets/quick_actions_grid.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dailyAyat = QuranDummyData.ayatsForSurah(1)[4];
    final dailySurah = QuranDummyData.surahs.first;

    return Scaffold(
      body: IslamicPatternBackground(
        opacity: 0.05,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            children: [
              HomeGreetingHeader(
                onSearchTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
                ),
                onNotificationTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        'Daily Quran reminder is active for 6:00 AM.',
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              BlocBuilder<GoalsCubit, GoalsState>(
                builder: (context, goals) {
                  return Column(
                    children: [
                      ContinueReadingCard(
                        progress: goals.readingProgress,
                        onContinue: () {
                          final surah = QuranDummyData.surahs.firstWhere(
                            (s) => s.id == goals.readingProgress.surahId,
                          );
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SurahReaderScreen(surah: surah),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                      DailyActivityCard(
                        ayatReadToday: goals.ayatReadToday,
                        listeningMinutesToday: goals.listeningMinutesToday,
                        streakDays: goals.streakDays,
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 16),
              DailyAyatCard(
                ayat: dailyAyat,
                surahName: dailySurah.nameEnglish,
                onPlay: () => context.read<AudioPlayerBloc>().add(
                  PlayAyatEvent(dailySurah, dailyAyat.ayatNumber),
                ),
                onBookmark: () {
                  context.read<BookmarksBloc>().add(
                    ToggleBookmarkAyatEvent(surah: dailySurah, ayat: dailyAyat),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Daily Ayat bookmark updated'),
                    ),
                  );
                },
              ),
              const SizedBox(height: 18),
              const SectionHeader(title: 'Quick Actions'),
              const SizedBox(height: 10),
              QuickActionsGrid(
                actions: [
                  QuickActionItem(
                    label: 'Read Quran',
                    icon: Icons.menu_book_rounded,
                    onTap: () => context.read<NavigationCubit>().selectTab(1),
                  ),
                  QuickActionItem(
                    label: 'Listen',
                    icon: Icons.headphones_rounded,
                    onTap: () => openAudioPlayer(context),
                  ),
                  QuickActionItem(
                    label: 'Bookmarks',
                    icon: Icons.bookmark_rounded,
                    onTap: () => context.read<NavigationCubit>().selectTab(2),
                  ),
                  QuickActionItem(
                    label: 'Downloads',
                    icon: Icons.download_for_offline_rounded,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const DownloadsScreen(),
                      ),
                    ),
                  ),
                  QuickActionItem(
                    label: 'Memorize',
                    icon: Icons.psychology_rounded,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const MemorizationScreen(),
                      ),
                    ),
                  ),
                  QuickActionItem(
                    label: 'Search',
                    icon: Icons.search_rounded,
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const SearchScreen(),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SectionHeader(
                title: 'Featured Surahs',
                actionLabel: 'See all 114',
                onAction: () => context.read<NavigationCubit>().selectTab(1),
              ),
              const SizedBox(height: 8),
              BlocBuilder<QuranLibraryBloc, QuranLibraryState>(
                builder: (context, quran) {
                  return Column(
                    children: quran.featuredSurahs.map((surah) {
                      return SurahTile(
                        number: surah.id,
                        arabicName: surah.nameArabic,
                        englishName: surah.nameEnglish,
                        banglaName: surah.nameBangla,
                        revelationType: surah.revelationLabel,
                        ayatCount: surah.totalAyat,
                        isFavorite: quran.favoriteSurahIds.contains(surah.id),
                        isDownloaded: context
                            .watch<DownloadsBloc>()
                            .state
                            .downloadedSurahIds
                            .contains(surah.id),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => SurahReaderScreen(surah: surah),
                          ),
                        ),
                        onPlay: () {
                          context.read<AudioPlayerBloc>().add(
                            PlaySurahEvent(surah),
                          );
                          openAudioPlayer(context);
                        },
                        onFavorite: () => context.read<QuranLibraryBloc>().add(
                          ToggleFavoriteSurahEvent(surah.id),
                        ),
                      );
                    }).toList(),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
