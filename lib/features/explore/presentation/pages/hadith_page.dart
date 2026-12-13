import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../domain/entities/hadith_entity.dart';
import '../bloc/hadith_cubit.dart';
import '../bloc/islamic_content_status.dart';
import '../widgets/content_state_views.dart';
import '../widgets/islamic_search_field.dart';
import 'explore_common.dart';

/// Expects a [HadithCubit] above it (provided by the router).
class HadithPage extends StatefulWidget {
  const HadithPage({super.key});

  @override
  State<HadithPage> createState() => _HadithPageState();
}

class _HadithPageState extends State<HadithPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HadithCubit>();
    return ToolScaffold(
      title: 'Hadith',
      body: ResponsiveCenter(
        maxWidth: AppDimensions.readingMaxWidth,
        child: Column(
          children: [
            IslamicSearchField(
              controller: _controller,
              hint: 'Search hadith (e.g. mercy)',
              onChanged: cubit.queryChanged,
              onSubmitted: cubit.submitQuery,
            ),
            const _CollectionChips(),
            const Expanded(child: _HadithList()),
          ],
        ),
      ),
    );
  }
}

class _CollectionChips extends StatelessWidget {
  const _CollectionChips();

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HadithCubit>();
    return SizedBox(
      height: kChipRowHeight,
      child: BlocBuilder<HadithCubit, HadithState>(
        buildWhen: (p, c) =>
            p.collections != c.collections || p.collection != c.collection,
        builder: (context, state) => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: state.collections.length + 1,
          itemBuilder: (context, i) {
            final c = i == 0 ? null : state.collections[i - 1];
            return Padding(
              key: ValueKey(c?.key ?? 'random'),
              padding: const EdgeInsets.only(right: 8),
              child: PillChip(
                label: c == null ? 'Random' : c.name,
                selected: state.collection == c?.key,
                onTap: () => cubit.selectCollection(c?.key),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _HadithList extends StatelessWidget {
  const _HadithList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HadithCubit, HadithState>(
      buildWhen: (p, c) =>
          p.status != c.status ||
          p.items != c.items ||
          p.page != c.page ||
          p.query != c.query ||
          p.collection != c.collection,
      builder: (context, state) {
        switch (state.status) {
          case ContentStatus.loading:
            return const ContentLoading();
          case ContentStatus.error:
            return ContentError(
              message: state.error,
              onRetry: context.read<HadithCubit>().retry,
            );
          case ContentStatus.empty:
          case ContentStatus.success:
            final hasFooter = state.showPager || state.showAnother;
            final empty = state.items.isEmpty;
            final count =
                state.items.length + (empty ? 1 : 0) + (hasFooter ? 1 : 0);
            return ListView.builder(
              addRepaintBoundaries: false,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
              itemCount: count,
              itemBuilder: (context, i) {
                if (i < state.items.length) {
                  final h = state.items[i];
                  return RepaintBoundary(
                    key: ValueKey('${h.collectionName}#${h.number}#$i'),
                    child: _HadithCard(h),
                  );
                }
                if (empty && i == 0) {
                  return const Center(child: Text('No hadith found.'));
                }
                return _Footer(state: state);
              },
            );
        }
      },
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state});
  final HadithState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<HadithCubit>();
    if (state.showPager) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton.icon(
            onPressed: state.page > 1 ? cubit.previousPage : null,
            icon: const Icon(Icons.chevron_left_rounded),
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            label: const Text('Previous'),
          ),
          Text('Page ${state.page}'),
          TextButton.icon(
            onPressed: cubit.nextPage,
            icon: const Icon(Icons.chevron_right_rounded),
            style: TextButton.styleFrom(foregroundColor: AppColors.primary),
            label: const Text('Next'),
          ),
        ],
      );
    }
    return Center(
      child: FilledButton.icon(
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          shape: const StadiumBorder(),
        ),
        onPressed: cubit.another,
        icon: const Icon(Icons.shuffle_rounded),
        label: const Text('Another hadith'),
      ),
    );
  }
}

class _HadithCard extends StatelessWidget {
  const _HadithCard(this.h);
  final Hadith h;

  @override
  Widget build(BuildContext context) {
    final english = h.english;
    final arabic = h.arabic;
    final grade = h.grade;
    return ToolCard(
      radius: 26,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (grade != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    gradient: AppGradients.brand,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    grade,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              const Spacer(),
              Flexible(
                child: Text(
                  '${h.collectionName} • #${h.number}',
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.caption(context),
                ),
              ),
            ],
          ),
          if (arabic != null && arabic.isNotEmpty) ...[
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: Text(
                arabic,
                textDirection: TextDirection.rtl,
                maxLines: 6,
                overflow: TextOverflow.ellipsis,
                style: arabicStyle(context, size: 22),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Expanded(child: _goldLine(false)),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 10),
                    child: Icon(
                      Icons.auto_awesome_rounded,
                      size: 14,
                      color: AppColors.gold,
                    ),
                  ),
                  Expanded(child: _goldLine(true)),
                ],
              ),
            ),
          ],
          if (english != null && english.isNotEmpty)
            Text(english, style: AppTextStyles.body(context)),
        ],
      ),
    );
  }

  Widget _goldLine(bool reverse) => Container(
    height: 1,
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: reverse
            ? [AppColors.gold, AppColors.gold.withValues(alpha: 0)]
            : [AppColors.gold.withValues(alpha: 0), AppColors.gold],
      ),
    ),
  );
}
