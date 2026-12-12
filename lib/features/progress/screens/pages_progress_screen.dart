import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../data/datasources/quran_dummy_data.dart';
import '../../goals/bloc/goals_cubit.dart';
import '../../surah/screens/surah_reader_screen.dart';

/// Reading progress overview (completion ring, stats, weekly chart).
class PagesProgressScreen extends StatelessWidget {
  const PagesProgressScreen({super.key});

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _weekly = [0.8, 0.5, 1.0, 0.7, 1.0, 0.6, 1.0];

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    const percent = 0.52;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.of(context).maybePop(),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pages',
                      style: QuranAppTextStyles.headingLarge(context)
                          .copyWith(fontSize: 26),
                    ),
                    Text(
                      'Your reading progress',
                      style: QuranAppTextStyles.caption(context),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Center(
              child: SizedBox(
                width: 210,
                height: 210,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox.expand(
                      child: CircularProgressIndicator(
                        value: percent,
                        strokeWidth: 14,
                        strokeCap: StrokeCap.round,
                        color: QuranAppColors.primary,
                        backgroundColor: QuranAppColors.mint,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.menu_book_rounded,
                          size: 44,
                          color: QuranAppColors.primary,
                        ),
                        Text(
                          '52%',
                          style: QuranAppTextStyles.headingLarge(context)
                              .copyWith(fontSize: 38),
                        ),
                        Text(
                          'Completed',
                          style: QuranAppTextStyles.body(context)
                              .copyWith(fontSize: 16),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: QuranAppColors.lightBorder),
              ),
              child: const Row(
                children: [
                  _Stat(Icons.menu_book_outlined, '6236', 'Total Ayat'),
                  _Stat(Icons.check_circle_rounded, '3241', 'Read'),
                  _Stat(Icons.calendar_month_rounded, '48', 'Pages'),
                ],
              ),
            ),
            const SizedBox(height: 20),
            BlocBuilder<GoalsCubit, GoalsState>(
              builder: (context, g) {
                final p = g.readingProgress;
                final surah = QuranDummyData.surahs.firstWhere(
                  (s) => s.id == p.surahId,
                );
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Current Reading',
                            style: QuranAppTextStyles.headingSmall(context)
                                .copyWith(fontSize: 17),
                          ),
                        ),
                        FilledButton.icon(
                          style: FilledButton.styleFrom(
                            backgroundColor: QuranAppColors.primary,
                          ),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => SurahReaderScreen(surah: surah),
                            ),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: const Text('Continue'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: QuranAppColors.lightBorder),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              gradient: const LinearGradient(
                                colors: [Color(0xFF9FD3B4), Color(0xFF0E5A40)],
                              ),
                            ),
                            child: const Icon(
                              Icons.mosque_rounded,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Surah ${p.surahName}',
                                  style: QuranAppTextStyles.headingSmall(
                                    context,
                                  ),
                                ),
                                Text(
                                  'Ayat ${p.ayatNumber}',
                                  style: QuranAppTextStyles.body(context),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Weekly Progress',
                    style: QuranAppTextStyles.headingSmall(context)
                        .copyWith(fontSize: 17),
                  ),
                ),
                const Text(
                  'See All ›',
                  style: TextStyle(color: QuranAppColors.primary),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 120,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < 7; i++)
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            width: 22,
                            height: 90 * _weekly[i],
                            decoration: BoxDecoration(
                              color: QuranAppColors.primary,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _days[i],
                            style: QuranAppTextStyles.caption(context),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: QuranAppColors.mint,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  Text(
                    '“Indeed, with hardship comes ease.”',
                    textAlign: TextAlign.center,
                    style: QuranAppTextStyles.body(context)
                        .copyWith(fontSize: 16),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '— Quran 94:6',
                    style: QuranAppTextStyles.caption(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.value, this.label);
  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Icon(icon, color: QuranAppColors.primary, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: QuranAppTextStyles.headingMedium(context)
              .copyWith(fontSize: 19),
        ),
        Text(label, style: QuranAppTextStyles.caption(context)),
      ],
    ),
  );
}
