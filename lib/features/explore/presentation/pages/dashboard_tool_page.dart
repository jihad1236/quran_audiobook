import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../domain/entities/prayer_dashboard.dart';
import '../bloc/prayer/prayer_cubit.dart';
import '../bloc/prayer/prayer_state.dart';
import '../widgets/explore_status_views.dart';
import 'explore_common.dart';

/// Qibla direction for where the device is. Needs a [PrayerCubit] above it.
class QiblaPage extends StatelessWidget {
  const QiblaPage({super.key});

  @override
  Widget build(BuildContext context) => _DashboardPage(
    title: 'Qibla direction',
    builder: (d) => [_QiblaCompass(qibla: d.qibla)],
  );
}

/// Hijri date, moon phase and the next Islamic event. Needs a [PrayerCubit]
/// above it.
class MoonPage extends StatelessWidget {
  const MoonPage({super.key});

  @override
  Widget build(BuildContext context) => _DashboardPage(
    title: 'Moon & events',
    builder: (d) => [
      _DateCard(dashboard: d),
      const SizedBox(height: 14),
      _MoonCard(moon: d.moon),
    ],
  );
}

/// Loads today's data for the device's position and shows part of it.
class _DashboardPage extends StatefulWidget {
  const _DashboardPage({required this.title, required this.builder});

  final String title;
  final List<Widget> Function(PrayerDashboard) builder;

  @override
  State<_DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<_DashboardPage> {
  @override
  void initState() {
    super.initState();
    context.read<PrayerCubit>().loadIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrayerCubit>();
    return BlocBuilder<PrayerCubit, PrayerState>(
      builder: (context, state) => ToolScaffold(
        title: widget.title,
        subtitle: state.query.location.name,
        body: ResponsiveCenter(
          maxWidth: AppDimensions.readingMaxWidth,
          child: switch (state.status) {
            PrayerStatus.initial ||
            PrayerStatus.loading => const ExploreLoadingView(),
            PrayerStatus.failure => ExploreErrorView(
              message:
                  state.errorMessage ??
                  'Something went wrong. Check your connection.',
              onRetry: cubit.load,
            ),
            PrayerStatus.success => ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
              children: [
                // Without a position, these are another city's figures.
                if (state.deviceLocation == null)
                  ToolCard(
                    child: Column(
                      children: [
                        Text(
                          'Your location is unavailable, so this shows '
                          '${state.query.location.name}.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.body(context),
                        ),
                        TextButton.icon(
                          onPressed: cubit.useDeviceLocation,
                          icon: const Icon(Icons.my_location_rounded),
                          label: const Text('Use my location'),
                        ),
                      ],
                    ),
                  ),
                ...widget.builder(state.dashboard!),
              ],
            ),
          },
        ),
      ),
    );
  }
}

class _QiblaCompass extends StatelessWidget {
  const _QiblaCompass({required this.qibla});
  final QiblaInfo qibla;

  @override
  Widget build(BuildContext context) {
    const north = TextStyle(
      color: AppColors.softGold,
      fontWeight: FontWeight.w800,
      fontSize: 18,
    );
    return Column(
      children: [
        HeroCard(
          child: Column(
            children: [
              const Text('N', style: north),
              const SizedBox(height: 8),
              Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.black.withValues(alpha: 0.3),
                  border: Border.all(color: AppColors.softGold, width: 3),
                ),
                child: Transform.rotate(
                  angle: qibla.direction.toDouble() * math.pi / 180,
                  child: const Icon(
                    Icons.navigation_rounded,
                    size: 140,
                    color: AppColors.softGold,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Text(
                '${qibla.direction}° ${qibla.compassBearing}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                '${qibla.distanceKm} km to the Kaaba',
                style: const TextStyle(color: Colors.white),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'This dial does not turn with your phone. Find north with a compass, '
          'point the top of your phone there, then face along the arrow.',
          textAlign: TextAlign.center,
          style: AppTextStyles.caption(context),
        ),
      ],
    );
  }
}

class _DateCard extends StatelessWidget {
  const _DateCard({required this.dashboard});
  final PrayerDashboard dashboard;

  @override
  Widget build(BuildContext context) {
    return HeroCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Text(
              dashboard.hijriFormatted,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.softGold,
                fontSize: 26,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              dashboard.gregorianFormatted,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}

class _MoonCard extends StatelessWidget {
  const _MoonCard({required this.moon});
  final MoonInfo moon;

  @override
  Widget build(BuildContext context) {
    return ToolCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '🌙 ${moon.phase} • ${moon.illuminationPct}% lit',
            style: AppTextStyles.headingSmall(context),
          ),
          Text(
            'Moon age ${moon.ageDays} days • next new moon ${moon.nextNewMoon}',
            style: AppTextStyles.caption(context),
          ),
          if (moon.hasNextEvent) ...[
            const SizedBox(height: 8),
            Text(
              'Next event: ${moon.nextEventName} — ${moon.nextEventHijriDate}',
              style: AppTextStyles.body(context),
            ),
          ],
        ],
      ),
    );
  }
}
