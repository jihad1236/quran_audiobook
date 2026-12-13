import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../core/shared/widgets/surah_tile.dart';
import '../../../audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../../../downloads/presentation/bloc/downloads/downloads_bloc.dart';
import '../../../quran/domain/entities/surah_entity.dart';
import '../../../quran/presentation/bloc/quran_library/quran_library_bloc.dart';

/// Featured surahs: lazy single-column list on phones, 2-column grid when wide.
class FeaturedSurahsSliver extends StatelessWidget {
  const FeaturedSurahsSliver({super.key, this.wide = false});

  /// Two-column grid (only when the page is wide enough for two tiles).
  final bool wide;

  @override
  Widget build(BuildContext context) {
    // `allSurahs` keeps its identity until the library really changes.
    return BlocSelector<QuranLibraryBloc, QuranLibraryState, List<SurahEntity>>(
      selector: (s) => s.allSurahs,
      builder: (context, all) {
        final featured = [
          for (final s in all)
            if (s.isFeatured) s,
        ];
        if (wide) {
          return SliverGrid.builder(
            itemCount: featured.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisExtent: 104,
            ),
            itemBuilder: (_, i) => _FeaturedSurahTile(
              key: ValueKey(featured[i].id),
              surah: featured[i],
            ),
          );
        }
        return SliverList.builder(
          itemCount: featured.length,
          itemBuilder: (_, i) => _FeaturedSurahTile(
            key: ValueKey(featured[i].id),
            surah: featured[i],
          ),
        );
      },
    );
  }
}

class _FeaturedSurahTile extends StatelessWidget {
  const _FeaturedSurahTile({super.key, required this.surah});

  final SurahEntity surah;

  @override
  Widget build(BuildContext context) {
    final isFavorite = context.select<QuranLibraryBloc, bool>(
      (b) => b.state.favoriteSurahIds.contains(surah.id),
    );
    final isDownloaded = context.select<DownloadsBloc, bool>(
      (b) => b.state.downloadedSurahIds.contains(surah.id),
    );
    return SurahTile(
      number: surah.id,
      arabicName: surah.nameArabic,
      englishName: surah.nameEnglish,
      banglaName: surah.nameBangla,
      revelationType: surah.revelationLabel,
      ayatCount: surah.totalAyat,
      isFavorite: isFavorite,
      isDownloaded: isDownloaded,
      onTap: () => context.push(RouteNames.surah(surah.id), extra: surah),
      onPlay: () {
        context.read<AudioPlayerBloc>().add(PlaySurahEvent(surah));
        context.push(RouteNames.player);
      },
      onFavorite: () => context.read<QuranLibraryBloc>().add(
        ToggleFavoriteSurahEvent(surah.id),
      ),
    );
  }
}
