import 'package:flutter/material.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../data/models/goal_model.dart';

class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({
    super.key,
    required this.progress,
    required this.onContinue,
  });

  final ReadingProgressModel progress;
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [QuranAppColors.emerald, QuranAppColors.darkSurfaceElevated],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: QuranAppColors.gold.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.menu_book_rounded,
                color: QuranAppColors.gold,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Continue Reading',
                style: TextStyle(
                  color: QuranAppColors.softGold,
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              const Spacer(),
              Text(
                '${(progress.progress * 100).round()}%',
                style: const TextStyle(
                  color: QuranAppColors.gold,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Surah ${progress.surahName}',
            style: QuranAppTextStyles.headingLarge(context)
                .copyWith(color: Colors.white, fontSize: 22),
          ),
          const SizedBox(height: 4),
          Text(
            'Ayat ${progress.ayatNumber} of ${progress.totalAyatInSurah}',
            style: const TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress.progress,
              minHeight: 6,
              backgroundColor: Colors.white12,
              valueColor: const AlwaysStoppedAnimation<Color>(
                QuranAppColors.gold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onContinue,
              style: FilledButton.styleFrom(
                backgroundColor: QuranAppColors.gold,
                foregroundColor: QuranAppColors.deepGreen,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: const Icon(Icons.arrow_forward_rounded, size: 18),
              label: const Text(
                'Continue Reading',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
