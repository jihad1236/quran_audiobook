import 'package:flutter/material.dart';

import '../../../core/theme/quran_theme.dart';

class HomeGreetingHeader extends StatelessWidget {
  const HomeGreetingHeader({
    super.key,
    required this.onSearchTap,
    required this.onNotificationTap,
  });

  final VoidCallback onSearchTap;
  final VoidCallback onNotificationTap;

  String _timeGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Assalamu Alaikum • Good Morning';
    if (hour < 17) return 'Assalamu Alaikum • Good Afternoon';
    return 'Assalamu Alaikum • Good Evening';
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const CircleAvatar(
          radius: 22,
          backgroundColor: QuranAppColors.emerald,
          child: Text(
            'JI',
            style: TextStyle(
              color: QuranAppColors.gold,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _timeGreeting(),
                style: QuranAppTextStyles.caption(context).copyWith(
                  color: QuranAppColors.gold,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '22 Jumada al-Thani 1448 AH',
                style: QuranAppTextStyles.headingSmall(context),
              ),
            ],
          ),
        ),
        IconButton(
          onPressed: onSearchTap,
          icon: const Icon(Icons.search_rounded),
          tooltip: 'Search Quran',
        ),
        IconButton(
          onPressed: onNotificationTap,
          icon: const Icon(Icons.notifications_none_rounded),
          tooltip: 'Reminders',
        ),
      ],
    );
  }
}
