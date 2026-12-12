import 'package:flutter/material.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../data/models/ayat_model.dart';

class DailyAyatCard extends StatelessWidget {
  const DailyAyatCard({
    super.key,
    required this.ayat,
    required this.surahName,
    required this.onPlay,
    required this.onBookmark,
  });

  final AyatModel ayat;
  final String surahName;
  final VoidCallback onPlay;
  final VoidCallback onBookmark;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: QuranAppColors.gold.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Daily Ayat',
                    style: TextStyle(
                      color: QuranAppColors.gold,
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$surahName • ${ayat.surahId}:${ayat.ayatNumber}',
                    overflow: TextOverflow.ellipsis,
                    style: QuranAppTextStyles.caption(context),
                  ),
                ),
                IconButton(
                  onPressed: onPlay,
                  icon: const Icon(
                    Icons.play_circle_fill,
                    color: QuranAppColors.gold,
                  ),
                ),
                IconButton(
                  onPressed: onBookmark,
                  icon: const Icon(
                    Icons.bookmark_border,
                    color: QuranAppColors.softGold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              ayat.arabicText,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: QuranAppTextStyles.arabicQuran(
                fontSize: 24,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              ayat.englishTranslation,
              style: QuranAppTextStyles.body(context),
            ),
          ],
        ),
      ),
    );
  }
}
