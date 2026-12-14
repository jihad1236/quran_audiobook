import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/constants/app_backgrounds.dart';
import '../../../goals/domain/entities/reading_progress_entity.dart';
import '../../../goals/presentation/bloc/goals_cubit.dart';
import '../../../quran/presentation/bloc/surah_lookup.dart';
import '../../../../core/constants/app_icons.dart';
import '../../../../core/shared/widgets/app_icon.dart';

/// Tappable "last position" hero; opens the surah reader.
class LastPositionHero extends StatelessWidget {
  const LastPositionHero({super.key});

  static final _decoration = BoxDecoration(
    gradient: AppGradients.hero,
    image: DecorationImage(
      image: AppBackgrounds.playerMandala,
      fit: BoxFit.cover,
      alignment: Alignment.centerRight,
      // colorFilter: ColorFilter.mode(
      //   Colors.black.withValues(alpha: 0.28),
      //   BlendMode.darken,
      // ),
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
    return BlocSelector<GoalsCubit, GoalsState, ReadingProgressEntity>(
      selector: (s) => s.readingProgress,
      builder: (context, p) => InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: () {
          final surah = context.surahById(p.surahId);
          if (surah != null) {
            context.push(RouteNames.surah(surah.id), extra: surah);
          }
        },
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: _decoration,
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LAST POSITION',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 12,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${p.surahName} · ${p.surahId}:${p.ayatNumber}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Continue reading',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: const AppIcon(
                  AppIcons.quran,
                  color: AppColors.primaryDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
