import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/shared/widgets/app_search_field.dart';
import '../../../../core/shared/widgets/choice_chip_row.dart';
import '../../../../core/shared/widgets/empty_state_widget.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../../../core/shared/widgets/surah_tile.dart';
import '../../../audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../../../audio_player/presentation/pages/audio_player_page.dart';
import '../../../downloads/presentation/bloc/downloads/downloads_bloc.dart';
import '../../domain/entities/surah_entity.dart';
import '../bloc/quran_library/quran_library_bloc.dart';

class QuranLibraryPage extends StatefulWidget {
  const QuranLibraryPage({super.key});

  @override
  State<QuranLibraryPage> createState() => _QuranLibraryPageState();
}

class _QuranLibraryPageState extends State<QuranLibraryPage> {
  final ValueNotifier<bool> _showSearch = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    // Seed the "Downloaded" filter from the downloads feature.
    context.read<QuranLibraryBloc>().add(
      SyncDownloadedSurahsEvent(
        context.read<DownloadsBloc>().state.downloadedSurahIds,
      ),
    );
  }

  @override
  void dispose() {
    _showSearch.dispose();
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
          bottom: false,
          child: ResponsiveCenter(
            child: BlocListener<DownloadsBloc, DownloadsState>(
              listenWhen: (p, c) =>
                  p.downloadedSurahIds != c.downloadedSurahIds,
              listener: (context, s) => context.read<QuranLibraryBloc>().add(
                SyncDownloadedSurahsEvent(s.downloadedSurahIds),
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                    child: Row(
                      children: [
                        const Expanded(child: _GradientTitle('Quran')),
                        _CircleButton(
                          icon: Icons.search_rounded,
                          onTap: () => context.push(RouteNames.search),
                        ),
                        const SizedBox(width: 12),
                        _CircleButton(
                          icon: Icons.tune_rounded,
                          onTap: () => _showSearch.value = !_showSearch.value,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: CustomScrollView(
                      slivers: [
                        const SliverPadding(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          sliver: SliverToBoxAdapter(child: _FilterChips()),
                        ),
                        SliverToBoxAdapter(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _showSearch,
                            builder: (_, show, _) => show
                                ? const Padding(
                                    padding: EdgeInsets.fromLTRB(20, 28, 20, 0),
                                    child: _SurahSearch(),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ),
                        const SliverPadding(
                          padding: EdgeInsets.fromLTRB(20, 14, 20, 120),
                          sliver: _SurahSliver(),
                        ),
                      ],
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

class _FilterChips extends StatelessWidget {
  const _FilterChips();

  static String _label(SurahFilter f) => switch (f) {
    SurahFilter.all => 'All',
    SurahFilter.makki => 'Meccan',
    SurahFilter.madani => 'Medinan',
    SurahFilter.recent => 'Recent',
    SurahFilter.favorites => 'Favorites',
    SurahFilter.downloaded => 'Downloaded',
  };

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranLibraryBloc, QuranLibraryState>(
      buildWhen: (p, c) =>
          p.activeFilter != c.activeFilter || p.allSurahs != c.allSurahs,
      builder: (context, state) => ChoiceChipRow<SurahFilter>(
        values: SurahFilter.values,
        selected: state.activeFilter,
        labelOf: (f) => switch (f) {
          SurahFilter.all => 'All ${state.allSurahs.length}',
          SurahFilter.makki => 'Meccan ${state.makkiCount}',
          SurahFilter.madani => 'Medinan ${state.madaniCount}',
          _ => _label(f),
        },
        onSelected: (f) =>
            context.read<QuranLibraryBloc>().add(FilterSurahsEvent(f)),
      ),
    );
  }
}

class _SurahSearch extends StatelessWidget {
  const _SurahSearch();

  @override
  Widget build(BuildContext context) => AppSearchField(
    hint: 'Search Surah...',
    onChanged: (q) =>
        context.read<QuranLibraryBloc>().add(SearchSurahsEvent(q)),
  );
}

/// The surah list: one column on phones/tablets, two on wide windows (a tile
/// needs roughly 480 dp to lay out comfortably).
class _SurahSliver extends StatelessWidget {
  const _SurahSliver();

  static const _minColumnWidth = 480.0;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuranLibraryBloc, QuranLibraryState>(
      buildWhen: (p, c) =>
          p.isLoading != c.isLoading || p.filteredSurahs != c.filteredSurahs,
      builder: (context, state) {
        if (state.isLoading) {
          return const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        final surahs = state.filteredSurahs;
        if (surahs.isEmpty) {
          return const SliverToBoxAdapter(
            child: EmptyStateWidget(
              icon: Icons.menu_book_rounded,
              title: 'No Surahs found',
              subtitle: 'Try a different search or filter.',
            ),
          );
        }
        return SliverLayoutBuilder(
          builder: (context, constraints) {
            final columns = (constraints.crossAxisExtent / _minColumnWidth)
                .floor()
                .clamp(1, 3);
            if (columns == 1) {
              return SliverList.builder(
                addRepaintBoundaries: false,
                itemCount: surahs.length,
                itemBuilder: (context, i) =>
                    _SurahRow(key: ValueKey(surahs[i].id), surah: surahs[i]),
              );
            }
            return SliverGrid.builder(
              addRepaintBoundaries: false,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: 14,
                mainAxisExtent: 128,
              ),
              itemCount: surahs.length,
              itemBuilder: (context, i) =>
                  _SurahRow(key: ValueKey(surahs[i].id), surah: surahs[i]),
            );
          },
        );
      },
    );
  }
}

/// Rebuilds only when this surah's favourite/downloaded flag changes.
class _SurahRow extends StatelessWidget {
  const _SurahRow({super.key, required this.surah});
  final SurahEntity surah;

  @override
  Widget build(BuildContext context) {
    final s = surah;
    final isFavorite = context.select<QuranLibraryBloc, bool>(
      (b) => b.state.favoriteSurahIds.contains(s.id),
    );
    final isDownloaded = context.select<QuranLibraryBloc, bool>(
      (b) => b.state.downloadedSurahIds.contains(s.id),
    );
    return SurahTile(
      number: s.id,
      arabicName: s.nameArabic,
      englishName: s.nameEnglish,
      banglaName: s.nameBangla,
      revelationType: s.revelationLabel,
      ayatCount: s.totalAyat,
      isFavorite: isFavorite,
      isDownloaded: isDownloaded,
      onDownload: () {
        final r = context.read<AudioPlayerBloc>().state.selectedReciter;
        if (r == null || isDownloaded) return;
        context.read<DownloadsBloc>().add(StartDownloadEvent(s, r));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Downloading ${s.nameEnglish}…')),
        );
      },
      onTap: () {
        context.read<QuranLibraryBloc>().add(MarkSurahRecentEvent(s.id));
        context.push(RouteNames.surah(s.id), extra: s);
      },
      onPlay: () {
        context.read<AudioPlayerBloc>().add(PlaySurahEvent(s));
        openAudioPlayer(context);
      },
      onFavorite: () =>
          context.read<QuranLibraryBloc>().add(ToggleFavoriteSurahEvent(s.id)),
    );
  }
}

class _GradientTitle extends StatelessWidget {
  const _GradientTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      shaderCallback: (r) => const LinearGradient(
        colors: [AppColors.primaryDark, AppColors.greenBright],
      ).createShader(r),
      blendMode: BlendMode.srcIn,
      child: Text(
        text,
        style: GoogleFonts.plusJakartaSans(
          fontSize: 38,
          fontWeight: FontWeight.w800,
          letterSpacing: -1,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.glass : AppColors.paper,
      shape: CircleBorder(
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
        ),
      ),
      elevation: isDark ? 0 : 2,
      shadowColor: AppColors.primary.withValues(alpha: 0.18),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(
            icon,
            size: 22,
            color: isDark ? Colors.white : AppColors.primaryDark,
          ),
        ),
      ),
    );
  }
}
