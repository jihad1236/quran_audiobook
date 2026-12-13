import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/formatters.dart';
import '../bloc/audio_player/audio_player_bloc.dart';

/// Gradient (greenLight -> softGold) track used by the player slider.
class _GradientTrack extends SliderTrackShape {
  const _GradientTrack();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final h = sliderTheme.trackHeight ?? 6;
    final top = offset.dy + (parentBox.size.height - h) / 2;
    return Rect.fromLTWH(offset.dx, top, parentBox.size.width, h);
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );
    final canvas = context.canvas;
    final r = Radius.circular(rect.height / 2);
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, r),
      Paint()..color = sliderTheme.inactiveTrackColor ?? Colors.white24,
    );
    final active = Rect.fromLTRB(
      rect.left,
      rect.top,
      thumbCenter.dx,
      rect.bottom,
    );
    if (active.width > 0) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(active, r),
        Paint()
          ..shader = const LinearGradient(
            colors: [AppColors.greenLight, AppColors.softGold],
          ).createShader(rect),
      );
    }
  }
}

/// Position/duration selected as one comparable value.
typedef _Progress = ({int position, int total});

_Progress _progressOf(AudioPlayerState s) =>
    (position: s.positionSeconds, total: s.currentAyatDuration);

/// Only the slider and the two time labels rebuild on each playback tick;
/// the repaint boundary keeps the rest of the player untouched.
class PlayerProgressBar extends StatelessWidget {
  const PlayerProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Column(
        children: [
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 6,
              trackShape: const _GradientTrack(),
              inactiveTrackColor: Colors.white.withValues(alpha: 0.2),
              thumbColor: Colors.white,
              thumbShape: const RoundSliderThumbShape(
                enabledThumbRadius: 9,
                elevation: 3,
              ),
              overlayColor: Colors.white.withValues(alpha: 0.12),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
            ),
            child: BlocSelector<AudioPlayerBloc, AudioPlayerState, _Progress>(
              selector: _progressOf,
              builder: (context, p) => Slider(
                value: p.position.clamp(0, p.total).toDouble(),
                max: p.total.toDouble(),
                onChanged: (v) => context.read<AudioPlayerBloc>().add(
                  SeekAudioEvent(v.round()),
                ),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: _TimeLabels(),
          ),
        ],
      ),
    );
  }
}

class _TimeLabels extends StatelessWidget {
  const _TimeLabels();

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 13,
      color: Colors.white.withValues(alpha: 0.7),
    );
    return BlocSelector<AudioPlayerBloc, AudioPlayerState, _Progress>(
      selector: _progressOf,
      builder: (context, p) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(formatDuration(p.position), style: style),
          Text(formatDuration(p.total), style: style),
        ],
      ),
    );
  }
}
