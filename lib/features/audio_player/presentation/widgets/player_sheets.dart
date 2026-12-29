import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/shared/widgets/app_bottom_sheet.dart';
import '../bloc/audio_player/audio_player_bloc.dart';

const _speeds = [0.5, 0.75, 1.0, 1.25, 1.5, 2.0];
const _timers = <int>[5, 10, 15, 30, 45, 60];

Widget _option(
  BuildContext ctx,
  String label,
  bool selected,
  VoidCallback onTap,
) {
  return Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Material(
      color: selected ? AppColors.mint : AppColors.mintSoft,
      borderRadius: BorderRadius.circular(16),
      child: ListTile(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: selected ? AppColors.primary : AppColors.lightBorder,
          ),
        ),
        title: Text(
          label,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: AppColors.darkText,
          ),
        ),
        trailing: selected
            ? const Icon(Icons.check_circle_rounded, color: AppColors.primary)
            : null,
        onTap: () {
          onTap();
          ctx.pop();
        },
      ),
    ),
  );
}

void showSpeedSheet(BuildContext context) {
  final bloc = context.read<AudioPlayerBloc>();
  showAppSheet<void>(
    context,
    title: 'Playback Speed',
    builder: (ctx) => Column(
      children: [
        for (final s in _speeds)
          _option(
            ctx,
            '${s}x',
            bloc.state.speed == s,
            () => bloc.add(ChangeSpeedEvent(s)),
          ),
      ],
    ),
  );
}

void showSleepTimerSheet(BuildContext context) {
  final bloc = context.read<AudioPlayerBloc>();
  showAppSheet<void>(
    context,
    title: 'Sleep Timer',
    builder: (ctx) => Column(
      children: [
        _option(
          ctx,
          'Off',
          bloc.state.sleepTimerMinutes == null,
          () => bloc.add(const SetSleepTimerEvent(null)),
        ),
        for (final m in _timers)
          _option(
            ctx,
            '$m minutes',
            bloc.state.sleepTimerMinutes == m,
            () => bloc.add(SetSleepTimerEvent(m)),
          ),
        _option(ctx, 'End of current Surah', false, () {
          final s = bloc.state;
          final remaining = s.ayats
              .skip(s.currentAyatIndex)
              .fold<int>(0, (a, e) => a + e.durationSeconds);
          bloc.add(
            SetSleepTimerEvent(
              (remaining / 60).ceil().clamp(1, 600),
              atSurahEnd: true,
            ),
          );
        }),
      ],
    ),
  );
}

void showPlaybackModeSheet(BuildContext context) {
  final bloc = context.read<AudioPlayerBloc>();
  showAppSheet<void>(
    context,
    title: 'Playback Mode',
    builder: (ctx) => Column(
      children: [
        for (final m in PlaybackMode.values)
          _option(
            ctx,
            switch (m) {
              PlaybackMode.fullSurah => 'Full Surah (loops)',
              PlaybackMode.individualAyat => 'Individual Ayat',
              PlaybackMode.sequentialAyat => 'Sequential Ayat',
              PlaybackMode.repeatAyat => 'Repeat Ayat',
              PlaybackMode.memorization => 'Memorization range',
            },
            bloc.state.mode == m,
            () => bloc.add(ChangePlaybackModeEvent(m)),
          ),
      ],
    ),
  );
}

void showReciterSheet(BuildContext context) {
  final bloc = context.read<AudioPlayerBloc>();
  showAppSheet<void>(
    context,
    title: 'Choose Reciter',
    builder: (ctx) => BlocProvider.value(
      value: bloc,
      child: BlocBuilder<AudioPlayerBloc, AudioPlayerState>(
        buildWhen: (p, c) =>
            p.reciters != c.reciters || p.selectedReciter != c.selectedReciter,
        builder: (context, s) => Column(
          children: [
            for (final r in s.reciters)
              ListTile(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                leading: Icon(
                  s.selectedReciter?.id == r.id
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: AppColors.primary,
                ),
                title: Text(r.name),
                subtitle: Text('${r.style}\n${r.audioFormat}'),
                isThreeLine: true,
                trailing: IconButton(
                  icon: Icon(
                    r.isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: AppColors.primary,
                  ),
                  onPressed: () => bloc.add(ToggleFavoriteReciterEvent(r.id)),
                ),
                onTap: () {
                  bloc.add(SelectReciterEvent(r));
                  ctx.pop();
                },
              ),
          ],
        ),
      ),
    ),
  );
}

void showMemorizationSheet(BuildContext context) {
  final bloc = context.read<AudioPlayerBloc>();
  final total = bloc.state.currentSurah?.totalAyat ?? 1;
  var start = bloc.state.memStartAyat.clamp(1, total);
  var end = bloc.state.memEndAyat.clamp(start, total);
  var repeat = bloc.state.memRepeatPerAyat;
  showAppSheet<void>(
    context,
    title: 'Memorization Mode',
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, set) => Column(
        children: [
          _stepper(
            'Start Ayat',
            start,
            1,
            total,
            (v) => set(() {
              start = v;
              if (end < start) end = start;
            }),
          ),
          _stepper('End Ayat', end, start, total, (v) => set(() => end = v)),
          _stepper(
            'Repeat each Ayat',
            repeat,
            1,
            20,
            (v) => set(() => repeat = v),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                shape: const StadiumBorder(),
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: () {
                bloc.add(
                  ConfigureMemorizationRangeEvent(
                    startAyat: start,
                    endAyat: end,
                    repeatPerAyat: repeat,
                  ),
                );
                ctx.pop();
              },
              child: const Text('Start memorizing'),
            ),
          ),
        ],
      ),
    ),
  );
}

Widget _stepper(
  String label,
  int value,
  int min,
  int max,
  ValueChanged<int> onChanged,
) {
  return Row(
    children: [
      Expanded(child: Text(label)),
      IconButton(
        onPressed: value > min ? () => onChanged(value - 1) : null,
        icon: const Icon(Icons.remove_circle_outline),
      ),
      Text('$value'),
      IconButton(
        onPressed: value < max ? () => onChanged(value + 1) : null,
        icon: const Icon(Icons.add_circle_outline),
      ),
    ],
  );
}
