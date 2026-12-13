import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_backgrounds.dart';
import '../../../goals/presentation/bloc/goals_cubit.dart';
import '../../../quran/presentation/bloc/quran_library/quran_library_bloc.dart';
import '../../../quran/presentation/bloc/surah_lookup.dart';

typedef _ReadingData = ({
  int surahId,
  String surahName,
  int ayatNumber,
  int totalAyat,
  double progress,
});

/// "Continue reading" hero. Rebuilds only when the reading position changes.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<GoalsCubit, GoalsState, _ReadingData>(
      selector: (s) => (
        surahId: s.readingProgress.surahId,
        surahName: s.readingProgress.surahName,
        ayatNumber: s.readingProgress.ayatNumber,
        totalAyat: s.readingProgress.totalAyatInSurah,
        progress: s.readingProgress.progress,
      ),
      builder: (context, data) => RepaintBoundary(
        child: _ContinueReadingView(
          data: data,
          onContinue: () {
            final surah = context.surahById(data.surahId);
            if (surah == null) return;
            context.push(RouteNames.surah(surah.id), extra: surah);
          },
        ),
      ),
    );
  }
}

class _ContinueReadingView extends StatelessWidget {
  const _ContinueReadingView({required this.data, required this.onContinue});

  final _ReadingData data;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final percent = (data.progress * 100).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppGradients.hero,
          image: DecorationImage(
            image: AppBackgrounds.playerMandala,
            fit: BoxFit.cover,
            alignment: Alignment.centerRight,
            colorFilter: ColorFilter.mode(
              Colors.black.withValues(alpha: 0.28),
              BlendMode.darken,
            ),
          ),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.25),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -50,
              right: -50,
              child: Container(
                width: 190,
                height: 190,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.08),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: Text(
                          'CONTINUE READING',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      BlocSelector<
                        QuranLibraryBloc,
                        QuranLibraryState,
                        String?
                      >(
                        selector: (s) => s.surahById(data.surahId)?.nameArabic,
                        builder: (context, arabic) => arabic == null
                            ? const SizedBox.shrink()
                            : Text(
                                arabic,
                                textDirection: TextDirection.rtl,
                                style: AppTextStyles.arabicQuran(
                                  fontSize: 24,
                                  color: AppColors.softGold,
                                ),
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${data.surahName} · ${data.surahId}:${data.ayatNumber}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Ayat ${data.ayatNumber} of ${data.totalAyat} · $percent% complete',
                    style: const TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  const SizedBox(height: 18),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: data.progress.clamp(0.0, 1.0),
                      minHeight: 6,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Pick up where you left off',
                          style: TextStyle(color: Colors.white70, fontSize: 13),
                        ),
                      ),
                      Material(
                        color: Colors.white,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: onContinue,
                          child: const SizedBox(
                            width: 48,
                            height: 48,
                            child: Icon(
                              Icons.play_arrow_rounded,
                              color: AppColors.primaryDark,
                              size: 28,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
