import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../bloc/hub/random_ayah_cubit.dart';
import '../widgets/explore_status_views.dart';
import 'explore_common.dart';

class _Tool {
  const _Tool(this.icon, this.title, this.subtitle, this.route);
  final IconData icon;
  final String title;
  final String subtitle;
  final String route;
}

const _tools = <_Tool>[
  _Tool(
    Icons.access_time_filled_rounded,
    'Prayer & Qibla',
    'Times, Hijri, moon, Ramadan',
    RouteNames.prayer,
  ),
  _Tool(
    Icons.format_quote_rounded,
    'Hadith',
    '10 collections, search',
    RouteNames.hadith,
  ),
  _Tool(
    Icons.front_hand_rounded,
    'Duas & Adhkar',
    '27 categories',
    RouteNames.duas,
  ),
  _Tool(
    Icons.auto_awesome_rounded,
    '99 Names',
    'Asma ul Husna',
    RouteNames.names,
  ),
  _Tool(Icons.savings_rounded, 'Zakat', 'Nisab & calculator', RouteNames.zakat),
  _Tool(
    Icons.download_for_offline_rounded,
    'Downloads',
    'Offline audio',
    RouteNames.downloads,
  ),
];

/// Hub for every UmmahAPI feature beyond the core Quran reader. Needs a
/// [RandomAyahCubit] above it.
class ExploreHubPage extends StatelessWidget {
  const ExploreHubPage({super.key});

  static int columnsFor(double width) => width < Breakpoints.compact
      ? 2
      : width < Breakpoints.medium
      ? 3
      : 4;

  @override
  Widget build(BuildContext context) {
    final dark = isDarkCtx(context);
    final canPop = canGoBack(context);
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: dark ? AppGradients.night : AppGradients.scaffold,
        ),
        child: SafeArea(
          bottom: false,
          child: ResponsiveCenter(
            child: LayoutBuilder(
              builder: (context, constraints) => CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (canPop)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: RoundIconButton(
                                icon: Icons.arrow_back_rounded,
                                tooltip: 'Back',
                                onTap: () => context.pop(),
                              ),
                            ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(
                              0,
                              canPop ? 12 : 8,
                              0,
                              20,
                            ),
                            child: const _HubHeader(),
                          ),
                          const _RandomAyahCard(),
                          sectionTitle(context, 'Tools'),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    sliver: SliverGrid.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columnsFor(constraints.maxWidth),
                        mainAxisSpacing: 12,
                        crossAxisSpacing: 12,
                        childAspectRatio: 1.05,
                      ),
                      itemCount: _tools.length,
                      itemBuilder: (_, i) => _ToolTile(tool: _tools[i]),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HubHeader extends StatelessWidget {
  const _HubHeader();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Explore',
        style: AppTextStyles.headingLarge(context)
            .copyWith(fontSize: 32, fontWeight: FontWeight.w800),
      ),
      const SizedBox(height: 4),
      Text('Islamic tools for your day', style: AppTextStyles.body(context)),
    ],
  );
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({required this.tool});
  final _Tool tool;

  @override
  Widget build(BuildContext context) {
    return ToolCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(16),
      onTap: () => context.push(tool.route),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GradientIcon(tool.icon, size: 44),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(tool.title, style: AppTextStyles.headingSmall(context)),
              const SizedBox(height: 2),
              Text(
                tool.subtitle,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RandomAyahCard extends StatefulWidget {
  const _RandomAyahCard();

  @override
  State<_RandomAyahCard> createState() => _RandomAyahCardState();
}

class _RandomAyahCardState extends State<_RandomAyahCard> {
  @override
  void initState() {
    super.initState();
    context.read<RandomAyahCubit>().loadIfNeeded();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: HeroCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'AYAH OF THE MOMENT',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.75),
                      fontSize: 12,
                      letterSpacing: 1.4,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.read<RandomAyahCubit>().refresh(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.glass,
                    ),
                    child: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 200,
              child: BlocBuilder<RandomAyahCubit, RandomAyahState>(
                builder: (context, state) => switch (state.status) {
                  RandomAyahStatus.initial ||
                  RandomAyahStatus.loading => const ExploreLoadingView(),
                  RandomAyahStatus.failure => ExploreErrorView(
                    message:
                        state.errorMessage ??
                        'Something went wrong. Check your connection.',
                    onRetry: () => context.read<RandomAyahCubit>().refresh(),
                  ),
                  RandomAyahStatus.success => _AyahBody(state: state),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AyahBody extends StatelessWidget {
  const _AyahBody({required this.state});
  final RandomAyahState state;

  @override
  Widget build(BuildContext context) {
    final a = state.ayah!;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            a.arabic,
            textDirection: TextDirection.rtl,
            style: arabicStyle(
              context,
              size: 24,
            ).copyWith(color: AppColors.softGold),
          ),
          Text(
            a.translation,
            style: AppTextStyles.body(context).copyWith(color: Colors.white),
          ),
          const SizedBox(height: 6),
          Text(
            '${a.surahName} • ${a.verseKey}',
            style: const TextStyle(
              color: AppColors.softGold,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
