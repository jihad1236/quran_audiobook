import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../goals/presentation/bloc/goals_cubit.dart';

class StreakCard extends StatelessWidget {
  const StreakCard({super.key});

  static const _dayInitials = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context) {
    final streak = context.select<GoalsCubit, int>((c) => c.state.streakDays);
    final done = streak.clamp(0, 7);
    return AppCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.local_fire_department_rounded,
                  color: AppColors.gold,
                ),
              ),
              const SizedBox(width: 14),
              Text(
                '$streak day streak',
                style: AppTextStyles.headingSmall(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < 7; i++)
                Column(
                  children: [
                    Text(
                      _dayInitials[i],
                      style: AppTextStyles.caption(context),
                    ),
                    const SizedBox(height: 8),
                    _StreakDot(done: i < done),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StreakDot extends StatelessWidget {
  const _StreakDot({required this.done});

  final bool done;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: done ? AppGradients.brand : null,
        border: done ? null : Border.all(color: AppColors.gold, width: 1.5),
      ),
      child: Icon(
        done ? Icons.check_rounded : Icons.local_fire_department_rounded,
        size: 14,
        color: done ? Colors.white : AppColors.gold,
      ),
    );
  }
}
