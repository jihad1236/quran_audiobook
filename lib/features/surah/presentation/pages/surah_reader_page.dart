import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_dimensions.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../core/shared/widgets/quran_ayat_card.dart';
import '../../../../core/shared/widgets/app_shimmer.dart';
import '../../../../core/shared/widgets/responsive_center.dart';
import '../../../audio_player/presentation/bloc/audio_player/audio_player_bloc.dart';
import '../../../audio_player/presentation/widgets/mini_player_host.dart';
import '../../../bookmarks/presentation/bloc/bookmarks/bookmarks_bloc.dart';
import '../../../goals/presentation/bloc/goals_cubit.dart';
import '../../../quran/domain/entities/ayat_entity.dart';
import '../../../quran/domain/entities/surah_entity.dart';
import '../../../quran/presentation/bloc/load_status.dart';
import '../../../settings/presentation/bloc/settings_cubit.dart';
import '../bloc/ayat_insights_cubit.dart';
import '../bloc/surah_reader_cubit.dart';
import '../widgets/ayat_actions_sheet.dart';
import '../widgets/bismillah_banner.dart';
import '../widgets/reading_settings_sheet.dart';
import '../widgets/surah_header.dart';

/// Reader for one Surah. Needs [SurahReaderCubit] and [AyatInsightsCubit]
/// above it (provided by the route).
class SurahReaderPage extends StatefulWidget {
  const SurahReaderPage({super.key, required this.surah});
  final SurahEntity surah;

  @override
  State<SurahReaderPage> createState() => _SurahReaderPageState();
}

class _SurahReaderPageState extends State<SurahReaderPage> {
  final _scroll = ScrollController();
  final Map<int, GlobalKey> _keys = {};

  @override
  void initState() {
    super.initState();
    context.read<SurahReaderCubit>().load(widget.surah.id);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Keeps the active Ayat visible; falls back to an estimated jump when the
  /// lazily-built item has not been laid out yet.
  void _scrollTo(int index) {
    final ctx = _keys[index]?.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        duration: const Duration(milliseconds: 350),
        alignment: 0.2,
      );
      return;
    }
    if (!_scroll.hasClients) return;
    _scroll.jumpTo((index * 260.0).clamp(0, _scroll.position.maxScrollExtent));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _keys[index]?.currentContext;
      if (c != null) {
        Scrollable.ensureVisible(
          c,
          duration: const Duration(milliseconds: 250),
          alignment: 0.2,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final surah = widget.surah;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isDark ? AppGradients.night : AppGradients.scaffold,
        ),
        child: SafeArea(
          bottom: false,
          child: ResponsiveCenter(
            maxWidth: AppDimensions.readingMaxWidth,
            child: Column(
              children: [
                _ReaderHeader(
                  surah: surah,
                  onSettings: () => showReadingSettingsSheet(context),
                  onPlay: () => context.read<AudioPlayerBloc>().add(
                    PlaySurahEvent(surah),
                  ),
                ),
                Expanded(
                  child: BlocListener<AudioPlayerBloc, AudioPlayerState>(
                    listenWhen: (p, c) =>
                        c.currentSurah?.id == surah.id &&
                        p.currentAyatIndex != c.currentAyatIndex,
                    listener: (_, s) => _scrollTo(s.currentAyatIndex),
                    child: BlocBuilder<SurahReaderCubit, SurahReaderState>(
                      builder: (context, state) => switch (state.status) {
                        LoadStatus.success => _AyatList(
                          surah: surah,
                          ayats: state.ayats,
                          controller: _scroll,
                          keys: _keys,
                        ),
                        LoadStatus.failure => _ReaderError(
                          message: state.error,
                          onRetry: () =>
                              context.read<SurahReaderCubit>().load(surah.id),
                        ),
                        _ => const ShimmerAyatListSkeleton(),
                      },
                    ),
                  ),
                ),
                const MiniPlayerHost(safeBottom: true),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReaderError extends StatelessWidget {
  const _ReaderError({required this.message, required this.onRetry});
  final String? message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          message ?? 'Something went wrong.',
          style: AppTextStyles.body(context),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    ),
  );
}

/// Lazy list of ayat cards (one column on every screen size).
class _AyatList extends StatelessWidget {
  const _AyatList({
    required this.surah,
    required this.ayats,
    required this.controller,
    required this.keys,
  });
  final SurahEntity surah;
  final List<AyatEntity> ayats;
  final ScrollController controller;
  final Map<int, GlobalKey> keys;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      controller: controller,
      addRepaintBoundaries: false,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
      itemCount: ayats.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return Column(
            children: [
              SurahHeader(surah: surah),
              if (surah.id != 1 && surah.id != 9) const _ReaderBismillah(),
              const SizedBox(height: 8),
            ],
          );
        }
        final index = i - 1;
        return KeyedSubtree(
          key: keys.putIfAbsent(index, GlobalKey.new),
          child: _AyatItem(surah: surah, ayat: ayats[index]),
        );
      },
    );
  }
}

