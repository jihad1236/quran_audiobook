import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../widgets/daily_goals_card.dart';
import '../widgets/progress_header.dart';
import '../widgets/quran_progress_card.dart';
import '../widgets/streak_card.dart';
import '../widgets/last_position_hero.dart';
import '../widgets/weekly_chart_card.dart';

/// Goals & reading progress overview.
class PagesProgressPage extends StatelessWidget {
  const PagesProgressPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isDark ? AppGradients.night : AppGradients.scaffold,
        ),
        child: SafeArea(
          child: ResponsiveCenter(
            maxWidth: AppDimensions.readingMaxWidth,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: const [
                ProgressHeader(),
                SizedBox(height: 20),
                LastPositionHero(),
                SizedBox(height: 16),
                DailyGoalsCard(),
                SizedBox(height: 16),
                StreakCard(),
                SizedBox(height: 16),
                WeeklyChartCard(),
                SizedBox(height: 16),
                QuranProgressCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
