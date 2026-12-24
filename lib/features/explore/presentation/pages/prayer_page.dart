import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di/injection_container.dart';
import '../../../../app/reminders/azan_service.dart';
import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../domain/entities/prayer_dashboard.dart';
import '../../domain/entities/prayer_location.dart';
import '../../domain/entities/prayer_query.dart';
import '../../domain/entities/prayer_times.dart';
import '../bloc/prayer/prayer_cubit.dart';
import '../bloc/prayer/prayer_state.dart';
import '../widgets/azan_card.dart';
import '../widgets/explore_status_views.dart';
import 'explore_common.dart';

/// Prayer times, Qibla, Hijri date, moon and Ramadan timetable. Needs a
/// [PrayerCubit] above it.
class PrayerPage extends StatefulWidget {
  const PrayerPage({super.key});

  @override
  State<PrayerPage> createState() => _PrayerPageState();
}

class _PrayerPageState extends State<PrayerPage> {
  @override
  void initState() {
    super.initState();
    context.read<PrayerCubit>().loadIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<PrayerCubit, PrayerState>(
      // The azan alarms follow the city, method and madhab picked here.
      listenWhen: (p, c) => p.query != c.query,
      listener: (context, state) {
        if (AzanService.isSupported && sl.isRegistered<AzanService>()) {
          sl<AzanService>().useQuery(state.query);
        }
      },
      child: BlocSelector<PrayerCubit, PrayerState, String>(
        selector: (s) => s.query.location.name,
        builder: (context, city) => ToolScaffold(
          title: 'Prayer times',
          subtitle: city,
          body: const ResponsiveCenter(child: _PrayerBody()),
        ),
      ),
    );
  }
}

class _PrayerBody extends StatelessWidget {
  const _PrayerBody();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PrayerCubit, PrayerState>(
      builder: (context, state) => switch (state.status) {
        PrayerStatus.initial ||
        PrayerStatus.loading => const ExploreLoadingView(),
        PrayerStatus.failure => ExploreErrorView(
          message:
              state.errorMessage ??
              'Something went wrong. Check your connection.',
          onRetry: () => context.read<PrayerCubit>().load(),
        ),
        PrayerStatus.success => _PrayerContent(
          query: state.query,
          dashboard: state.dashboard!,
        ),
      },
    );
  }
}

/// Owns the single 1 s ticker; only the countdown texts listen to it.
class _PrayerContent extends StatefulWidget {
  const _PrayerContent({required this.query, required this.dashboard});

  final PrayerQuery query;
  final PrayerDashboard dashboard;

  @override
  State<_PrayerContent> createState() => _PrayerContentState();
}

class _PrayerContentState extends State<_PrayerContent> {
  late final ValueNotifier<Duration> _remaining = ValueNotifier(
    _times.remainingAt(DateTime.now()),
  );
  Timer? _timer;

  PrayerTimes get _times => widget.dashboard.prayerTimes;

  @override
  void initState() {
    super.initState();
    _startTicker();
  }

  @override
  void didUpdateWidget(_PrayerContent old) {
    super.didUpdateWidget(old);
    if (old.dashboard.prayerTimes != _times) {
      _remaining.value = _times.remainingAt(DateTime.now());
      _startTicker();
    }
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = null;
    if (!_times.hasStatus || _remaining.value == Duration.zero) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      final left = _times.remainingAt(DateTime.now());
      _remaining.value = left;
      if (left == Duration.zero) t.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _remaining.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dashboard;
    final selectors = _Selectors(query: widget.query);
    final hero = _NextPrayerHero(dashboard: d, remaining: _remaining);
    final schedule = _Schedule(times: _times, remaining: _remaining);
    final extras = [
      if (AzanService.isSupported && sl.isRegistered<AzanService>())
        AzanCard(service: sl<AzanService>(), query: widget.query),
      _QiblaCard(qibla: d.qibla),
      _MoonCard(moon: d.moon),
      _RamadanLink(query: widget.query),
    ];
    return LayoutBuilder(
      builder: (context, c) {
        if (c.maxWidth >= 720) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      selectors,
                      const SizedBox(height: 12),
                      hero,
                      const SizedBox(height: 16),
                      ...extras,
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(child: schedule),
              ],
            ),
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 120),
          children: [
            selectors,
            const SizedBox(height: 12),
            hero,
            const SizedBox(height: 16),
            schedule,
            ...extras,
          ],
        );
      },
    );
  }
}

/// `in 2h 05m 09s` / `now`.
String _countdownLabel(Duration d) =>
    d.inSeconds <= 0 ? 'now' : 'in ${PrayerTimes.formatCountdown(d)}';

final _timePattern = RegExp(
  r'(\d{1,2}):(\d{2})(?:\s*(AM|PM))?',
  caseSensitive: false,
);

/// Converts 24-hour (or 12-hour) strings like `18:45` or `05:12` to `6:45 PM`.
String _format12Hour(String raw) {
  final m = _timePattern.firstMatch(raw.trim());
  if (m == null) return raw;
  final hour = int.parse(m.group(1)!);
  final minute = m.group(2)!;
  final existingPeriod = m.group(3)?.toUpperCase();
  if (existingPeriod != null) {
    final displayHour = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);
    return '$displayHour:$minute $existingPeriod';
  }
  final period = hour >= 12 ? 'PM' : 'AM';
  final displayHour = hour % 12 == 0 ? 12 : hour % 12;
  return '$displayHour:$minute $period';
}