/// Re-renders only when the Arabic font settings change.
class _ReaderBismillah extends StatelessWidget {
  const _ReaderBismillah();

  @override
  Widget build(BuildContext context) {
    final (size, family) = context.select<SettingsCubit, (double, String)>(
      (c) => (c.state.arabicFontSize, c.state.arabicFontFamily),
    );
    return BismillahBanner(fontSize: size, fontFamily: family);
  }
}

class _ReaderHeader extends StatelessWidget {
  const _ReaderHeader({
    required this.surah,
    required this.onSettings,
    required this.onPlay,
  });
  final SurahEntity surah;
  final VoidCallback onSettings;
  final VoidCallback onPlay;

  Widget _circle(BuildContext context, Widget child, VoidCallback onTap) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppColors.glass : AppColors.paper,
      elevation: isDark ? 0 : 2,
      shadowColor: AppColors.primary.withValues(alpha: 0.18),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(width: 42, height: 42, child: Center(child: child)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fg = isDark ? Colors.white : AppColors.primaryDark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      child: Row(
        children: [
          _circle(
            context,
            Icon(Icons.arrow_back_rounded, size: 22, color: fg),
            () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  surah.nameEnglish,
                  style: AppTextStyles.headingMedium(context)
                      .copyWith(fontWeight: FontWeight.w800),
                ),
                Text(
                  '${surah.nameBangla} · ${surah.totalAyat} ayahs',
                  style: AppTextStyles.caption(context),
                ),
              ],
            ),
          ),
          _circle(
            context,
            Text(
              'Aa',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: fg,
              ),
            ),
            onSettings,
          ),
          const SizedBox(width: 10),
          Material(
            shape: const CircleBorder(),
            elevation: 3,
            shadowColor: AppColors.primary.withValues(alpha: 0.35),
            child: Ink(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppGradients.brand,
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: onPlay,
                child: const Icon(
                  Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

typedef _CardStyle = (double, double, String, bool, bool, bool, double);

/// Rebuilds only when its own playing/bookmarked flags change — position
/// ticks never touch it.
class _AyatItem extends StatelessWidget {
  const _AyatItem({required this.surah, required this.ayat});
  final SurahEntity surah;
  final AyatEntity ayat;

  @override
  Widget build(BuildContext context) {
    final isPlaying = context.select<AudioPlayerBloc, bool>(
      (b) =>
          b.state.isPlaying &&
          b.state.currentSurah?.id == surah.id &&
          b.state.currentAyat?.ayatNumber == ayat.ayatNumber,
    );
    final bookmarked = context.select<BookmarksBloc, bool>(
      (b) => b.state.isBookmarked(surah.id, ayat.ayatNumber),
    );
    final settings = context.select<SettingsCubit, _CardStyle>(
      (c) => (
        c.state.arabicFontSize,
        c.state.translationFontSize,
        c.state.arabicFontFamily,
        c.state.showTransliteration,
        c.state.showEnglish,
        c.state.showBangla,
        c.state.cardSpacing,
      ),
    );
    final audio = context.read<AudioPlayerBloc>();

    return QuranAyatCard(
      ayatNumber: ayat.ayatNumber,
      arabic: ayat.arabicText,
      translation: ayat.englishTranslation,
      banglaTranslation: ayat.banglaTranslation,
      transliteration: settings.$4 ? ayat.transliteration : null,
      isPlaying: isPlaying,
      isBookmarked: bookmarked,
      arabicFontSize: settings.$1,
      translationFontSize: settings.$2,
      arabicFontFamily: settings.$3,
      showTranslation: settings.$5,
      showBangla: settings.$6,
      cardSpacing: settings.$7,
      onPlay: () {
        audio.add(PlayAyatEvent(surah, ayat.ayatNumber));
        context.read<GoalsCubit>().updateReadingPosition(
          surahId: surah.id,
          surahName: surah.nameEnglish,
          ayatNumber: ayat.ayatNumber,
          totalAyatInSurah: surah.totalAyat,
        );
      },
      onBookmark: () => context.read<BookmarksBloc>().add(
        ToggleBookmarkAyatEvent(surah: surah, ayat: ayat),
      ),
      onMore: () => showAyatActionsSheet(
        context,
        surah: surah,
        ayat: ayat,
        onBookmark: () => context.read<BookmarksBloc>().add(
          ToggleBookmarkAyatEvent(surah: surah, ayat: ayat),
        ),
        onRepeat: () {
          audio.add(const ChangePlaybackModeEvent(PlaybackMode.repeatAyat));
          audio.add(PlayAyatEvent(surah, ayat.ayatNumber));
        },
      ),
    );
  }
}
