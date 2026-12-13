import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../../../quran/presentation/bloc/surah_lookup.dart';
import 'play_pill.dart';

/// White card with a mint number bubble for a favourite surah.
class SavedSurahCard extends StatelessWidget {
  const SavedSurahCard({super.key, required this.surahId});

  final int surahId;

  @override
  Widget build(BuildContext context) {
    final s = context.surahById(surahId);
    if (s == null) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      onTap: () => context.push(RouteNames.surah(s.id), extra: s),
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark ? AppColors.glass : AppColors.mint,
              shape: BoxShape.circle,
            ),
            child: Text(
              '${s.id}',
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 17,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.nameArabic,
                  textDirection: TextDirection.rtl,
                  style: AppTextStyles.arabicQuran(
                    fontSize: 24,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),
                Text(
                  '${s.nameEnglish} • ${s.totalAyat} Ayat',
                  style: AppTextStyles.body(context),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PlayPill(
            onTap: () {
              context.read<AudioPlayerBloc>().add(PlaySurahEvent(s));
              context.push(RouteNames.player);
            },
          ),
        ],
      ),
    );
  }
}
