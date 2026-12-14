import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../goals/domain/entities/daily_goal_entity.dart';
import '../../../goals/presentation/bloc/goals_cubit.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';

class DailyGoalsCard extends StatelessWidget {
  const DailyGoalsCard({super.key});

  static const _ringColors = [
    AppColors.primary,
    AppColors.gold,
    AppColors.greenBright,
  ];
  static const _ringIcons = [
    AppIcons.quran,
    Icons.headphones_rounded,
    Icons.psychology_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Daily goals', style: AppTextStyles.headingSmall(context)),
          const SizedBox(height: 14),
          BlocSelector<GoalsCubit, GoalsState, List<DailyGoalEntity>>(
            selector: (s) => s.goals,
            builder: (context, goals) => Column(
              children: [
                for (var i = 0; i < goals.length; i++)
                  _GoalRow(
                    title: goals[i].title,
                    detail:
                        '${goals[i].currentValue} of ${goals[i].targetValue} ${goals[i].unit}',
                    value: goals[i].progress,
                    color: _ringColors[i % _ringColors.length],
                    icon: _ringIcons[i % _ringIcons.length],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GoalRow extends StatelessWidget {
  const _GoalRow({
    required this.title,
    required this.detail,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String title;
  final String detail;
  final double value;
  final Color color;
  final Object icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            height: 56,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox.expand(
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 6,
                    strokeCap: StrokeCap.round,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.14),
                  ),
                ),
                AppIcon(icon, size: 20, color: color),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.headingSmall(context)),
                Text(detail, style: AppTextStyles.caption(context)),
              ],
            ),
          ),
          Text(
            '${(value * 100).round()}%',
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
