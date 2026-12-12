import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_vectors.dart';
import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/app_svg_icon.dart';
import '../../search/screens/search_screen.dart';
import '../../../core/widgets/choice_chip_row.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../core/widgets/surah_tile.dart';
import '../../audio_player/bloc/audio_player_bloc.dart';
import '../../downloads/bloc/downloads_bloc.dart';
import '../../audio_player/screens/audio_player_screen.dart';
import '../../surah/screens/surah_reader_screen.dart';
import '../bloc/quran_library_bloc.dart';

class QuranLibraryScreen extends StatelessWidget {
  const QuranLibraryScreen({super.key});

  static String _label(SurahFilter f) => switch (f) {
    SurahFilter.all => 'All',
    SurahFilter.makki => 'Makki',
    SurahFilter.madani => 'Madani',
    SurahFilter.recent => 'Recent',
    SurahFilter.favorites => 'Favorites',
    SurahFilter.downloaded => 'Downloaded',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Quran',
                          style: QuranAppTextStyles.headingLarge(context)
                              .copyWith(fontSize: 28),
                        ),
                        Text(
                          'Read • Listen • Understand',
                          style: QuranAppTextStyles.caption(context)
                              .copyWith(fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                  Material(
                    color: Theme.of(context).colorScheme.surface,
                    shape: const CircleBorder(),
                    elevation: 1,
                    child: IconButton(
                      icon: const Icon(Icons.search_rounded, size: 26),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const SearchScreen(),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: BlocBuilder<QuranLibraryBloc, QuranLibraryState>(
                builder: (context, state) {
                  final downloaded = context
                      .watch<DownloadsBloc>()
                      .state
                      .downloadedSurahIds;
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      const _HeroBanner(),
                      const SizedBox(height: 16),
                      ChoiceChipRow<SurahFilter>(
                        values: SurahFilter.values,
                        selected: state.activeFilter,
                        labelOf: (f) => f == SurahFilter.all
                            ? 'All Surahs (${state.allSurahs.length})'
                            : _label(f),
                        onSelected: (f) => context.read<QuranLibraryBloc>().add(
                          FilterSurahsEvent(f),
                        ),
                      ),
                      const SizedBox(height: 14),
                      AppSearchField(
                        hint: 'Search Surah...',
                        onChanged: (q) => context.read<QuranLibraryBloc>().add(
                          SearchSurahsEvent(q),
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (state.isLoading)
                        const Padding(
                          padding: EdgeInsets.all(40),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else if (state.filteredSurahs.isEmpty)
                        const EmptyStateWidget(
                          icon: Icons.menu_book_rounded,
                          title: 'No Surahs found',
                          subtitle: 'Try a different search or filter.',
                        )
                      else
                        for (final s in state.filteredSurahs)
                          SurahTile(
                            number: s.id,
                            arabicName: s.nameArabic,
                            englishName: s.nameEnglish,
                            banglaName: s.nameBangla,
                            revelationType: s.revelationLabel,
                            ayatCount: s.totalAyat,
                            isFavorite: state.favoriteSurahIds.contains(s.id),
                            isDownloaded: downloaded.contains(s.id),
                            onDownload: () {
                              final r = context
                                  .read<AudioPlayerBloc>()
                                  .state
                                  .selectedReciter;
                              if (r == null || downloaded.contains(s.id))
                                return;
                              context.read<DownloadsBloc>().add(
                                StartDownloadEvent(s, r),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Downloading ${s.nameEnglish}…',
                                  ),
                                ),
                              );
                            },

                            onTap: () {
                              context.read<QuranLibraryBloc>().add(
                                MarkSurahRecentEvent(s.id),
                              );
                              Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => SurahReaderScreen(surah: s),
                                ),
                              );
                            },
                            onPlay: () {
                              context.read<AudioPlayerBloc>().add(
                                PlaySurahEvent(s),
                              );
                              openAudioPlayer(context);
                            },
                            onFavorite: () => context
                                .read<QuranLibraryBloc>()
                                .add(ToggleFavoriteSurahEvent(s.id)),
                          ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 184,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          colors: [Color(0xFF0D6B45), Color(0xFF053B27)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: QuranAppColors.primary.withValues(alpha: 0.25),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            left: 8,
            bottom: 0,
            child: Opacity(
              opacity: 0.9,
              child: AppSvgIcon(
                AppVectors.mosqueSilhouette,
                size: 190,
                color: const Color(0xFF9A8F55),
              ),
            ),
          ),
          const Positioned(
            left: 36,
            top: 22,
            child: Icon(
              Icons.nightlight_round,
              size: 36,
              color: QuranAppColors.softGold,
            ),
          ),
          Positioned(
            right: 22,
            top: 34,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'The Holy',
                  style: GoogleFonts.playfairDisplay(
                    color: Colors.white,
                    fontSize: 22,
                  ),
                ),
                Text(
                  'Quran',
                  style: GoogleFonts.playfairDisplay(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w700,
                    height: 1.05,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'A light for all humanity',
                  style: TextStyle(color: Color(0xFFE4F2EA), fontSize: 12),
                ),
              ],
            ),
          ),
          Positioned(
            right: 14,
            bottom: 14,
            child: Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: QuranAppColors.softGold,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_forward_rounded,
                size: 20,
                color: QuranAppColors.primaryDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
