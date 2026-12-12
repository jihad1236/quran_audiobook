import 'package:flutter/material.dart';

import '../theme/quran_theme.dart';

/// Surah row: number bubble, Arabic + English names, play button, menu.
class SurahTile extends StatelessWidget {
  const SurahTile({
    super.key,
    required this.number,
    required this.arabicName,
    required this.englishName,
    required this.ayatCount,
    this.banglaName,
    this.revelationType,
    this.isFavorite = false,
    this.isDownloaded = false,
    this.onTap,
    this.onPlay,
    this.onFavorite,
    this.onDownload,
  });

  final int number;
  final String arabicName;
  final String englishName;
  final int ayatCount;
  final String? banglaName;
  final String? revelationType;
  final bool isFavorite;
  final bool isDownloaded;
  final VoidCallback? onTap;
  final VoidCallback? onPlay;
  final VoidCallback? onFavorite;
  final VoidCallback? onDownload;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? QuranAppColors.gold : QuranAppColors.primary;
    final bubble = isDark
        ? QuranAppColors.gold.withValues(alpha: 0.16)
        : QuranAppColors.mint;
    final ink = Theme.of(context).colorScheme.onSurface;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? QuranAppColors.darkBorder
              : QuranAppColors.lightBorder,
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: QuranAppColors.primary.withValues(alpha: 0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: bubble,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$number',
                  style: TextStyle(
                    color: accent,
                    fontWeight: FontWeight.w700,
                    fontSize: 17,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      arabicName,
                      textDirection: TextDirection.rtl,
                      style: QuranAppTextStyles.arabicQuran(
                        fontSize: 22,
                        color: ink,
                      ).copyWith(height: 1.4),
                    ),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            englishName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: QuranAppTextStyles.body(context)
                                .copyWith(color: const Color(0xFF55615E)),
                          ),
                        ),
                        if (isDownloaded) ...[
                          const SizedBox(width: 6),
                          Icon(
                            Icons.offline_pin_rounded,
                            size: 15,
                            color: accent,
                          ),
                        ],
                      ],
                    ),
                    Text(
                      '$ayatCount Ayat${revelationType != null ? ' • $revelationType' : ''}',
                      style: QuranAppTextStyles.caption(context)
                          .copyWith(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              Material(
                color: bubble,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onPlay,
                  child: SizedBox(
                    width: 42,
                    height: 42,
                    child: Icon(
                      Icons.play_arrow_rounded,
                      color: accent,
                      size: 28,
                    ),
                  ),
                ),
              ),
              if (onFavorite != null || onDownload != null)
                PopupMenuButton<int>(
                  icon: Icon(
                    Icons.more_vert_rounded,
                    color: ink.withValues(alpha: 0.8),
                  ),
                  onSelected: (v) =>
                      v == 0 ? onFavorite?.call() : onDownload?.call(),
                  itemBuilder: (_) => [
                    if (onFavorite != null)
                      PopupMenuItem(
                        value: 0,
                        child: Text(
                          isFavorite
                              ? 'Remove from favorites'
                              : 'Add to favorites',
                        ),
                      ),
                    if (onDownload != null)
                      PopupMenuItem(
                        value: 1,
                        child: Text(
                          isDownloaded ? 'Downloaded ✓' : 'Download audio',
                        ),
                      ),
                  ],
                )
              else
                const SizedBox(width: 8),
            ],
          ),
        ),
      ),
    );
  }
}
