import 'package:flutter/material.dart';

import '../theme/quran_theme.dart';
import 'app_card.dart';

class StatTile extends StatelessWidget {
  const StatTile({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      child: Column(
        children: [
          Icon(icon, color: QuranAppColors.gold, size: 22),
          const SizedBox(height: 6),
          Text(value, style: QuranAppTextStyles.headingMedium(context)),
          Text(
            label,
            style: QuranAppTextStyles.caption(context),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
