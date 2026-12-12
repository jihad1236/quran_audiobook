import 'package:flutter/material.dart';

import '../theme/quran_theme.dart';

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.color = QuranAppColors.gold,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: QuranAppTextStyles.caption(context)
            .copyWith(color: color, fontWeight: FontWeight.w700, fontSize: 11),
      ),
    );
  }
}
