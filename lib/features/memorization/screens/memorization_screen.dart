import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../core/widgets/status_chip.dart';
import '../../../data/datasources/quran_dummy_data.dart';
import '../../../data/models/memorization_model.dart';
import '../../audio_player/bloc/audio_player_bloc.dart';
import '../bloc/memorization_bloc.dart';
import '../../audio_player/screens/audio_player_screen.dart';

class MemorizationScreen extends StatelessWidget {
  const MemorizationScreen({super.key});

  static Color _color(MemorizationStatus s) => switch (s) {
    MemorizationStatus.notStarted => QuranAppColors.muted,
    MemorizationStatus.learning => QuranAppColors.softGold,
    MemorizationStatus.practicing => QuranAppColors.gold,
    MemorizationStatus.memorized => QuranAppColors.green,
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Memorization')),
      body: BlocBuilder<MemorizationBloc, MemorizationState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: StatTile(
                    icon: Icons.verified_rounded,
                    value: '${state.memorizedCount}',
                    label: 'Memorized',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: StatTile(
                    icon: Icons.list_alt_rounded,
                    value: '${state.items.length}',
                    label: 'Ranges',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            for (final m in state.items) ...[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${m.surahName} • ${m.startAyat}–${m.endAyat}',
                            style: QuranAppTextStyles.headingSmall(context),
                          ),
                        ),
                        StatusChip(
                          label: m.statusLabel,
                          color: _color(m.status),
                        ),
                      ],
                    ),
                    Text(
                      'Repeat ×${m.repeatCount} • Updated ${formatDate(m.updatedAt)}',
                      style: QuranAppTextStyles.caption(context),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        DropdownButton<MemorizationStatus>(
                          value: m.status,
                          underline: const SizedBox.shrink(),
                          items: [
                            for (final s in MemorizationStatus.values)
                              DropdownMenuItem(
                                value: s,
                                child: Text(m.copyWith(status: s).statusLabel),
                              ),
                          ],
                          onChanged: (s) {
                            if (s != null) {
                              context.read<MemorizationBloc>().add(
                                UpdateMemorizationStatusEvent(m.id, s),
                              );
                            }
                          },
                        ),
                        const Spacer(),
                        FilledButton.icon(
                          icon: const Icon(Icons.headphones_rounded, size: 18),
                          label: const Text('Practice'),
                          onPressed: () {
                            final surah = QuranDummyData.surahs.firstWhere(
                              (s) => s.id == m.surahId,
                            );
                            final audio = context.read<AudioPlayerBloc>();
                            audio.add(
                              PlaySurahEvent(
                                surah,
                                startAyatNumber: m.startAyat,
                              ),
                            );
                            audio.add(
                              ConfigureMemorizationRangeEvent(
                                startAyat: m.startAyat,
                                endAyat: m.endAyat,
                                repeatPerAyat: m.repeatCount,
                              ),
                            );
                            final nav = Navigator.of(context);
                            nav.popUntil((r) => r.isFirst);
                            nav.push(
                              MaterialPageRoute<void>(
                                builder: (_) => const AudioPlayerScreen(),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }
}
