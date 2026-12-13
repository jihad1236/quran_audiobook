import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../app/router/app_router.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../core/shared/widgets/section_header.dart';
import '../widgets/continue_reading_card.dart';
import '../widgets/daily_activity_card.dart';
import '../widgets/daily_ayat_card.dart';
import '../widgets/featured_surahs_sliver.dart';
import '../widgets/home_greeting_header.dart';
import '../widgets/quick_actions_grid.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: Theme.of(context).brightness == Brightness.dark
              ? AppGradients.night
              : AppGradients.scaffold,
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final width = constraints.maxWidth;
              final wide = width >= Breakpoints.compact;
              final side = math.max(
                AppDimensions.pagePadding,
                (width - AppDimensions.contentMaxWidth) / 2 +
                    AppDimensions.pagePadding,
              );
              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(side, 12, side, 24),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate.fixed([
                        const HomeGreetingHeader(),
                        const SizedBox(height: 18),
                        _TopSection(wide: wide),
                        const SizedBox(height: 18),
                        const SectionHeader(title: 'Quick access'),
                        const SizedBox(height: 10),
                      ]),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.symmetric(horizontal: side),
                    sliver: QuickActionsGrid(wide: wide),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(side, 20, side, 0),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate.fixed([
                        _FeaturedHeader(),
                        const SizedBox(height: 8),
                      ]),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(side, 0, side, 24),
                    sliver: FeaturedSurahsSliver(wide: width >= 840),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _FeaturedHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) => SectionHeader(
    title: 'Featured Surahs',
    actionLabel: 'See all 114',
    onAction: () => context.goToTab(1),
  );
}

/// Continue card + activity + daily ayah: stacked on phones, two columns wide.
class _TopSection extends StatelessWidget {
  const _TopSection({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    if (!wide) {
      return const Column(
        children: [
          ContinueReadingCard(),
          SizedBox(height: 14),
          DailyActivityCard(),
          SizedBox(height: 16),
          DailyAyatCard(),
        ],
      );
    }
    return const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            children: [
              ContinueReadingCard(),
              SizedBox(height: 14),
              DailyActivityCard(),
            ],
          ),
        ),
        SizedBox(width: 16),
        Expanded(child: DailyAyatCard()),
      ],
    );
  }
}
