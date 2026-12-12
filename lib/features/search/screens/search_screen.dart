import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_search_field.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../data/datasources/quran_dummy_data.dart';
import '../../audio_player/bloc/audio_player_bloc.dart';
import '../../surah/screens/surah_reader_screen.dart';
import '../bloc/search_bloc.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Search')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            child: AppSearchField(
              autofocus: true,
              hint: 'Arabic, English, Bangla, keyword or 2:255',
              onChanged: (q) =>
                  context.read<SearchBloc>().add(ExecuteSearchEvent(q)),
            ),
          ),
          Expanded(
            child: BlocBuilder<SearchBloc, SearchState>(
              builder: (context, state) {
                if (state.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (state.query.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.search_rounded,
                    title: 'Search the Quran',
                    subtitle: 'Find Ayat by text, translation or reference.',
                  );
                }
                if (state.results.isEmpty) {
                  return const EmptyStateWidget(
                    icon: Icons.search_off_rounded,
                    title: 'No results',
                    subtitle: 'Try another keyword.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  itemCount: state.results.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, i) {
                    final a = state.results[i];
                    final surah = QuranDummyData.surahs.firstWhere(
                      (s) => s.id == a.surahId,
                    );
                    return AppCard(
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => SurahReaderScreen(surah: surah),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${surah.nameEnglish} ${surah.id}:${a.ayatNumber}',
                                  style: QuranAppTextStyles.headingSmall(
                                    context,
                                  ),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.play_circle_fill_rounded,
                                  color: QuranAppColors.gold,
                                ),
                                onPressed: () => context
                                    .read<AudioPlayerBloc>()
                                    .add(PlayAyatEvent(surah, a.ayatNumber)),
                              ),
                            ],
                          ),
                          Text(
                            a.arabicText,
                            textDirection: TextDirection.rtl,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: QuranAppTextStyles.arabicQuran(
                              fontSize: 22,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          Text(
                            a.englishTranslation,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: QuranAppTextStyles.body(context),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
