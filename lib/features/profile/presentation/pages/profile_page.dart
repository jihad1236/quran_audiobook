import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';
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
    return const CustomScrollView(
      slivers: [
        ProfileHeader(),
        SliverPadding(
          padding: EdgeInsets.fromLTRB(20, 4, 20, 24),
          sliver: SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _EditProfile(),
                ProfileStatsRow(),
                SizedBox(height: 22),
                DailyGoalCard(),
                SizedBox(height: 22),
                ProfileMenu(),
                SizedBox(height: 22),
                AccountSection(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Guests have no profile to edit.
class _EditProfile extends StatelessWidget {
  const _EditProfile();

  @override
  Widget build(BuildContext context) =>
      context.watch<AuthCubit?>()?.state == null
      ? const SizedBox(height: 8)
      : const Padding(
          padding: EdgeInsets.only(bottom: 24),
          child: Center(child: EditProfileButton()),
        );
}
