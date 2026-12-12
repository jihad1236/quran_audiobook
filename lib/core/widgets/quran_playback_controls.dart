import 'package:flutter/material.dart';

import '../theme/quran_theme.dart';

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
          icon: const Icon(Icons.skip_previous_rounded),
          iconSize: 34,
        ),
        const SizedBox(width: 12),
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: QuranAppColors.green,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: QuranAppColors.green.withValues(alpha: 0.35),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: IconButton(
            onPressed: onPlayPause,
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
