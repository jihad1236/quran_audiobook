import 'package:flutter/material.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../widgets/account_section.dart';
import '../widgets/daily_goal_card.dart';
import '../widgets/profile_header.dart';
import '../widgets/profile_menu.dart';
import '../widgets/profile_stats_row.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isDark ? AppGradients.night : AppGradients.scaffold,
        ),
        child: const ResponsiveCenter(
          maxWidth: AppDimensions.readingMaxWidth,
          child: _ProfileBody(),
        ),
      ),
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody();

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: EdgeInsets.zero,
      children: const [
        ProfileHeader(),
        Padding(
          padding: EdgeInsets.fromLTRB(20, 24, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfileStatsRow(),
              SizedBox(height: 22),
              DailyGoalCard(),
              SizedBox(height: 22),
              ProfileMenu(),
              AccountSection(),
            ],
          ),
        ),
      ],
    );
  }
}
