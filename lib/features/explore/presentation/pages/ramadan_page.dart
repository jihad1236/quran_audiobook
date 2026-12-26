import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:printing/printing.dart';

import '../../../../app/di/injection_container.dart';
import '../../../../app/reminders/azan_service.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../domain/entities/prayer_query.dart';
import '../../domain/entities/ramadan_timetable.dart';
import '../bloc/ramadan/ramadan_cubit.dart';
import '../widgets/azan_card.dart';
import '../widgets/explore_status_views.dart';
import '../widgets/ramadan_pdf.dart';
import 'explore_common.dart';

/// Suhoor & Iftar timetable for the selected city. Needs a [RamadanCubit]
/// above it.
class RamadanPage extends StatefulWidget {
  const RamadanPage({super.key, required this.query});

  final PrayerQuery query;

  @override
  State<RamadanPage> createState() => _RamadanPageState();
}

class _RamadanPageState extends State<RamadanPage> {
  @override
  void initState() {
    super.initState();
    context.read<RamadanCubit>().load(widget.query);
  }

  @override
  Widget build(BuildContext context) {
    return ToolScaffold(
      title: 'Ramadan • ${widget.query.location.name}',
      body: ResponsiveCenter(
        maxWidth: AppDimensions.readingMaxWidth,
        child: BlocBuilder<RamadanCubit, RamadanState>(
          builder: (context, state) => switch (state.status) {
            RamadanStatus.initial ||
            RamadanStatus.loading => const ExploreLoadingView(),
            RamadanStatus.failure => ExploreErrorView(
              message:
                  state.errorMessage ??
                  'Something went wrong. Check your connection.',
              onRetry: () => context.read<RamadanCubit>().retry(),
            ),
            RamadanStatus.success => _Calendar(
              timetable: state.timetable!,
              query: widget.query,
            ),
          },
        ),
      ),
    );
  }
}

class _Calendar extends StatefulWidget {
  const _Calendar({required this.timetable, required this.query});

  final RamadanTimetable timetable;
  final PrayerQuery query;

  @override
  State<_Calendar> createState() => _CalendarState();
}

class _CalendarState extends State<_Calendar> {
  /// Today while Ramadan is running, else the first day.
  late int _selected = _todayIndex < 0 ? 0 : _todayIndex;

  int get _todayIndex {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return widget.timetable.days.indexWhere((d) => d.date == today);
  }

  AzanService? get _alarms =>
      AzanService.isSupported && sl.isRegistered<AzanService>()
      ? sl<AzanService>()
      : null;

