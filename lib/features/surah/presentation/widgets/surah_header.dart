import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/constants/app_backgrounds.dart';
import '../../../quran/domain/entities/surah_entity.dart';

class SurahHeader extends StatelessWidget {
  const SurahHeader({super.key, required this.surah});
  final SurahEntity surah;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        gradient: AppGradients.hero,
        image: DecorationImage(
          image: AppBackgrounds.playerMandala,
          fit: BoxFit.cover,
          alignment: Alignment.centerRight,
          opacity: 0.85,
        ),

        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppColors.softGold.withValues(alpha: 0.35),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            'SURAH ${surah.id}',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              color: AppColors.softGold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            surah.nameArabic,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.arabicQuran(fontSize: 44, color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            '${surah.revelationLabel} · ${surah.totalAyat} ayahs',
            style: AppTextStyles.caption(context)
                .copyWith(color: Colors.white.withValues(alpha: 0.85)),
          ),
          if (surah.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              surah.description,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(context).copyWith(
                height: 1.5,
                color: Colors.white.withValues(alpha: 0.78),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
