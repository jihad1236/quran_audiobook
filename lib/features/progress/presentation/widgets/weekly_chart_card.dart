import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../goals/presentation/bloc/goals_cubit.dart';

/// Weekly listening bars built from persisted daily activity.
class WeeklyChartCard extends StatelessWidget {
  const WeeklyChartCard({super.key});

  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final (weekly, todayMinutes) =
        context.select<GoalsCubit, (Map<String, int>, int)>(
          (c) => (c.state.weeklyListeningMinutes, c.state.listeningMinutesToday),
        );
    final now = DateTime.now();
    final todayIndex = now.weekday - 1; // Mon = 0
    final monday = DateTime(now.year, now.month, now.day)
        .subtract(Duration(days: todayIndex));
    final values = [
      for (var i = 0; i < 7; i++)
        weekly[GoalsCubit.dateKey(monday.add(Duration(days: i)))] ??
            (i == todayIndex ? todayMinutes : 0),
    ];
    final max = values.reduce((a, b) => a > b ? a : b);
    return RepaintBoundary(
      child: AppCard(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'This week',
                    style: AppTextStyles.headingSmall(context),
                  ),
                ),
                Text('Minutes listened', style: AppTextStyles.caption(context)),
              ],
            ),
            const SizedBox(height: 16),
            if (max == 0)
              SizedBox(
                height: 130,
                child: Center(
                  child: Text(
                    'No listening yet. Your activity will appear here.',
                    textAlign: TextAlign.center,
                    style: AppTextStyles.caption(context),
                  ),
                ),
              )
            else
              SizedBox(
                height: 130,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < 7; i++)
                      Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              width: 22,
                              height: values[i] == 0
                                  ? 4
                                  : 100 * values[i] / max,
                              decoration: BoxDecoration(
                                gradient: AppGradients.brand,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _days[i],
                              style: AppTextStyles.caption(context),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
