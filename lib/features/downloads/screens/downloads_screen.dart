import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/datasources/quran_dummy_data.dart';
import '../../../data/models/download_model.dart';
import '../../audio_player/bloc/audio_player_bloc.dart';
import '../../audio_player/widgets/player_sheets.dart';
import '../bloc/downloads_bloc.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Downloads')),
      body: BlocConsumer<DownloadsBloc, DownloadsState>(
        listenWhen: (p, c) => c.error != null && p.error != c.error,
        listener: (context, s) =>
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(s.error!))),
        builder: (context, state) {
          final surahs = QuranDummyData.surahs;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
            children: [
              AppCard(
                child: Row(
                  children: [
                    const Icon(
                      Icons.storage_rounded,
                      color: QuranAppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '${state.totalDownloadedMb.toStringAsFixed(1)} MB used offline',
                      style: QuranAppTextStyles.headingSmall(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              for (final item in state.items) ...[
                _DownloadRow(item: item),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 8),
              BlocBuilder<AudioPlayerBloc, AudioPlayerState>(
                buildWhen: (p, c) => p.selectedReciter != c.selectedReciter,
                builder: (context, a) => Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Download a Surah',
                        style: QuranAppTextStyles.headingMedium(context),
                      ),
                    ),
                    ActionChip(
                      avatar: const Icon(
                        Icons.record_voice_over_rounded,
                        size: 18,
                      ),
                      label: Text(a.selectedReciter?.name ?? 'Reciter'),
                      onPressed: () => showReciterSheet(context),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              BlocBuilder<AudioPlayerBloc, AudioPlayerState>(
                buildWhen: (p, c) => p.selectedReciter != c.selectedReciter,
                builder: (context, a) {
                  final reciter = a.selectedReciter;
                  if (reciter == null) return const SizedBox.shrink();
                  return Column(
                    children: [
                      for (final s in surahs)
                        Builder(
                          builder: (context) {
                            final d = state.find(s.id, reciter.id);
                            return ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: QuranAppColors.mint,
                                child: Text(
                                  '${s.id}',
                                  style: const TextStyle(
                                    color: QuranAppColors.primary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              title: Text(s.nameEnglish),
                              subtitle: Text('${s.totalAyat} Ayat'),
                              trailing: switch (d?.status) {
                                DownloadStatus.completed => const Icon(
                                  Icons.offline_pin_rounded,
                                  color: QuranAppColors.primary,
                                ),
                                DownloadStatus.downloading => SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    value: d!.progress == 0 ? null : d.progress,
                                    strokeWidth: 3,
                                  ),
                                ),
                                _ => IconButton(
                                  icon: const Icon(Icons.download_rounded),
                                  onPressed: () => context
                                      .read<DownloadsBloc>()
                                      .add(StartDownloadEvent(s, reciter)),
                                ),
                              },
                            );
                          },
                        ),
                    ],
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

class _DownloadRow extends StatelessWidget {
  const _DownloadRow({required this.item});
  final DownloadModel item;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<DownloadsBloc>();
    final (label, color) = switch (item.status) {
      DownloadStatus.completed => ('Downloaded', QuranAppColors.green),
      DownloadStatus.downloading => ('Downloading', QuranAppColors.gold),
      DownloadStatus.paused => ('Paused', QuranAppColors.muted),
      DownloadStatus.notStarted => ('Not downloaded', QuranAppColors.muted),
    };
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.surahName,
                      style: QuranAppTextStyles.headingSmall(context),
                    ),
                    Text(
                      item.status == DownloadStatus.completed
                          ? '${item.reciterName} • ${item.totalMb} MB'
                          : '${item.reciterName} • ${(item.progress * 100).round()}%',
                      style: QuranAppTextStyles.caption(context),
                    ),
                  ],
                ),
              ),
              StatusChip(label: label, color: color),
            ],
          ),
          if (item.status == DownloadStatus.downloading ||
              item.status == DownloadStatus.paused) ...[
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: item.progress,
              color: QuranAppColors.primary,
              backgroundColor: QuranAppColors.muted.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(8),
            ),
          ],
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              if (item.status == DownloadStatus.downloading)
                TextButton(
                  onPressed: () => bloc.add(PauseDownloadEvent(item.id)),
                  child: const Text('Pause'),
                ),
              if (item.status == DownloadStatus.paused)
                TextButton(
                  onPressed: () => bloc.add(ResumeDownloadEvent(item.id)),
                  child: const Text('Resume'),
                ),
              TextButton(
                onPressed: () => bloc.add(DeleteDownloadEvent(item.id)),
                child: Text(
                  item.status == DownloadStatus.completed ? 'Delete' : 'Cancel',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
