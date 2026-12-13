import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../domain/entities/prayer_query.dart';
import '../../domain/entities/ramadan_timetable.dart';
import '../bloc/ramadan/ramadan_cubit.dart';
import '../widgets/explore_status_views.dart';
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
            RamadanStatus.success => _Timetable(timetable: state.timetable!),
          },
        ),
      ),
    );
  }
}

class _Timetable extends StatelessWidget {
  const _Timetable({required this.timetable});
  final RamadanTimetable timetable;

  @override
  Widget build(BuildContext context) {
    final days = timetable.days;
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
      itemCount: days.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return ToolCard(
            child: Text(
              'Ramadan ${timetable.hijriYear} AH\n'
              '${timetable.start} → ${timetable.end} (${timetable.totalDays} days)',
              style: AppTextStyles.headingSmall(context),
            ),
          );
        }
        return _DayRow(day: days[i - 1]);
      },
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day});
  final RamadanDay day;

  @override
  Widget build(BuildContext context) {
    return ToolCard(
      margin: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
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
          Text(day.date),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Suhoor ${day.suhoorEnds}  Iftar ${day.iftar}',
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
