import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';

/// Shown above verse 1; not counted as a numbered Ayat.
class BismillahBanner extends StatelessWidget {
  const BismillahBanner({
    super.key,
    this.fontSize = 30,
    this.fontFamily = 'Amiri Quran',
  });
  final double fontSize;
  final String fontFamily;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final line = Expanded(
      child: Container(
        height: 1,
        color: AppColors.gold.withValues(alpha: 0.35),
      ),
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Row(
        children: [
          line,
          const SizedBox(width: 12),
          Flexible(
            flex: 4,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.arabicQuran(
                  fontSize: fontSize,
                  fontFamily: fontFamily,
                  color: isDark ? AppColors.softGold : AppColors.primaryDark,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          line,
        ],
      ),
    );
  }
}
