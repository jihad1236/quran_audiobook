import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../domain/entities/memorization_entity.dart';
import '../bloc/memorization/memorization_bloc.dart';

typedef _Counts = ({int memorized, int learning, int practicing});

class MemorizationStatsRow extends StatelessWidget {
  const MemorizationStatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MemorizationBloc, MemorizationState, _Counts>(
      selector: (s) => (
        memorized: s.memorizedCount,
        learning: s.countOf(MemorizationStatus.learning),
        practicing: s.countOf(MemorizationStatus.practicing),
      ),
      builder: (context, c) => Row(
        children: [
          Expanded(
            child: _Stat('${c.memorized}', 'Memorized', AppColors.green),
          ),
          const SizedBox(width: 12),
          Expanded(child: _Stat('${c.learning}', 'Learning', AppColors.gold)),
          const SizedBox(width: 12),
          Expanded(
            child: _Stat('${c.practicing}', 'Practicing', AppColors.primary),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label, this.color);

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                color: color,
                fontSize: 28,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(label, style: AppTextStyles.caption(context)),
          ],
        ),
      ),
    );
  }
}
