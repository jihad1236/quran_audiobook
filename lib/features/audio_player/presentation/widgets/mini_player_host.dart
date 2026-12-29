import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/shared/widgets/quran_mini_player.dart';
import '../bloc/audio_player/audio_player_bloc.dart';

/// The mini player, shown only while an Ayat is being listened to (playing or
/// paused). Rebuilds on track changes; progress ticks stay in the inner
/// selector so the page around it is untouched during playback.
class MiniPlayerHost extends StatelessWidget {
  const MiniPlayerHost({super.key, this.safeBottom = false});

  /// Pads for the system navigation bar, for pages with nothing below.
  final bool safeBottom;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      AudioPlayerBloc,
      AudioPlayerState,
      ({
        bool active,
        String? title,
        String? arabic,
        String? reciter,
        int? ayah,
        bool playing,
      })
    >(
      selector: (s) => (
        active: s.isActive,
        title: s.currentSurah?.nameEnglish,
        arabic: s.currentSurah?.nameArabic,
        reciter: s.selectedReciter?.name,
        ayah: s.currentAyat?.ayatNumber,
        playing: s.isPlaying,
      ),
      builder: (context, v) {
        if (!v.active || v.title == null) return const SizedBox.shrink();
        final player = context.read<AudioPlayerBloc>();
        return SafeArea(
          top: false,
          bottom: safeBottom,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: AppDimensions.readingMaxWidth,
              ),
              child: BlocSelector<AudioPlayerBloc, AudioPlayerState, double>(
                selector: (s) => s.progress,
                builder: (context, progress) => QuranMiniPlayer(
                  title: v.title!,
                  arabicTitle: v.arabic,
                  subtitle: [
                    if (v.ayah != null) 'Ayah ${v.ayah}',
                    v.reciter ?? 'Mishary Alafasy',
                  ].join(' · '),
                  isPlaying: v.playing,
                  progress: progress,
                  onPlayPause: () => player.add(const TogglePlayPauseEvent()),
                  onClose: () => player.add(const DismissPlayerEvent()),
                  onTap: () => context.push(RouteNames.player),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
