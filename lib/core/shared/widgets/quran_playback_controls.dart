import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

class QuranPlaybackControls extends StatelessWidget {
  const QuranPlaybackControls({
    super.key,
    required this.isPlaying,
    required this.onPlayPause,
    required this.onPrevious,
    required this.onNext,
    this.onSeekBackward,
    this.onSeekForward,
  });

  final bool isPlaying;
  final VoidCallback onPlayPause;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback? onSeekBackward;
  final VoidCallback? onSeekForward;

  static final _playDecoration = BoxDecoration(
    color: AppColors.green,
    shape: BoxShape.circle,
    boxShadow: [
      BoxShadow(
        color: AppColors.green.withValues(alpha: 0.35),
        blurRadius: 16,
        offset: const Offset(0, 6),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (onSeekBackward != null)
          IconButton(
            onPressed: onSeekBackward,
            icon: const Icon(Icons.replay_10_rounded),
            iconSize: 28,
          ),
        IconButton(
          onPressed: onPrevious,
          tooltip: 'Previous',
          icon: const Icon(Icons.skip_previous_rounded),
          iconSize: 34,
        ),
        const SizedBox(width: 12),
        Container(
          width: 68,
          height: 68,
          decoration: _playDecoration,
          child: IconButton(
            onPressed: onPlayPause,
            tooltip: isPlaying ? 'Pause' : 'Play',
            icon: Icon(
              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              color: Colors.white,
              size: 36,
            ),
          ),
        ),
        const SizedBox(width: 12),
        IconButton(
          onPressed: onNext,
          tooltip: 'Next',
          icon: const Icon(Icons.skip_next_rounded),
          iconSize: 34,
        ),
        if (onSeekForward != null)
          IconButton(
            onPressed: onSeekForward,
            icon: const Icon(Icons.forward_10_rounded),
            iconSize: 28,
          ),
      ],
    );
  }
}