class _Selectors extends StatelessWidget {
  const _Selectors({required this.query});
  final PrayerQuery query;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PrayerCubit>();
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        _Drop<PrayerLocation>(
          value: query.location,
          items: prayerLocations,
          label: (c) => c.name,
          onChanged: cubit.selectLocation,
        ),
        _Drop<String>(
          value: query.method,
          items: prayerCalcMethods,
          label: (c) => c,
          onChanged: cubit.selectMethod,
        ),
        _Drop<String>(
          value: query.madhab,
          items: prayerMadhabs,
          label: (c) => c,
          onChanged: cubit.selectMadhab,
        ),
      ],
    );
  }
}

class _NextPrayerHero extends StatelessWidget {
  const _NextPrayerHero({required this.dashboard, required this.remaining});

  final PrayerDashboard dashboard;
  final ValueNotifier<Duration> remaining;

  @override
  Widget build(BuildContext context) {
    final t = dashboard.prayerTimes;
    final hasStatus = t.hasStatus;
    final nextTime = t.times[t.nextPrayer];
    return RepaintBoundary(
      child: HeroCard(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 26),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            children: [
              Text(
                hasStatus ? 'NEXT PRAYER' : 'TODAY',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 13,
                  letterSpacing: 1.6,
                ),
              ),
              if (hasStatus) ...[
                const SizedBox(height: 6),
                Text(
                  PrayerTimes.displayName(t.nextPrayer),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                ValueListenableBuilder<Duration>(
                  valueListenable: remaining,
                  builder: (_, left, _) => Text(
                    '${_countdownLabel(left)}'
                    '${nextTime != null ? ' · ${_format12Hour(nextTime)}' : ''}',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Text(
                dashboard.hijriFormatted,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppColors.softGold,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                dashboard.gregorianFormatted,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.8),
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Schedule extends StatelessWidget {
  const _Schedule({required this.times, required this.remaining});

  final PrayerTimes times;
  final ValueNotifier<Duration> remaining;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final k in PrayerTimes.order)
          _PrayerRow(
            prayerKey: k,
            time: times.times[k] ?? '--',
            isNext: k == times.nextPrayer && times.hasStatus,
            highlight: k == times.nextPrayer,
            remaining: remaining,
          ),
      ],
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.prayerKey,
    required this.time,
    required this.isNext,
    required this.highlight,
    required this.remaining,
  });

  final String prayerKey;
  final String time;
  final bool isNext;
  final bool highlight;
  final ValueNotifier<Duration> remaining;

  static IconData _icon(String k) => switch (k) {
    'fajr' || 'isha' => Icons.nightlight_round,
    'sunrise' => Icons.wb_twilight_rounded,
    'dhuhr' => Icons.wb_sunny_rounded,
    'asr' => Icons.wb_cloudy_rounded,
    'maghrib' => Icons.brightness_4_rounded,
    _ => Icons.access_time_rounded,
  };

  @override
  Widget build(BuildContext context) {
    return ToolCard(
      highlight: highlight,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          highlight
              ? GradientIcon(_icon(prayerKey), size: 44)
              : Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDarkCtx(context)
                        ? AppColors.glass
                        : AppColors.mintSoft,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(
                    _icon(prayerKey),
                    color: AppColors.green,
                    size: 22,
                  ),
                ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  PrayerTimes.displayName(prayerKey),
                  style: AppTextStyles.headingSmall(context),
                ),
                if (isNext)
                  ValueListenableBuilder<Duration>(
                    valueListenable: remaining,
                    builder: (_, left, _) => Text(
                      'Next · ${_countdownLabel(left)}',
                      style: const TextStyle(
                        color: AppColors.gold,
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Text(
            _format12Hour(time),
            style: AppTextStyles.headingMedium(context),
          ),
        ],
      ),
    );
  }
}

class _QiblaCard extends StatelessWidget {
  const _QiblaCard({required this.qibla});
  final QiblaInfo qibla;

  @override
  Widget build(BuildContext context) {
    return ToolCard(
      child: Row(
        children: [
          SizedBox(
            width: 84,
            height: 84,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.mint, width: 4),
                  ),
                ),
                Transform.rotate(
                  angle: qibla.direction.toDouble() * math.pi / 180,
                  child: const Icon(
                    Icons.navigation_rounded,
                    size: 54,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Qibla ${qibla.direction}° (${qibla.compassBearing})',
                  style: AppTextStyles.headingSmall(context),
                ),
                Text(
                  '${qibla.distanceKm} km to the Kaaba\n'
                  'Measured from true north.',
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
        ],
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

class _RamadanLink extends StatelessWidget {
  const _RamadanLink({required this.query});
  final PrayerQuery query;

  @override
  Widget build(BuildContext context) {
    return ToolCard(
      onTap: () => context.push(RouteNames.ramadan, extra: query),
      child: Row(
        children: [
          const GradientIcon(Icons.nights_stay_rounded, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Ramadan timetable (Suhoor & Iftar)',
              style: AppTextStyles.headingSmall(context),
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}

class _Drop<T> extends StatelessWidget {
  const _Drop({
    required this.value,
    required this.items,
    required this.label,
    required this.onChanged,
  });
  final T value;
  final List<T> items;
  final String Function(T) label;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      decoration: BoxDecoration(
        color: isDarkCtx(context) ? AppColors.glass : AppColors.paper,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(
          color: isDarkCtx(context)
              ? AppColors.darkBorder
              : AppColors.lightBorder,
        ),
      ),
      child: DropdownButton<T>(
        value: value,
        underline: const SizedBox.shrink(),
        isDense: true,
        borderRadius: BorderRadius.circular(16),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.green,
        ),
        items: [
          for (final i in items)
            DropdownMenuItem(value: i, child: Text(label(i))),
        ],
        onChanged: (v) => v == null ? null : onChanged(v),
      ),
    );
  }
}