  /// Opens the system print screen ("Save as PDF") or the share sheet.
  Future<void> _export({required bool share}) async {
    final t = widget.timetable;
    final name = 'ramadan-${t.hijriYear}-calendar.pdf';
    final messenger = ScaffoldMessenger.of(context);
    try {
      if (share) {
        await Printing.sharePdf(
          bytes: await ramadanPdf(t, widget.query),
          filename: name,
        );
      } else {
        await Printing.layoutPdf(
          name: name,
          onLayout: (_) => ramadanPdf(t, widget.query),
        );
        // Downloading the calendar also sets its Sehri and Iftar reminders.
        final alarms = _alarms;
        if (alarms != null) {
          await alarms.enableRamadan(widget.query);
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                alarms.problem ?? 'Sehri & Iftar reminders are on.',
              ),
            ),
          );
        }
      }
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not create the calendar file.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.timetable;
    if (t.days.isEmpty) return const SizedBox.shrink();
    final selected = t.days[_selected.clamp(0, t.days.length - 1)];
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
      children: [
        _Header(
          timetable: t,
          query: widget.query,
          day: t.days[_todayIndex < 0 ? 0 : _todayIndex],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _export(share: false),
                icon: const Icon(Icons.download_rounded),
                label: const Text('Download PDF'),
              ),
            ),
            const SizedBox(width: 10),
            OutlinedButton.icon(
              onPressed: () => _export(share: true),
              icon: const Icon(Icons.share_rounded),
              label: const Text('Share'),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (_alarms case final alarms?) ...[
          RamadanReminderCard(service: alarms, query: widget.query),
          const SizedBox(height: 14),
        ],
        _MonthGrid(
          days: t.days,
          selected: _selected,
          today: _todayIndex,
          onSelect: (i) => setState(() => _selected = i),
        ),
        _DayDetail(day: selected),
        const SizedBox(height: 14),
        // The whole month, folded away until asked for.
        ToolCard(
          padding: EdgeInsets.zero,
          margin: const EdgeInsets.only(bottom: 12),
          child: Material(
            type: MaterialType.transparency,
            child: ExpansionTile(
              title: Text(
                'Suhoor & Iftar',
                style: AppTextStyles.headingSmall(context),
              ),
              subtitle: Text(
                'All ${t.days.length} days',
                style: AppTextStyles.caption(context),
              ),
              shape: const Border(),
              collapsedShape: const Border(),
              childrenPadding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
              expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final (i, d) in t.days.indexed) ...[
                  if (d.third.isNotEmpty &&
                      (i == 0 || t.days[i - 1].third != d.third))
                    Padding(
                      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
                      child: Text(
                        d.third,
                        style: AppTextStyles.caption(context),
                      ),
                    ),
                  _DayRow(day: d, today: i == _todayIndex),
                ],
              ],
            ),
          ),
        ),
        Text(
          'Dates follow the Umm al-Qura calendar and may differ by a day or '
          'two from local moon sighting.',
          style: AppTextStyles.caption(context),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.timetable,
    required this.query,
    required this.day,
  });
  final RamadanTimetable timetable;
  final PrayerQuery query;

  /// Today while Ramadan is running, else the first day.
  final RamadanDay day;

  String? get _status {
    final start = DateTime.tryParse(timetable.start);
    final end = DateTime.tryParse(timetable.end);
    if (start == null || end == null) return null;
    final now = DateTime.now();
    final today = DateTime.utc(now.year, now.month, now.day);
    final until = DateTime.utc(
      start.year,
      start.month,
      start.day,
    ).difference(today).inDays;
    if (until > 1) return 'Starts in $until days';
    if (until == 1) return 'Starts tomorrow';
    if (today.isAfter(DateTime.utc(end.year, end.month, end.day))) {
      return 'Completed';
    }
    return 'Day ${1 - until} of ${timetable.totalDays}';
  }

  @override
  Widget build(BuildContext context) {
    final year = DateTime.tryParse(timetable.start)?.year;
    final cubit = context.read<RamadanCubit>();
    Widget arrow(IconData icon, int by, String tooltip) => IconButton(
      tooltip: tooltip,
      color: Colors.white,
      visualDensity: VisualDensity.compact,
      onPressed: year == null ? null : () => cubit.load(query, year: year + by),
      icon: Icon(icon, size: 20),
    );
    Widget time(String label, String value) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),
          Text(
            format12Hour(value),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
    return HeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Text(
                '\u0631\u0645\u0636\u0627\u0646',
                style: TextStyle(color: AppColors.softGold, fontSize: 28),
              ),
              const Spacer(),
              DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    arrow(Icons.chevron_left_rounded, -1, 'Previous year'),
                    Text(
                      '${year ?? ''}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    arrow(Icons.chevron_right_rounded, 1, 'Next year'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Ramadan ${timetable.hijriYear} AH',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '${shortDate(timetable.start)} – ${shortDate(timetable.end)} · '
            '${timetable.totalDays} days',
            style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
          ),
          if (_status case final status?) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(
                color: AppColors.softGold,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                status,
                style: const TextStyle(
                  color: AppColors.deepGreen,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 14),
            child: Divider(
              height: 1,
              color: Colors.white.withValues(alpha: 0.2),
            ),
          ),
          Row(
            children: [
              time('Suhoor ends · ${shortDate(day.date)}', day.suhoorEnds),
              time('Iftar · ${shortDate(day.date)}', day.iftar),
            ],
          ),
        ],
      ),
    );
  }
}

