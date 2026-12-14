import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../goals/presentation/bloc/goals_cubit.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';

class DailyActivityCard extends StatelessWidget {
  const DailyActivityCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<GoalsCubit, GoalsState, (int, int, int)>(
      selector: (s) => (s.ayatReadToday, s.listeningMinutesToday, s.streakDays),
      builder: (context, v) => AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
        child: Row(
          children: [
            _stat(context, '${v.$1}', 'Ayat Today', AppIcons.quran),
            _divider(),
            _stat(context, '${v.$2}m', 'Listened', Icons.headphones_rounded),
            _divider(),
            _stat(
              context,
              '${v.$3} d',
              'Streak',
              Icons.local_fire_department_rounded,
            ),
          ],
        ),
      ),
    );
  }

  Widget _divider() => Container(
    width: 1,
    height: 40,
    color: AppColors.muted.withValues(alpha: 0.25),
  );

  Widget _stat(BuildContext context, String value, String label, Object icon) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isDark ? AppColors.glass : AppColors.mint,
              shape: BoxShape.circle,
            ),
            child: AppIcon(
              icon,
              color: isDark ? AppColors.softGold : AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(value, style: AppTextStyles.headingMedium(context)),
          Text(label, style: AppTextStyles.caption(context)),
        ],
      ),
    );
  }
}
