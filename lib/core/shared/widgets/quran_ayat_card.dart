import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../constants/app_icons.dart';
import 'app_icon.dart';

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

  static final _shadow = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.06),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];
  static final _radius = BorderRadius.circular(20);
  static final _playingDark = AppColors.darkSurfaceElevated.withValues(
    alpha: 0.72,
  );
  static final _badgeFill = AppColors.primary.withValues(alpha: 0.12);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBorder = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final borderColor = isPlaying ? AppColors.primary : defaultBorder;

    return RepaintBoundary(
      child: Container(
        margin: EdgeInsets.only(bottom: cardSpacing),
        decoration: BoxDecoration(
          color: isPlaying
              ? (isDark ? _playingDark : AppColors.mintSoft)
              : Theme.of(context).colorScheme.surface,

          borderRadius: _radius,
          border: Border.all(color: borderColor, width: isPlaying ? 1.6 : 1),
          boxShadow: isDark ? null : _shadow,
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
                        ? AppColors.primary
                        : (isDark
                              ? AppColors.darkSurfaceElevated
                              : AppColors.mint),
                    child: Text(
                      '$ayatNumber',
                      style: TextStyle(
                        color: isPlaying || isDark
                            ? Colors.white
                            : AppColors.primaryDark,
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
                        color: _badgeFill,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'Now Playing',
                        style: TextStyle(
                          color: AppColors.primary,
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
                      color: AppColors.primary,
                      size: 30,
                    ),
                  ),
                  IconButton(
                    onPressed: onBookmark,
                    tooltip: 'Bookmark Ayat',
                    icon: AppIcon(
                      AppIcons.bookmark,
                      color: isBookmarked ? AppColors.gold : AppColors.muted,
                    ),
                  ),
                  if (onMore != null)
                    IconButton(
                      onPressed: onMore,
                      tooltip: 'More actions',
                      icon: const Icon(
                        Icons.more_horiz_rounded,
                        color: AppColors.muted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                arabic,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: AppTextStyles.arabicQuran(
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
                    color: isDark ? AppColors.softGold : AppColors.primary,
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
                  style: AppTextStyles.body(context)
                      .copyWith(fontSize: translationFontSize, height: 1.6),
                ),
              ],
              if (showBangla &&
                  banglaTranslation != null &&
                  banglaTranslation!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(
                  banglaTranslation!,
                  style: AppTextStyles.bangla(
                    context,
                    fontSize: translationFontSize,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
