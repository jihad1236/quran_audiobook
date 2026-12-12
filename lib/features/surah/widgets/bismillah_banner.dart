import 'package:flutter/material.dart';

import '../../../core/theme/quran_theme.dart';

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
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Text(
        'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
        textAlign: TextAlign.center,
        textDirection: TextDirection.rtl,
        style: QuranAppTextStyles.arabicQuran(
          fontSize: fontSize,
          fontFamily: fontFamily,
          color: QuranAppColors.gold,
        ),
      ),
    );
  }
}
