import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/app_card.dart';
import '../../../../core/shared/widgets/app_search_field.dart';
import '../../../../core/shared/widgets/app_shimmer.dart';
import '../../../../core/shared/widgets/empty_state_widget.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../../audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../../../audio_player/presentation/widgets/mini_player_host.dart';
import '../../../quran/domain/entities/ayat_entity.dart';
import '../../../quran/presentation/bloc/surah_lookup.dart';
import '../bloc/search/search_bloc.dart';
import '../../../../core/constants/app_icons.dart';

/// Needs a [SearchBloc] above it (provided by the route).
class SearchPage extends StatelessWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        gradient: isDark ? AppGradients.night : AppGradients.scaffold,
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: ResponsiveCenter(
            maxWidth: AppDimensions.readingMaxWidth,
            child: Column(
              children: [
                const _SearchHeader(),
                const Expanded(child: _SearchResults()),
                const MiniPlayerHost(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SearchHeader extends StatelessWidget {
  const _SearchHeader();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
      child: Row(
        children: [
          Material(
            color: isDark ? AppColors.glass : Colors.white,
            shape: const CircleBorder(),
            elevation: isDark ? 0 : 1,
            shadowColor: AppColors.primary.withValues(alpha: 0.2),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).maybePop(),
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(
                  Icons.arrow_back_rounded,
                  size: 22,
                  color: isDark ? Colors.white : AppColors.primaryDark,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AppSearchField(
              autofocus: true,
              hint: 'Arabic, English, Bangla, keyword or 2:255',
              onChanged: (q) =>
                  context.read<SearchBloc>().add(ExecuteSearchEvent(q)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  const _SearchResults();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SearchBloc, SearchState>(
      builder: (context, state) {
        if (state.isLoading) {
          return const ShimmerListSkeleton(itemCount: 6);
        }
        if (state.query.trim().isEmpty) {
          return const EmptyStateWidget(
            icon: AppIcons.search,
            title: 'Search the Quran',
            subtitle: 'Find Ayat by text, translation or reference.',
          );
        }
        if (state.error != null) {
          return EmptyStateWidget(
            icon: Icons.cloud_off_rounded,
            title: 'Search failed',
            subtitle: state.error!,
          );
        }
        if (state.results.isEmpty) {
          return const EmptyStateWidget(
            icon: Icons.search_off_rounded,
            title: 'No results',
            subtitle: 'Try another keyword.',
          );
        }
        final results = state.results;
        return ListView.builder(
          addRepaintBoundaries: false,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          itemCount: results.length + 1,
          itemBuilder: (context, i) {
            if (i == 0) {
              return _ResultsCount(count: results.length, query: state.query);
            }
            final a = results[i - 1];
            return Padding(
              key: ValueKey(a.id),
              padding: const EdgeInsets.only(bottom: 14),
              child: RepaintBoundary(
                child: _ResultCard(ayat: a, query: state.query),
              ),
            );
          },
        );
      },
    );
  }
}

class _ResultsCount extends StatelessWidget {
  const _ResultsCount({required this.count, required this.query});
  final int count;
  final String query;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4, bottom: 14),
      child: Text.rich(
        TextSpan(
          text: '$count',
          style: AppTextStyles.headingSmall(context),
          children: [
            TextSpan(
              text: ' results for \u201c$query\u201d',
              style: AppTextStyles.body(context),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.ayat, required this.query});
  final AyatEntity ayat;
  final String query;

  @override
  Widget build(BuildContext context) {
    final surah = context.surahById(ayat.surahId);
    if (surah == null) return const SizedBox.shrink();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(20, 16, 12, 18),
      onTap: () => context.push(RouteNames.surah(surah.id), extra: surah),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  gradient: AppGradients.brand,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${surah.nameEnglish} ${surah.id}:${ayat.ayatNumber}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                icon: const Icon(
                  Icons.play_arrow_rounded,
                  color: AppColors.muted,
                  size: 28,
                ),
                onPressed: () => context.read<AudioPlayerBloc>().add(
                  PlayAyatEvent(surah, ayat.ayatNumber),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: SizedBox(
              width: double.infinity,
              child: Text(
                ayat.arabicText,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.arabicQuran(
                  fontSize: 22,
                  color: isDark
                      ? AppColors.softGold
                      : Theme.of(context).colorScheme.onSurface,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: _Highlighted(text: ayat.englishTranslation, query: query),
          ),
        ],
      ),
    );
  }
}

/// Translation text with the query highlighted.
class _Highlighted extends StatelessWidget {
  const _Highlighted({required this.text, required this.query});
  final String text;
  final String query;

  @override
  Widget build(BuildContext context) {
    final style = AppTextStyles.body(context).copyWith(fontSize: 15);
    final q = query.trim().toLowerCase();
    if (q.isEmpty) {
      return Text(
        text,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: style,
      );
    }
    final lower = text.toLowerCase();
    final spans = <InlineSpan>[];
    var i = 0;
    while (true) {
      final j = lower.indexOf(q, i);
      if (j < 0) {
        spans.add(TextSpan(text: text.substring(i)));
        break;
      }
      if (j > i) spans.add(TextSpan(text: text.substring(i, j)));
      spans.add(
        TextSpan(
          text: text.substring(j, j + q.length),
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.darkText,
            backgroundColor: AppColors.softGold.withValues(alpha: 0.7),
          ),
        ),
      );
      i = j + q.length;
    }
    return Text.rich(
      TextSpan(style: style, children: spans),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
    );
  }
}
