import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/shared/widgets/card_grid_sliver.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../domain/entities/memorization_entity.dart';
import '../bloc/memorization/memorization_bloc.dart';
import '../widgets/memorization_filter_pills.dart';
import '../widgets/memorization_header.dart';
import '../widgets/memorization_plan_card.dart';
import '../widgets/memorization_range_card.dart';
import '../widgets/memorization_stats_row.dart';

/// Memorization plan overview and per-range progress.
class MemorizationPage extends StatefulWidget {
  const MemorizationPage({super.key});

  @override
  State<MemorizationPage> createState() => _MemorizationPageState();
}

class _MemorizationPageState extends State<MemorizationPage> {
  final _filter = ValueNotifier<MemorizationStatus?>(null);

  @override
  void dispose() {
    _filter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isDark ? AppGradients.night : AppGradients.scaffold,
        ),
        child: SafeArea(
          child: ResponsiveCenter(
            child: LayoutBuilder(
              builder: (context, c) => CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        children: [
                          const MemorizationHeader(title: 'Memorization'),
                          const SizedBox(height: 20),
                          Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(
                                maxWidth: AppDimensions.readingMaxWidth,
                              ),
                              child: const Column(
                                children: [
                                  MemorizationPlanCard(),
                                  SizedBox(height: 16),
                                  MemorizationStatsRow(),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          MemorizationFilterPills(filter: _filter),
                          const SizedBox(height: 14),
                        ],
                      ),
                    ),
                  ),
                  _RangesSliver(
                    filter: _filter,
                    columns: cardColumnsForWidth(c.maxWidth),
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 44)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _RangesSliver extends StatelessWidget {
  const _RangesSliver({required this.filter, required this.columns});

  final ValueNotifier<MemorizationStatus?> filter;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final items = context.select<MemorizationBloc, List<MemorizationEntity>>(
      (b) => b.state.items,
    );
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      sliver: ValueListenableBuilder<MemorizationStatus?>(
        valueListenable: filter,
        builder: (context, f, _) {
          final visible = f == null
              ? items
              : items.where((m) => m.status == f).toList(growable: false);
          return CardGridSliver(
            itemCount: visible.length,
            columns: columns,
            itemBuilder: (context, i) => MemorizationRangeCard(
              key: ValueKey(visible[i].id),
              item: visible[i],
            ),
          );
        },
      ),
    );
  }
}
