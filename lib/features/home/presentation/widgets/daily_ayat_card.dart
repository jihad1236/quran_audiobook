import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../../../bookmarks/presentation/bloc/bookmarks/bookmarks_bloc.dart';
import '../../../quran/domain/entities/ayat_entity.dart';
import '../../../quran/presentation/bloc/quran_library/quran_library_bloc.dart';
import '../../../quran/presentation/bloc/surah_lookup.dart';
import '../bloc/home_cubit.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';

/// Daily ayah card; rebuilds only when the loaded ayah changes.
class DailyAyatCard extends StatelessWidget {
  const DailyAyatCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final ayat = state.dailyAyat;
        if (ayat == null) {
          return _DailyAyatPlaceholder(
            failed: state.status == HomeStatus.failure,
            onRetry: () => context.read<HomeCubit>().load(),
          );
        }
        return _DailyAyatView(ayat: ayat);
      },
    );
  }
}

class _DailyAyatPlaceholder extends StatelessWidget {
  const _DailyAyatPlaceholder({required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: SizedBox(
        height: 160,
        child: Center(
          child: failed
              ? TextButton(
                  onPressed: onRetry,
                  child: const Text('Could not load daily ayah. Retry'),
                )
              : const SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
        ),
      ),
    );
  }
}

class _DailyAyatView extends StatelessWidget {
  const _DailyAyatView({required this.ayat});

  final AyatEntity ayat;

  void _play(BuildContext context) {
    final surah = context.surahById(ayat.surahId);
    if (surah == null) return;
    context.read<AudioPlayerBloc>().add(PlayAyatEvent(surah, ayat.ayatNumber));
  }

  void _bookmark(BuildContext context) {
    final surah = context.surahById(ayat.surahId);
    if (surah != null) {
      context.read<BookmarksBloc>().add(
        ToggleBookmarkAyatEvent(surah: surah, ayat: ayat),
      );
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Daily Ayat bookmark updated')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'DAILY AYAH',
                  style: TextStyle(
                    color: AppColors.gold,
                    fontSize: 12,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => _play(context),
                tooltip: 'Play',
                icon: const Icon(
                  Icons.play_circle_outline_rounded,
                  color: AppColors.primary,
                ),
              ),
              IconButton(
                onPressed: () => _bookmark(context),
                tooltip: 'Bookmark',
                icon: const AppIcon(
                  AppIcons.bookmark,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8, top: 4),
            child: Text(
              ayat.arabicText,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: AppTextStyles.arabicQuran(
                fontSize: 28,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text(
              ayat.englishTranslation,
              style: AppTextStyles.body(context).copyWith(height: 1.6),
            ),
          ),
          const SizedBox(height: 10),
          BlocSelector<QuranLibraryBloc, QuranLibraryState, String?>(
            selector: (s) => s.surahById(ayat.surahId)?.nameEnglish,
            builder: (context, name) => Text(
              '${name ?? ''} ${ayat.surahId}:${ayat.ayatNumber}',
              style: TextStyle(
                color: isDark ? AppColors.softGold : AppColors.primary,
                fontWeight: FontWeight.w600,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
