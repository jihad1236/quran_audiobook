import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../quran/domain/entities/surah_entity.dart';

class SurahHeader extends StatelessWidget {
  const SurahHeader({super.key, required this.surah});
  final SurahEntity surah;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      decoration: BoxDecoration(
        gradient: isDark
            ? null
            : const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [AppColors.mint, AppColors.mintSoft],
              ),
        color: isDark ? AppColors.glass : null,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: isDark
              ? AppColors.darkBorder
              : AppColors.greenBright.withValues(alpha: 0.45),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Text(
            'SURAH ${surah.id}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 2,
              color: isDark ? AppColors.softGold : AppColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            surah.nameArabic,
            textDirection: TextDirection.rtl,
            style: AppTextStyles.arabicQuran(
              fontSize: 44,
              color: isDark ? AppColors.softGold : AppColors.gold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${surah.revelationLabel} · ${surah.totalAyat} ayahs',
            style: AppTextStyles.caption(context),
          ),
          if (surah.description.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              surah.description,
              textAlign: TextAlign.center,
              style: AppTextStyles.caption(context).copyWith(height: 1.5),
            ),
          ],
        ],
      ),
    );
  }
}
