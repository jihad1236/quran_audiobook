import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/widgets/quran_ayat_card.dart';
import '../../../data/models/ayat_model.dart';
import '../../../data/models/surah_model.dart';
import '../../../data/repositories/quran_repository.dart';
import '../../audio_player/bloc/audio_player_bloc.dart';
import '../../bookmarks/bloc/bookmarks_bloc.dart';
import '../../goals/bloc/goals_cubit.dart';
import '../../settings/bloc/settings_cubit.dart';
import '../widgets/ayat_actions_sheet.dart';
import '../widgets/bismillah_banner.dart';
import '../widgets/reading_settings_sheet.dart';
import '../widgets/surah_header.dart';

class SurahReaderScreen extends StatefulWidget {
  const SurahReaderScreen({super.key, required this.surah});
  final SurahModel surah;

  @override
  State<SurahReaderScreen> createState() => _SurahReaderScreenState();
}

class _SurahReaderScreenState extends State<SurahReaderScreen> {
  final _scroll = ScrollController();
  final Map<int, GlobalKey> _keys = {};
  List<AyatModel> _ayats = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    context.read<QuranRepository>().fetchSurahAyats(widget.surah.id).then((a) {
      if (!mounted) return;
      setState(() {
        _ayats = a;
        _loading = false;
      });
    });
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
    final settings = context.watch<SettingsCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: Text(surah.nameEnglish),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_fields_rounded),
            onPressed: () => showReadingSettingsSheet(context),
          ),
          IconButton(
            icon: const Icon(Icons.play_circle_fill_rounded),
            onPressed: () =>
                context.read<AudioPlayerBloc>().add(PlaySurahEvent(surah)),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : BlocListener<AudioPlayerBloc, AudioPlayerState>(
              listenWhen: (p, c) =>
                  c.currentSurah?.id == surah.id &&
                  p.currentAyatIndex != c.currentAyatIndex,
              listener: (_, s) => _scrollTo(s.currentAyatIndex),
              child: ListView.builder(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                itemCount: _ayats.length + 1,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Column(
                      children: [
                        SurahHeader(surah: surah),
                        if (surah.id != 1 && surah.id != 9)
                          BismillahBanner(
                            fontSize: settings.arabicFontSize,
                            fontFamily: settings.arabicFontFamily,
                          ),
                        const SizedBox(height: 8),
                      ],
                    );
                  }
                  final index = i - 1;
                  final ayat = _ayats[index];
                  return KeyedSubtree(
                    key: _keys.putIfAbsent(index, GlobalKey.new),
                    child: _AyatItem(
                      surah: surah,
                      ayat: ayat,
                      settings: settings,
                    ),
                  );
                },
              ),
            ),
    );
  }
}

/// Rebuilds only when its own playing/bookmarked flags change — position
/// ticks never touch it.
class _AyatItem extends StatelessWidget {
  const _AyatItem({
    required this.surah,
    required this.ayat,
    required this.settings,
  });
  final SurahModel surah;
  final AyatModel ayat;
  final SettingsState settings;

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
    final audio = context.read<AudioPlayerBloc>();

    return QuranAyatCard(
      ayatNumber: ayat.ayatNumber,
      arabic: ayat.arabicText,
      translation: ayat.englishTranslation,
      banglaTranslation: ayat.banglaTranslation,
      transliteration: settings.showTransliteration
          ? ayat.transliteration
          : null,
      isPlaying: isPlaying,
      isBookmarked: bookmarked,
      arabicFontSize: settings.arabicFontSize,
      translationFontSize: settings.translationFontSize,
      arabicFontFamily: settings.arabicFontFamily,
      showTranslation: settings.showEnglish,
      showBangla: settings.showBangla,
      cardSpacing: settings.cardSpacing,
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
        onRepeat: () {
          audio.add(const ChangePlaybackModeEvent(PlaybackMode.repeatAyat));
          audio.add(PlayAyatEvent(surah, ayat.ayatNumber));
        },
      ),
    );
  }
}
