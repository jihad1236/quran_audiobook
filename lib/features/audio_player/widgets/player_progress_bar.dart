import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../core/utils/formatters.dart';
import '../bloc/audio_player_bloc.dart';

/// Only this widget rebuilds on each playback tick.
class PlayerProgressBar extends StatelessWidget {
  const PlayerProgressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioPlayerBloc, AudioPlayerState>(
      buildWhen: (p, c) =>
          p.positionSeconds != c.positionSeconds ||
          p.currentAyatIndex != c.currentAyatIndex,
      builder: (context, s) {
        final total = s.currentAyatDuration;
        return Column(
          children: [
            Slider(
              value: s.positionSeconds.clamp(0, total).toDouble(),
              max: total.toDouble(),
              onChanged: (v) => context.read<AudioPlayerBloc>().add(
                SeekAudioEvent(v.round()),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    formatDuration(s.positionSeconds),
                    style: QuranAppTextStyles.caption(context),
                  ),
                  Text(
                    formatDuration(total),
                    style: QuranAppTextStyles.caption(context),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
