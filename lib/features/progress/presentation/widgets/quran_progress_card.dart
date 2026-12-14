import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../goals/presentation/bloc/goals_cubit.dart';
import '../../../quran/domain/entities/surah_entity.dart';
import '../../../quran/presentation/bloc/quran_library/quran_library_bloc.dart';

/// Whole-Quran progress derived from the saved reading position.
class QuranProgressCard extends StatelessWidget {
  const QuranProgressCard({super.key});

  static const _totalAyat = 6236;
  static const _marks = ['Juz 1', 'Juz 10', 'Juz 20', 'Juz 30'];

  @override
  Widget build(BuildContext context) {
    final p = context.select<GoalsCubit, ({int surah, int ayat})>(
      (g) => (
        surah: g.state.readingProgress.surahId,
        ayat: g.state.readingProgress.ayatNumber,
      ),
    );
    final surahs = context.select<QuranLibraryBloc, List<SurahEntity>>(
      (b) => b.state.allSurahs,
    );
    var before = 0;
    for (final s in surahs) {
      if (s.id < p.surah) before += s.totalAyat;
    }
    // Position 1:1 is the untouched starting point, not progress.
    final read = (before + p.ayat - 1).clamp(0, _totalAyat);
    final percent = read / _totalAyat;
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'QURAN PROGRESS',
            style: AppTextStyles.caption(context).copyWith(letterSpacing: 1.6),
          ),
          const SizedBox(height: 6),
          Text(
            '${(percent * 100).floor()}%',
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 10,
              color: AppColors.primary,
              backgroundColor: AppColors.mint,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final l in _marks)
                Text(l, style: AppTextStyles.caption(context)),
            ],
          ),
        ],
      ),
    );
  }
}
