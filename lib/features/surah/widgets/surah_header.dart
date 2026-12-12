import 'package:flutter/material.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/models/surah_model.dart';

class SurahHeader extends StatelessWidget {
  const SurahHeader({super.key, required this.surah});
  final SurahModel surah;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [QuranAppColors.emerald, QuranAppColors.green],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: QuranAppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          Text(
            surah.nameArabic,
            style: QuranAppTextStyles.arabicQuran(
              fontSize: 36,
              color: QuranAppColors.softGold,
            ),
          ),
          Text(
            '${surah.nameEnglish} • ${surah.nameBangla}',
            style: QuranAppTextStyles.headingMedium(context)
                .copyWith(color: Colors.white),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            children: [
              StatusChip(
                label: 'Surah ${surah.id}',
                color: QuranAppColors.softGold,
              ),
              StatusChip(
                label: '${surah.totalAyat} Ayat',
                color: QuranAppColors.softGold,
              ),
              StatusChip(
                label: surah.revelationLabel,
                color: QuranAppColors.softGold,
              ),
            ],
          ),
          if (surah.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              surah.description,
              textAlign: TextAlign.center,
              style: QuranAppTextStyles.caption(context)
                  .copyWith(color: Colors.white70, height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}
