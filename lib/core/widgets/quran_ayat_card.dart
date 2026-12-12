import 'package:flutter/material.dart';

import '../theme/quran_theme.dart';

class QuranAyatCard extends StatelessWidget {
  const QuranAyatCard({
    super.key,
    required this.ayatNumber,
    required this.arabic,
    required this.translation,
    this.banglaTranslation,
    this.transliteration,
    this.isPlaying = false,
    this.isBookmarked = false,
    this.arabicFontSize = 28,
    this.translationFontSize = 15,
    this.arabicFontFamily = 'Amiri Quran',
    this.showTranslation = true,
    this.showBangla = false,
    this.cardSpacing = 12,
    this.onPlay,
    this.onBookmark,
    this.onMore,
  });

  final int ayatNumber;
  final String arabic;
  final String translation;
  final String? banglaTranslation;
  final String? transliteration;
  final bool isPlaying;
  final bool isBookmarked;
  final double arabicFontSize;
  final double translationFontSize;
  final String arabicFontFamily;
  final bool showTranslation;
  final bool showBangla;
  final double cardSpacing;
  final VoidCallback? onPlay;
  final VoidCallback? onBookmark;
  final VoidCallback? onMore;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBorder = isDark
        ? QuranAppColors.darkBorder
        : QuranAppColors.lightBorder;
    final borderColor = isPlaying ? QuranAppColors.gold : defaultBorder;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      margin: EdgeInsets.only(bottom: cardSpacing),
      decoration: BoxDecoration(
        color: isPlaying
            ? (isDark
                  ? QuranAppColors.darkSurfaceElevated.withValues(alpha: 0.72)
                  : QuranAppColors.gold.withValues(alpha: 0.08))
            : Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: isPlaying ? 1.6 : 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: isPlaying
                      ? QuranAppColors.gold
                      : QuranAppColors.emerald,
                  child: Text(
                    '$ayatNumber',
                    style: TextStyle(
                      color: isPlaying
                          ? QuranAppColors.deepGreen
                          : Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
                if (isPlaying) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: QuranAppColors.gold.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Now Playing',
                      style: TextStyle(
                        color: QuranAppColors.gold,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                IconButton(
                  onPressed: onPlay,
                  tooltip: isPlaying ? 'Pause Ayat' : 'Play Ayat',
                  icon: Icon(
                    isPlaying
                        ? Icons.pause_circle_filled
                        : Icons.play_circle_fill,
                    color: QuranAppColors.gold,
                    size: 30,
                  ),
                ),
                IconButton(
                  onPressed: onBookmark,
                  tooltip: 'Bookmark Ayat',
                  icon: Icon(
                    isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                    color: isBookmarked
                        ? QuranAppColors.gold
                        : QuranAppColors.softGold,
                  ),
                ),
                if (onMore != null)
                  IconButton(
                    onPressed: onMore,
                    tooltip: 'More actions',
                    icon: const Icon(
                      Icons.more_horiz_rounded,
                      color: QuranAppColors.muted,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              arabic,
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: QuranAppTextStyles.arabicQuran(
                fontSize: arabicFontSize,
                fontFamily: arabicFontFamily,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            if (transliteration != null && transliteration!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                transliteration!,
                style: TextStyle(
                  color: isDark
                      ? QuranAppColors.softGold
                      : QuranAppColors.emerald,
                  fontStyle: FontStyle.italic,
                  fontSize: translationFontSize - 1,
                  height: 1.5,
                ),
              ),
            ],
            if (showTranslation && translation.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                translation,
                style: QuranAppTextStyles.body(context)
                    .copyWith(fontSize: translationFontSize, height: 1.6),
              ),
            ],
            if (showBangla &&
                banglaTranslation != null &&
                banglaTranslation!.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                banglaTranslation!,
                style: QuranAppTextStyles.bangla(
                  context,
                  fontSize: translationFontSize,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
