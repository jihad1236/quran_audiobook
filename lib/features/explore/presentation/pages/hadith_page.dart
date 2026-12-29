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
              hint: 'Search hadith or number (e.g. mercy)',
              onChanged: cubit.queryChanged,
              onSubmitted: cubit.submitQuery,
            ),
            const _CollectionChips(),
            const _ResultInfo(),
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

/// Collection details, or the number of search matches.
class _ResultInfo extends StatelessWidget {
  const _ResultInfo();

  @override
  Widget build(BuildContext context) => BlocBuilder<HadithCubit, HadithState>(
    builder: (context, state) {
      final c = state.selected;
      final text = state.query.isNotEmpty
          ? (state.status == ContentStatus.success
                ? '${state.total} ${state.total == 1 ? 'result' : 'results'}'
                : null)
          : c == null
          ? null
          : [
              ?c.author,
              ?c.reliability,
              if (c.totalHadiths != null) '${c.totalHadiths} hadiths',
            ].join(' • ');
      if (text == null || text.isEmpty) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
        child: Text(text, style: AppTextStyles.caption(context)),
      );
    },
  );
}

class _HadithList extends StatelessWidget {
  const _HadithList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HadithCubit, HadithState>(
      buildWhen: (p, c) =>
          p.status != c.status ||
          p.items != c.items ||
          p.hasNext != c.hasNext ||
          p.loadingMore != c.loadingMore ||
          p.loadMoreFailed != c.loadMoreFailed ||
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
            final hasFooter = state.hasNext || state.showAnother;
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
    if (state.hasNext) {
      if (state.loadMoreFailed) {
        return Center(
          child: TextButton.icon(
            onPressed: cubit.loadMore,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text("Couldn't load more. Retry"),
          ),
        );
      }
      // Being built means the end of the list is near.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) cubit.loadMore();
      });
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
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
    final bangla = h.bangla;
    final grade = h.grade;
    return ToolCard(
      radius: 26,
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (grade != null && grade.isNotEmpty && grade != '-')
                Flexible(
                  child: Container(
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
                ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${h.collectionName} • #${h.number}',
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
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

          if (bangla != null && bangla.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(bangla, style: AppTextStyles.bangla(context)),
            if (h.isMachineTranslated)
              Text(
                'Machine translation',
                style: AppTextStyles.caption(context),
              ),
          ],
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
