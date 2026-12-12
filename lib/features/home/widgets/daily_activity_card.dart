import 'package:flutter/material.dart';

import '../../../core/theme/quran_theme.dart';

class DailyActivityCard extends StatelessWidget {
  const DailyActivityCard({
    super.key,
    required this.ayatReadToday,
    required this.listeningMinutesToday,
    required this.streakDays,
  });

  final int ayatReadToday;
  final int listeningMinutesToday;
  final int streakDays;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            _stat(context, '$ayatReadToday', 'Ayat Today', Icons.menu_book),
            _divider(),
            _stat(
              context,
              '${listeningMinutesToday}m',
              'Listened',
              Icons.headphones,
            ),
            _divider(),
            _stat(
              context,
              '$streakDays d',
              'Streak',
              Icons.local_fire_department,
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(
    width: 1,
    height: 36,
    color: QuranAppColors.muted.withValues(alpha: 0.25),
  );

  Widget _stat(
    BuildContext context,
    String value,
    String label,
    IconData icon,
  ) {
    return Expanded(
      child: Column(
        children: [
          Icon(icon, color: QuranAppColors.gold, size: 20),
          const SizedBox(height: 6),
          Text(value, style: QuranAppTextStyles.headingMedium(context)),
          Text(label, style: QuranAppTextStyles.caption(context)),
        ],
      ),
    );
  }
}
