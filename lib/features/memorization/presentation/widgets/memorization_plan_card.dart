import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_backgrounds.dart';
import '../bloc/memorization/memorization_bloc.dart';
import '../../domain/entities/memorization_entity.dart';
import 'practice_range.dart';

typedef _Plan = ({
  double percent,
  MemorizationEntity? active,
  int memorized,
  int total,
});

/// Hero card with overall memorization progress and the active range.
class MemorizationPlanCard extends StatelessWidget {
  const MemorizationPlanCard({super.key});

  static final _decoration = BoxDecoration(
    gradient: AppGradients.hero,
    image: DecorationImage(
      image: AppBackgrounds.islamicOrnamental,
      fit: BoxFit.cover,
      colorFilter: ColorFilter.mode(
        Colors.black.withValues(alpha: 0.24),
        BlendMode.darken,
      ),
    ),
    borderRadius: BorderRadius.circular(28),
    boxShadow: [
      BoxShadow(
        color: AppColors.primary.withValues(alpha: 0.25),
        blurRadius: 24,
        offset: const Offset(0, 10),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return BlocSelector<MemorizationBloc, MemorizationState, _Plan>(
      selector: (s) => (
        percent: s.items.isEmpty ? 0.0 : s.memorizedCount / s.items.length,
        active: s.activePlan,
        memorized: s.memorizedCount,
        total: s.items.length,
      ),
      builder: (context, p) {
        final active = p.active;
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: _decoration,
          child: Column(
            children: [
              Row(
                children: [
                  _PercentRing(percent: p.percent),
                  const SizedBox(width: 18),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'ACTIVE PLAN',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.7),
                            fontSize: 12,
                            letterSpacing: 1.6,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          active == null
                              ? 'All ranges memorized'
                              : '${active.surahName} · ${active.startAyat}–${active.endAyat}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${p.memorized} of ${p.total} ranges',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.primaryDark,
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 15,
                    ),
                  ),
                  onPressed: active == null
                      ? null
                      : () => practiceRange(context, active),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Start memorization session'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _PercentRing extends StatelessWidget {
  const _PercentRing({required this.percent});

  final double percent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 92,
      height: 92,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: percent,
              strokeWidth: 8,
              strokeCap: StrokeCap.round,
              color: AppColors.softGold,
              backgroundColor: AppColors.glass,
            ),
          ),
          Text(
            '${(percent * 100).round()}%',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}
