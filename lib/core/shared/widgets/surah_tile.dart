import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';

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

  static final _shadow = [
    BoxShadow(
      color: AppColors.primary.withValues(alpha: 0.06),
      blurRadius: 14,
      offset: const Offset(0, 4),
    ),
  ];
  static final _radius = BorderRadius.circular(22);
  static const _banglaStyle = TextStyle(
    color: AppColors.muted,
    fontWeight: FontWeight.w500,
    fontSize: 14,
  );

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final accent = isDark ? AppColors.softGold : AppColors.primary;
    final ink = Theme.of(context).colorScheme.onSurface;

    return RepaintBoundary(
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,

          borderRadius: _radius,
          border: Border.all(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
          boxShadow: isDark ? null : _shadow,
        ),
        child: InkWell(
          borderRadius: _radius,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 6, 14),
            child: Row(
              children: [
                _DiamondBadge(number: number, isDark: isDark),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text.rich(
                        TextSpan(
                          text: englishName,
                          style: TextStyle(
                            color: ink,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                          children: [
                            if (banglaName != null && banglaName!.isNotEmpty)
                              TextSpan(
                                text: '  ·  $banglaName',
                                style: _banglaStyle,
                              ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${revelationType != null ? '$revelationType · ' : ''}$ayatCount ayahs',
                        style: AppTextStyles.caption(context)
                            .copyWith(fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                if (isDownloaded)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: accent,
                    ),
                  ),
                // Long names shrink rather than push the buttons off the row.
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 96),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      arabicName,
                      textDirection: TextDirection.rtl,
                      style: AppTextStyles.arabicQuran(
                        fontSize: 22,
                        color: accent,
                      ).copyWith(height: 1.4),
                    ),
                  ),
                ),
                if (onPlay != null)
                  IconButton(
                    onPressed: onPlay,
                    icon: Icon(Icons.play_circle_rounded, color: accent),
                    iconSize: 30,
                  ),
                if (onFavorite != null || onDownload != null)
                  PopupMenuButton<int>(
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      color: AppColors.muted,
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
      ),
    );
  }
}

/// Rotated rounded square holding the surah number (design's number badge).
class _DiamondBadge extends StatelessWidget {
  const _DiamondBadge({required this.number, required this.isDark});

  final int number;
  final bool isDark;

  static const _darkGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [AppColors.darkSurfaceElevated, AppColors.primaryDark],
  );
  static const _lightGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE6F8EE), Color(0xFFC4EED8)],
  );

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 52,
      height: 52,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: 0.785398, // 45deg
            child: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(11),
                gradient: isDark ? _darkGradient : _lightGradient,
              ),
            ),
          ),
          Text(
            '$number',
            style: TextStyle(
              color: isDark ? Colors.white : AppColors.primaryDark,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