/// The month laid out by weekday; each cell shows the Ramadan day above the
/// Gregorian date.
class _MonthGrid extends StatelessWidget {
  const _MonthGrid({
    required this.days,
    required this.selected,
    required this.today,
    required this.onSelect,
  });

  final List<RamadanDay> days;
  final int selected;
  final int today;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final first = DateTime.tryParse(days.first.date);
    // Columns start on Sunday.
    final blanks = first == null ? 0 : first.weekday % 7;
    return ToolCard(
      padding: const EdgeInsets.all(8),
      child: GridView.count(
        crossAxisCount: 7,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        mainAxisSpacing: 4,
        crossAxisSpacing: 4,
        mainAxisExtent: 52,
        children: [
          for (final name in ['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat'])
            Center(child: Text(name, style: AppTextStyles.caption(context))),
          for (var i = 0; i < blanks; i++) const SizedBox.shrink(),
          for (final (i, d) in days.indexed)
            Material(
              color: i == selected ? AppColors.green : Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: i == today
                    ? const BorderSide(color: AppColors.gold, width: 2)
                    : BorderSide.none,
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(12),
                onTap: () => onSelect(i),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    children: [
                      Text(
                        '${d.day}',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          color: i == selected ? Colors.white : null,
                        ),
                      ),
                      Text(
                        shortDate(d.date),
                        style: TextStyle(
                          fontSize: 10,
                          color: i == selected ? Colors.white : AppColors.gold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _DayDetail extends StatelessWidget {
  const _DayDetail({required this.day});
  final RamadanDay day;

  @override
  Widget build(BuildContext context) {
    final times = [
      ('Suhoor ends', day.suhoorEnds, Icons.nightlight_round),
      ('Sunrise', day.sunrise, Icons.wb_twilight_rounded),
      ('Dhuhr', day.dhuhr, Icons.wb_sunny_rounded),
      ('Asr', day.asr, Icons.wb_cloudy_rounded),
      ('Iftar', day.iftar, Icons.restaurant_rounded),
      ('Isha', day.isha, Icons.dark_mode_rounded),
    ];
    Widget tile((String, String, IconData) t) {
      final (label, value, icon) = t;
      final strong = label == 'Iftar' || label == 'Suhoor ends';
      final color = strong ? Colors.white : null;
      return Expanded(
        child: Container(
          margin: const EdgeInsets.all(4),
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
          decoration: BoxDecoration(
            gradient: strong ? AppGradients.brand : null,
            color: strong ? null : AppColors.green.withValues(alpha: 0.07),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              Icon(icon, size: 18, color: color ?? AppColors.green),
              const SizedBox(height: 4),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  label,
                  style: AppTextStyles.caption(context).copyWith(color: color),
                ),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value.isEmpty ? '--' : format12Hour(value),
                  style: AppTextStyles.headingSmall(context)
                      .copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ToolCard(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  day.hijriDate.isEmpty ? 'Ramadan ${day.day}' : day.hijriDate,
                  style: AppTextStyles.headingSmall(context),
                ),
                Text(
                  '${weekdayName(day.date)}, ${shortDate(day.date)}',
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          Row(children: [for (final t in times.take(3)) tile(t)]),
          Row(children: [for (final t in times.skip(3)) tile(t)]),
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day, required this.today});
  final RamadanDay day;
  final bool today;

  @override
  Widget build(BuildContext context) {
    Widget time(String label, String value) => Expanded(
      child: Column(
        children: [
          Text(label, style: AppTextStyles.caption(context)),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              format12Hour(value),
              style: AppTextStyles.headingSmall(context),
            ),
          ),
        ],
      ),
    );
    return ToolCard(
      highlight: today,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Row(
        children: [
          CircleAvatar(
            radius: 17,
            backgroundColor: AppColors.mint,
            child: Text(
              '${day.day}',
              style: const TextStyle(
                color: AppColors.primaryDark,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 56,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(shortDate(day.date)),
                Text(
                  weekdayName(day.date),
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          time('Suhoor', day.suhoorEnds),
          time('Iftar', day.iftar),
        ],
      ),
    );
  }
}
