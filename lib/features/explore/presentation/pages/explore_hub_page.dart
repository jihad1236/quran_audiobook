import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:quran_audiobook/core/constants/app_backgrounds.dart';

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
    'Prayer Times',
    'Schedule & azan alarm',
    RouteNames.prayer,
  ),
  _Tool(
    Icons.nights_stay_rounded,
    'Ramadan',
    'Calendar, Suhoor & Iftar',
    RouteNames.ramadan,
  ),
  _Tool(
    Icons.explore_rounded,
    'Qibla',
    'Direction to the Kaaba',
    RouteNames.qibla,
  ),
  _Tool(
    Icons.brightness_3_rounded,
    'Moon & Events',
    'Hijri date, moon phase',
    RouteNames.moon,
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
      body: DecoratedBox(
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
                          sectionTitle(context, 'Islamic Tools'),
                        ],
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                    sliver: SliverGrid.builder(
                      addRepaintBoundaries: false,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: columnsFor(constraints.maxWidth),
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 1.02,
                      ),
                      itemCount: _tools.length,
                      itemBuilder: (_, i) =>
                          RepaintBoundary(child: _ToolTile(tool: _tools[i])),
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
        style: AppTextStyles.headingLarge(context).copyWith(
          fontSize: 32,
          fontWeight: FontWeight.w800,
          letterSpacing: -0.6,
        ),
      ),
      const SizedBox(height: 4),
      Text(
        'Islamic tools & daily spiritual essentials',
        style: AppTextStyles.body(context).copyWith(
          color: isDarkCtx(context) ? Colors.white70 : AppColors.slate,
        ),
      ),
    ],
  );
}

class _ToolTile extends StatelessWidget {
  const _ToolTile({required this.tool});
  final _Tool tool;

  static final _radius = BorderRadius.circular(24);
  static final _shadow = [
    BoxShadow(
      color: AppColors.primaryDark.withValues(alpha: 0.18),
      blurRadius: 16,
      offset: const Offset(0, 6),
    ),
  ];
  static const _iconBg = BoxDecoration(
    shape: BoxShape.circle,
    color: Color(0x2EFFFFFF),
    border: Border.fromBorderSide(BorderSide(color: Color(0x45E8CF98))),
  );
  static const _arrowBg = BoxDecoration(
    shape: BoxShape.circle,
    color: Color(0x24FFFFFF),
  );

  @override
  Widget build(BuildContext context) {
    final isDark = isDarkCtx(context);
    return Container(
      decoration: BoxDecoration(
        image: DecorationImage(
          image: AssetImage(AppBackgrounds.playerMandalaPath),
          fit: BoxFit.cover,
        ),
        borderRadius: _radius,
        border: Border.all(
          color: AppColors.softGold.withValues(alpha: isDark ? 0.25 : 0.30),
        ),
        boxShadow: isDark ? null : _shadow,
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: _radius,
          onTap: () => context.push(tool.route),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: _iconBg,
                      child: Icon(
                        tool.icon,
                        size: 21,
                        color: AppColors.softGold,
                      ),
                    ),
                    Container(
                      width: 28,
                      height: 28,
                      decoration: _arrowBg,
                      child: const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 13,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tool.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      tool.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        height: 1.3,
                        color: Color(0xD4E3F7ED),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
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
                const Expanded(
                  child: Text(
                    'AYAH OF THE MOMENT',
                    style: TextStyle(
                      color: AppColors.softGold,
                      fontSize: 11.5,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => context.read<RandomAyahCubit>().refresh(),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.glass,
                      border: Border.all(
                        color: AppColors.softGold.withValues(alpha: 0.35),
                      ),
                    ),
                    child: const Icon(
                      Icons.refresh_rounded,
                      color: Colors.white,
                      size: 19,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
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
          const SizedBox(height: 6),
          Text(
            a.translation,
            style: AppTextStyles.body(context).copyWith(color: Colors.white),
          ),
          const SizedBox(height: 8),
          Text(
            '${a.surahName} • ${a.verseKey}',
            style: const TextStyle(
              color: AppColors.softGold,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
