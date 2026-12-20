import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/shared/widgets/status_chip.dart';
import '../../../../core/utils/formatters.dart';
import '../../../goals/presentation/bloc/goals_cubit.dart';
import '../../domain/entities/memorization_entity.dart';
import '../bloc/memorization/memorization_bloc.dart';
import 'memorization_status_color.dart';
import 'practice_range.dart';

class MemorizationRangeCard extends StatelessWidget {
  const MemorizationRangeCard({super.key, required this.item});

  final MemorizationEntity item;

  @override
  Widget build(BuildContext context) {
    final m = item;
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${m.surahName} • ${m.startAyat}–${m.endAyat}',
                  style: AppTextStyles.headingSmall(context),
                ),
              ),
              StatusChip(label: m.status.label, color: m.status.color),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            'Repeat ×${m.repeatCount} • Updated ${formatDate(m.updatedAt)}',
            style: AppTextStyles.caption(context),
          ),
          const SizedBox(height: 10),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              DropdownButton<MemorizationStatus>(
                value: m.status,
                underline: const SizedBox.shrink(),
                borderRadius: BorderRadius.circular(16),
                items: [
                  for (final s in MemorizationStatus.values)
                    DropdownMenuItem(value: s, child: Text(s.label)),
                ],
                onChanged: (s) {
                  if (s != null) {
                    context.read<MemorizationBloc>().add(
                      UpdateMemorizationStatusEvent(m.id, s),
                    );
                    if (s == MemorizationStatus.memorized &&
                        m.status != MemorizationStatus.memorized) {
                      final count = (m.endAyat - m.startAyat + 1).clamp(1, 300);
                      context.read<GoalsCubit>().recordMemorizedAyats(count);
                    }
                  }
                },
              ),
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.headphones_rounded, size: 18),
                label: const Text('Practice'),
                onPressed: () => practiceRange(context, m),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
