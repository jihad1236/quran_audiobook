import 'package:flutter/material.dart';

import '../theme/quran_theme.dart';

/// Dark-green player bar docked above the bottom navigation.
class QuranMiniPlayer extends StatelessWidget {
  const QuranMiniPlayer({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isPlaying,
    required this.onPlayPause,
    this.progress = 0.0,
    this.onNext,
    this.onPrevious,
    this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isPlaying;
  final double progress;
  final VoidCallback onPlayPause;
  final VoidCallback? onNext;
  final VoidCallback? onPrevious;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: QuranAppColors.primaryDark,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      child: InkWell(
        onTap: onTap,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 18),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1B3D3A), Color(0xFFB9854A)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: const Icon(
                  Icons.mosque_rounded,
                  color: Color(0xFF14291F),
                  size: 28,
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
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFFCFE6D8),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (onPrevious != null)
                IconButton(
                  onPressed: onPrevious,
                  icon: const Icon(
                    Icons.skip_previous_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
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
                      color: QuranAppColors.primaryDark,
                      size: 30,
                    ),
                  ),
                ),
              ),
              if (onNext != null)
                IconButton(
                  onPressed: onNext,
                  icon: const Icon(
                    Icons.skip_next_rounded,
                    color: Colors.white,
                    size: 30,
                  ),
                ),
              const Icon(
                Icons.keyboard_arrow_up_rounded,
                color: Colors.white,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
