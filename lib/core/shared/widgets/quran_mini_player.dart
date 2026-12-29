import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../constants/app_backgrounds.dart';
import '../../constants/app_icons.dart';
import 'app_icon.dart';

/// Floating green player bar docked above the bottom navigation.
class QuranMiniPlayer extends StatelessWidget {
  const QuranMiniPlayer({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isPlaying,
    required this.onPlayPause,
    this.arabicTitle,
    this.progress = 0.0,
    this.onTap,
    this.onClose,
  });

  final String title;
  final String subtitle;
  final String? arabicTitle;
  final bool isPlaying;
  final double progress;
  final VoidCallback onPlayPause;
  final VoidCallback? onTap;
  final VoidCallback? onClose;

  static final _radius = BorderRadius.circular(24);
  static final _shadow = [
    BoxShadow(
      color: AppColors.primaryDark.withValues(alpha: 0.28),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];
  static final _artDecoration = BoxDecoration(
    color: AppColors.glass,
    borderRadius: BorderRadius.circular(14),
  );
  static final _arabicStyle = AppTextStyles.arabicQuran(
    fontSize: 16,
    color: AppColors.softGold,
  ).copyWith(height: 1.2);
  static final _barRadius = BorderRadius.circular(4);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: AppGradients.miniPlayer,
          image: DecorationImage(
            image: AppBackgrounds.playerMandala,
            fit: BoxFit.cover,
            opacity: 0.85,
          ),
          borderRadius: _radius,
          boxShadow: _shadow,
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            borderRadius: _radius,
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                12,
                12,
                onClose == null ? 12 : 4,
                12,
              ),
              child: Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    alignment: Alignment.center,
                    decoration: _artDecoration,
                    child: arabicTitle == null
                        ? const AppIcon(
                            AppIcons.quran,
                            color: AppColors.softGold,
                          )
                        : Text(
                            arabicTitle!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textDirection: TextDirection.rtl,
                            style: _arabicStyle,
                          ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFFCFE9DA),
                            fontSize: 12.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: _barRadius,
                          child: LinearProgressIndicator(
                            value: progress.clamp(0.0, 1.0),
                            minHeight: 4,
                            backgroundColor: AppColors.glass,
                            valueColor: const AlwaysStoppedAnimation(
                              Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Material(
                    color: Colors.white,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: onPlayPause,
                      child: SizedBox(
                        width: 46,
                        height: 46,
                        child: Icon(
                          isPlaying
                              ? Icons.pause_rounded
                              : Icons.play_arrow_rounded,
                          color: AppColors.primaryDark,
                          size: 28,
                        ),
                      ),
                    ),
                  ),
                  if (onClose != null)
                    IconButton(
                      onPressed: onClose,
                      tooltip: 'Stop and close',
                      icon: const Icon(Icons.close_rounded),
                      color: Colors.white,
                      iconSize: 22,
                      visualDensity: VisualDensity.compact,
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
