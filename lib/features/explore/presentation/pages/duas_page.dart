import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../domain/entities/dua_entity.dart';
import '../bloc/dua_cubit.dart';
import '../bloc/islamic_content_status.dart';
import '../widgets/content_state_views.dart';
import '../widgets/islamic_search_field.dart';
import 'explore_common.dart';

/// Expects a [DuaCubit] above it (provided by the router).
class DuasPage extends StatefulWidget {
  const DuasPage({super.key});

  @override
  State<DuasPage> createState() => _DuasPageState();
}

class _DuasPageState extends State<DuasPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DuaCubit>();
    return ToolScaffold(
      title: 'Duas & Adhkar',
      body: ResponsiveCenter(
        maxWidth: AppDimensions.readingMaxWidth,
        child: Column(
          children: [
            IslamicSearchField(
              controller: _controller,
              hint: 'Search duas',
              onChanged: cubit.queryChanged,
              onSubmitted: cubit.submitQuery,
            ),
            _CategoryChips(onCategorySelected: _controller.clear),
            const Expanded(child: _DuaList()),
          ],
        ),
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.onCategorySelected});

  final VoidCallback onCategorySelected;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<DuaCubit>();
    return SizedBox(
      height: kChipRowHeight,
      child: BlocBuilder<DuaCubit, DuaState>(
        buildWhen: (p, c) =>
            p.categories != c.categories ||
            p.category != c.category ||
            p.query != c.query,
        builder: (context, state) => ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: state.categories.length + 1,
          itemBuilder: (context, i) {
            final c = i == 0 ? null : state.categories[i - 1];
            return Padding(
              key: ValueKey(c?.id ?? 'random'),
              padding: const EdgeInsets.only(right: 8),
              child: PillChip(
                label: c == null ? 'Random' : '${c.name} (${c.count})',
                selected: state.category == c?.id && state.query.isEmpty,
                onTap: () {
                  onCategorySelected();
                  cubit.selectCategory(c?.id);
                },
              ),
            );
          },
        ),
      ),
    );
  }
}

class _DuaList extends StatelessWidget {
  const _DuaList();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DuaCubit, DuaState>(
      buildWhen: (p, c) =>
          p.status != c.status || p.items != c.items || p.error != c.error,
      builder: (context, state) {
        switch (state.status) {
          case ContentStatus.loading:
            return const ContentLoading();
          case ContentStatus.error:
            return ContentError(
              message: state.error,
              onRetry: context.read<DuaCubit>().retry,
            );
          case ContentStatus.empty:
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
              children: const [Center(child: Text('No duas found.'))],
            );
          case ContentStatus.success:
            return ListView.builder(
              addRepaintBoundaries: false,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 120),
              itemCount: state.items.length,
              itemBuilder: (context, i) => RepaintBoundary(
                key: ValueKey('${state.items[i].title}#$i'),
                child: _DuaCard(state.items[i]),
              ),
            );
        }
      },
    );
  }
}

class _DuaCard extends StatelessWidget {
  const _DuaCard(this.d);
  final Dua d;

  @override
  Widget build(BuildContext context) {
    return ToolCard(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(d.title, style: AppTextStyles.headingSmall(context)),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: Text(
              d.arabic,
              textDirection: TextDirection.rtl,
              style: arabicStyle(context, size: 22),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            d.transliteration,
            style: AppTextStyles.body(context)
                .copyWith(fontStyle: FontStyle.italic, color: AppColors.green),
          ),
          const SizedBox(height: 6),
          Text(d.translation, style: AppTextStyles.body(context)),
          if (d.source != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                'Source: ${d.source}',
                style: AppTextStyles.caption(context),
              ),
            ),
        ],
      ),
    );
  }
}
