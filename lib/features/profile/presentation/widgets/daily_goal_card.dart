import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:quran_audiobook/core/constants/app_backgrounds.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../goals/presentation/bloc/goals_cubit.dart';

typedef _GoalData = ({
  String? id,
  String title,
  int current,
  int target,
  double progress,
});

/// First daily goal; tap increments it. Rebuilds only when that goal changes.
class DailyGoalCard extends StatelessWidget {
  const DailyGoalCard({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<GoalsCubit, GoalsState, _GoalData>(
      selector: (g) {
        final goal = g.goals.isEmpty ? null : g.goals.first;
        return (
          id: goal?.id,
          title: goal?.title ?? 'Daily Goal',
          current: goal?.currentValue ?? 0,
          target: goal?.targetValue ?? 10,
          progress: goal?.progress ?? 0.0,
        );
      },
      builder: (context, d) {
        final id = d.id;
        return Container(
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AppBackgrounds.playerMandala,
              fit: BoxFit.cover,
              alignment: Alignment.centerRight,
              // colorFilter: ColorFilter.mode(
              //   Colors.black.withValues(alpha: 0.28),
              //   BlendMode.darken,
              // ),
            ),
            gradient: AppGradients.hero,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: id == null
                  ? null
                  : () => context.read<GoalsCubit>().incrementGoal(id),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
                child: Row(
                  children: [
                    const Icon(
                      Icons.track_changes_rounded,
                      color: AppColors.softGold,
                      size: 44,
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
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            '${d.title}: ${d.current}/${d.target}',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 10),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: LinearProgressIndicator(
                              value: d.progress,
                              minHeight: 6,
                              color: Colors.white,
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
          ),
        );
      },
    );
  }
}
