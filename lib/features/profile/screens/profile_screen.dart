import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/quran_theme.dart';
import '../../downloads/screens/downloads_screen.dart';
import '../../explore/screens/explore_hub_screen.dart';
import '../../goals/bloc/goals_cubit.dart';
import '../../memorization/screens/memorization_screen.dart';
import '../../navigation/bloc/navigation_cubit.dart';
import '../../progress/screens/pages_progress_screen.dart';
import '../../settings/screens/settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final surface = Theme.of(context).colorScheme.surface;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Profile',
                        style: QuranAppTextStyles.headingLarge(context)
                            .copyWith(fontSize: 28),
                      ),
                      Text(
                        'Your Quran journey',
                        style: QuranAppTextStyles.caption(context)
                            .copyWith(fontSize: 14),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.settings_rounded,
                    color: QuranAppColors.primary,
                    size: 28,
                  ),
                  onPressed: () => _push(context, const SettingsScreen()),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Center(
              child: Stack(
                children: [
                  Container(
                    width: 128,
                    height: 128,
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: surface,
                      border: Border.all(color: QuranAppColors.mint, width: 4),
                    ),
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFFEAF6EE), Color(0xFFBFE3CC)],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                      child: Icon(
                        Icons.mosque_rounded,
                        size: 70,
                        color: QuranAppColors.primary,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 4,
                    bottom: 4,
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: QuranAppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(color: surface, width: 3),
                      ),
                      child: const Icon(
                        Icons.edit_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                'Muslim User',
                style: QuranAppTextStyles.headingLarge(context)
                    .copyWith(fontSize: 24),
              ),
            ),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Alhamdulillah',
                  style: TextStyle(
                    color: QuranAppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                SizedBox(width: 6),
                Icon(
                  Icons.verified_rounded,
                  color: QuranAppColors.primary,
                  size: 18,
                ),
              ],
            ),
            const SizedBox(height: 16),
            BlocBuilder<GoalsCubit, GoalsState>(
              builder: (context, g) => Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: _cardDeco(context, 22),
                child: Row(
                  children: [
                    _Stat(
                      Icons.menu_book_rounded,
                      '${g.ayatReadToday}',
                      'Surahs',
                    ),
                    _divider(),
                    _Stat(
                      Icons.headphones_rounded,
                      '${g.listeningMinutesToday ~/ 60}h ${g.listeningMinutesToday % 60}m',
                      'Listening',
                    ),
                    _divider(),
                    _Stat(
                      Icons.local_fire_department_rounded,
                      '${g.streakDays}',
                      'Day Streak',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            BlocBuilder<GoalsCubit, GoalsState>(
              builder: (context, g) {
                final goal = g.goals.isEmpty ? null : g.goals.first;
                final title = goal?.title ?? 'Daily Goal';
                final cur = goal?.currentValue ?? 0;
                final tgt = goal?.targetValue ?? 10;
                return Material(
                  color: QuranAppColors.primary,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: goal == null
                        ? null
                        : () =>
                              context.read<GoalsCubit>().incrementGoal(goal.id),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.track_changes_rounded,
                            color: QuranAppColors.gold,
                            size: 48,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Daily Goal',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                Text(
                                  '$title: $cur/$tgt',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: LinearProgressIndicator(
                                    value: goal?.progress ?? 0,
                                    minHeight: 7,
                                    color: QuranAppColors.gold,
                                    backgroundColor: Colors.white24,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white54),
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            Container(
              decoration: _cardDeco(context, 22),
              child: Column(
                children: [
                  _MenuRow(
                    Icons.bookmark_rounded,
                    'My Bookmarks',
                    () => context.read<NavigationCubit>().selectTab(2),
                  ),
                  _MenuRow(
                    Icons.sticky_note_2_rounded,
                    'My Notes',
                    () => context.read<NavigationCubit>().selectTab(2),
                  ),
                  _MenuRow(
                    Icons.history_rounded,
                    'Reading History',
                    () => _push(context, const PagesProgressScreen()),
                  ),
                  _MenuRow(
                    Icons.psychology_rounded,
                    'Memorization',
                    () => _push(context, const MemorizationScreen()),
                  ),
                  _MenuRow(
                    Icons.explore_rounded,
                    'Islamic Tools',
                    () => _push(context, const ExploreHubScreen()),
                  ),
                  _MenuRow(
                    Icons.download_rounded,
                    'Downloads',
                    () => _push(context, const DownloadsScreen()),
                    last: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Material(
              color: QuranAppColors.mint,
              shape: const StadiumBorder(),
              child: InkWell(
                customBorder: const StadiumBorder(),
                onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sharing is not available yet.'),
                  ),
                ),
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.share_rounded,
                        color: QuranAppColors.primaryDark,
                        size: 20,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Share App',
                        style: TextStyle(
                          color: QuranAppColors.primaryDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Widget _divider() =>
      Container(width: 1, height: 44, color: Colors.black12);

  static BoxDecoration _cardDeco(BuildContext context, double r) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return BoxDecoration(
      color: Theme.of(context).colorScheme.surface,
      borderRadius: BorderRadius.circular(r),
      boxShadow: isDark
          ? null
          : [
              BoxShadow(
                color: QuranAppColors.primary.withValues(alpha: 0.06),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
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
        Icon(icon, color: QuranAppColors.primary, size: 26),
        const SizedBox(height: 6),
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

class _MenuRow extends StatelessWidget {
  const _MenuRow(this.icon, this.title, this.onTap, {this.last = false});
  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final bool last;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(22),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      decoration: BoxDecoration(
        border: last
            ? null
            : const Border(bottom: BorderSide(color: Color(0x14000000))),
      ),
      child: Row(
        children: [
          Icon(icon, color: QuranAppColors.primary, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: QuranAppTextStyles.body(context)
                  .copyWith(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ),
          const Icon(
            Icons.chevron_right_rounded,
            color: Color(0xFF55615E),
            size: 26,
          ),
        ],
      ),
    ),
  );
}
