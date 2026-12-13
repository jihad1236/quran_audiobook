import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../domain/entities/asma_name_entity.dart';
import '../bloc/asma_cubit.dart';
import '../bloc/islamic_content_status.dart';
import '../widgets/content_state_views.dart';
import '../widgets/islamic_search_field.dart';
import 'explore_common.dart';

/// 99 Names of Allah (list, search, daily names). Expects an [AsmaCubit]
/// above it (provided by the router).
class NamesPage extends StatefulWidget {
  const NamesPage({super.key});

  @override
  State<NamesPage> createState() => _NamesPageState();
}

class _NamesPageState extends State<NamesPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AsmaCubit>();
    return ToolScaffold(
      title: '99 Names of Allah',
      body: ResponsiveCenter(
        child: Column(
          children: [
            IslamicSearchField(
              controller: _controller,
              hint: 'Search names (e.g. mercy)',
              onChanged: cubit.queryChanged,
              onSubmitted: cubit.submitQuery,
            ),
            _ModeChips(onModeSelected: _controller.clear),
            const Expanded(child: _NamesBody()),
          ],
        ),
      ),
    );
  }
}

class _ModeChips extends StatelessWidget {
  const _ModeChips({required this.onModeSelected});

  final VoidCallback onModeSelected;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AsmaCubit>();
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: BlocBuilder<AsmaCubit, AsmaState>(
        buildWhen: (p, c) => p.isAll != c.isAll || p.today != c.today,
        builder: (context, state) => Row(
          children: [
            PillChip(
              label: 'All 99',
              selected: state.isAll,
              onTap: () {
                onModeSelected();
                cubit.showAll();
              },
            ),
            const SizedBox(width: 8),
            PillChip(
              label: "Today's names",
              selected: state.today,
              onTap: () {
                onModeSelected();
                cubit.showToday();
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 3 columns on phones (unchanged), more on wide windows.
int _columnsFor(double width) => width < 600 ? 3 : (width < 900 ? 4 : 5);

class _NamesBody extends StatelessWidget {
  const _NamesBody();

  @override
  Widget build(BuildContext context) {
    final columns = _columnsFor(MediaQuery.sizeOf(context).width);
    return BlocBuilder<AsmaCubit, AsmaState>(
      buildWhen: (p, c) =>
          p.status != c.status || p.names != c.names || p.error != c.error,
      builder: (context, state) {
        switch (state.status) {
          case ContentStatus.loading:
            return const ContentLoading();
          case ContentStatus.error:
            return ContentError(
              message: state.error,
              onRetry: context.read<AsmaCubit>().retry,
            );
          case ContentStatus.empty:
            return const Center(child: Text('No names found.'));
          case ContentStatus.success:
            final names = state.names;
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  sliver: SliverToBoxAdapter(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: _FeaturedName(names.first),
                      ),
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 16)),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
                  sliver: SliverGrid.builder(
                    addRepaintBoundaries: false,
                    itemCount: names.length - 1,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      childAspectRatio: 0.78,
                    ),
                    itemBuilder: (context, i) => RepaintBoundary(
                      key: ValueKey(names[i + 1].number),
                      child: _NameTile(names[i + 1]),
                    ),
                  ),
                ),
              ],
            );
        }
      },
    );
  }
}

class _FeaturedName extends StatelessWidget {
  const _FeaturedName(this.first);
  final AsmaName first;

  @override
  Widget build(BuildContext context) {
    final meaning = first.meaning ?? '';
    return HeroCard(
      child: SizedBox(
        width: double.infinity,
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.glass,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'NAME ${first.number} OF 99',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              first.arabic,
              textDirection: TextDirection.rtl,
              style: arabicStyle(
                context,
                size: 52,
              ).copyWith(color: AppColors.softGold),
            ),
            Text(
              first.transliteration,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              first.english ?? '',
              style: const TextStyle(color: Colors.white, fontSize: 16),
            ),
            if (meaning.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(
                meaning,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 14,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NameTile extends StatelessWidget {
  const _NameTile(this.n);
  final AsmaName n;

  @override
  Widget build(BuildContext context) {
    return ToolCard(
      margin: EdgeInsets.zero,
      radius: 20,
      padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              n.number,
              style: const TextStyle(
                color: AppColors.green,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                n.arabic,
                textDirection: TextDirection.rtl,
                style: arabicStyle(context, size: 24).copyWith(height: 1.5),
              ),
            ),
          ),
          Text(
            n.transliteration,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.headingSmall(context).copyWith(fontSize: 13),
          ),
          Text(
            n.english ?? n.meaning ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.caption(context).copyWith(fontSize: 11),
          ),
        ],
      ),
    );
  }
}
