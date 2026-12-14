import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../goals/presentation/bloc/goals_cubit.dart';
import 'profile_decoration.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';

/// Streak / ayat / listening stats; rebuilds only when these numbers change.
class ProfileStatsRow extends StatelessWidget {
  const ProfileStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<GoalsCubit, GoalsState, (int, int, int)>(
      selector: (g) => (g.streakDays, g.ayatReadToday, g.listeningMinutesToday),
      builder: (context, v) => Row(
        children: [
          _Stat(
            Icons.local_fire_department_rounded,
            '${v.$1}',
            'Day streak',
            AppColors.primary,
          ),
          const SizedBox(width: 12),
          _Stat(AppIcons.quran, '${v.$2}', 'Surahs', AppColors.primary),
          const SizedBox(width: 12),
          _Stat(
            Icons.headphones_rounded,
            '${v.$3 ~/ 60}h ${v.$3 % 60}m',
            'Listened',
            AppColors.primary,
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.icon, this.value, this.label, this.iconColor);

  final Object icon;
  final String value;
  final String label;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 18),
        decoration: profileCardDecoration(context, 20),
        child: Column(
          children: [
            AppIcon(icon, color: iconColor, size: 22),
            const SizedBox(height: 8),
            Text(
              value,
              style: AppTextStyles.headingMedium(context).copyWith(
                fontSize: 20,
                color: isDark ? Colors.white : AppColors.darkText,
              ),
            ),
            const SizedBox(height: 2),
            Text(label, style: AppTextStyles.caption(context)),
          ],
        ),
      ),
    );
  }
}
