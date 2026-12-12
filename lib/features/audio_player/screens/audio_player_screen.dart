import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/theme/quran_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/empty_state_widget.dart';
import '../../../data/datasources/quran_dummy_data.dart';
import '../../bookmarks/bloc/bookmarks_bloc.dart';
import '../../downloads/bloc/downloads_bloc.dart';
import '../bloc/audio_player_bloc.dart';
import '../widgets/player_artwork.dart';
import '../widgets/player_sheets.dart';

/// Opens the full-screen player (the shell has no audio tab any more).
void openAudioPlayer(BuildContext context) {
  Navigator.of(context)
      .push(MaterialPageRoute<void>(builder: (_) => const AudioPlayerScreen()));
}

class AudioPlayerScreen extends StatelessWidget {
  const AudioPlayerScreen({super.key});

  static const _ink = Color(0xFF0B3D2A);

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AudioPlayerBloc>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ink = isDark ? Colors.white : _ink;
    return Scaffold(
      backgroundColor: isDark ? null : QuranAppColors.paper,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          'Al-Quran',
          style: TextStyle(
            fontFamily: 'serif',
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: ink,
          ),
        ),
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.more_horiz_rounded),
            onSelected: (v) {
              if (v == 0) showReciterSheet(context);
              if (v == 1) showSleepTimerSheet(context);
              if (v == 2) showMemorizationSheet(context);
              if (v == 3) {
                final a = bloc.state;
                if (a.currentSurah != null && a.selectedReciter != null) {
                  context.read<DownloadsBloc>().add(
                    StartDownloadEvent(a.currentSurah!, a.selectedReciter!),
                  );
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Downloading ${a.currentSurah!.nameEnglish}… see Downloads',
                      ),
                    ),
                  );
                }
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 0, child: Text('Change reciter')),
              PopupMenuItem(value: 1, child: Text('Sleep timer')),
              PopupMenuItem(value: 2, child: Text('Memorize range')),
              PopupMenuItem(value: 3, child: Text('Download this Surah')),
            ],
          ),
        ],
      ),
      body: BlocListener<AudioPlayerBloc, AudioPlayerState>(
        listenWhen: (p, c) => c.error != null && p.error != c.error,
        listener: (context, s) =>
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(s.error!))),
        child: BlocBuilder<AudioPlayerBloc, AudioPlayerState>(
          buildWhen: (p, c) =>
              p.currentSurah != c.currentSurah ||
              p.currentAyatIndex != c.currentAyatIndex ||
              p.isPlaying != c.isPlaying ||
              p.isLoading != c.isLoading ||
              p.speed != c.speed ||
              p.mode != c.mode ||
              p.sleepTimerMinutes != c.sleepTimerMinutes,
          builder: (context, s) {
            final surah = s.currentSurah;
            final ayat = s.currentAyat;
            if (surah == null || ayat == null) {
              return const EmptyStateWidget(
                icon: Icons.headphones_rounded,
                title: 'Nothing playing',
                subtitle: 'Pick a Surah from the Quran tab to start listening.',
              );
            }
            final surahs = QuranDummyData.surahs;
            final idx = surahs.indexWhere((x) => x.id == surah.id);
            void goSurah(int delta) {
              final n = idx + delta;
              if (n >= 0 && n < surahs.length) {
                bloc.add(PlaySurahEvent(surahs[n]));
              }
            }

            return LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(22, 0, 22, 20),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: box.maxHeight - 20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      const PlayerArtwork(size: 230),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _RoundArrow(
                            icon: Icons.chevron_left_rounded,
                            onTap: () => goSurah(-1),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text(
                                  surah.nameArabic,
                                  textAlign: TextAlign.center,
                                  style: QuranAppTextStyles.arabicQuran(
                                    fontSize: 34,
                                    color: ink,
                                  ),
                                ),
                                Text(
                                  'Surah ${surah.nameEnglish} · ${surah.totalAyat} Ayat',
                                  style: const TextStyle(
                                    fontFamily: 'serif',
                                    fontSize: 15,
                                    color: Color(0xFF6B7470),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _RoundArrow(
                            icon: Icons.chevron_right_rounded,
                            onTap: () => goSurah(1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _AyatCard(
                        surahId: surah.id,
                        ayatNumber: ayat.ayatNumber,
                        arabic: ayat.arabicText,
                        translation: ayat.englishTranslation,
                        onFavorite: () => context.read<BookmarksBloc>().add(
                          ToggleBookmarkAyatEvent(surah: surah, ayat: ayat),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const _ProgressBar(),
                      const SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.shuffle_rounded, size: 26),
                            color: const Color(0xFF55615E),
                            onPressed: () => ScaffoldMessenger.of(context)
                                .showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Shuffle is not available yet.',
                                    ),
                                  ),
                                ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.skip_previous_rounded),
                            iconSize: 40,
                            color: ink,
                            onPressed: () =>
                                bloc.add(const PreviousAyatEvent()),
                          ),
                          Material(
                            color: QuranAppColors.primary,
                            shape: const CircleBorder(),
                            elevation: 6,
                            shadowColor: QuranAppColors.primary.withValues(
                              alpha: 0.4,
                            ),
                            child: InkWell(
                              customBorder: const CircleBorder(),
                              onTap: () =>
                                  bloc.add(const TogglePlayPauseEvent()),
                              child: SizedBox(
                                width: 78,
                                height: 78,
                                child: s.isLoading
                                    ? const Padding(
                                        padding: EdgeInsets.all(26),
                                        child: CircularProgressIndicator(
                                          strokeWidth: 3,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Icon(
                                        s.isPlaying
                                            ? Icons.pause_rounded
                                            : Icons.play_arrow_rounded,
                                        color: Colors.white,
                                        size: 44,
                                      ),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.skip_next_rounded),
                            iconSize: 40,
                            color: ink,
                            onPressed: () => bloc.add(const NextAyatEvent()),
                          ),
                          IconButton(
                            icon: const Icon(Icons.repeat_rounded, size: 26),
                            color: s.mode == PlaybackMode.fullSurah
                                ? const Color(0xFF55615E)
                                : QuranAppColors.primary,
                            onPressed: () => showPlaybackModeSheet(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white10
                              : const Color(0xFFF1ECE0),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: IntrinsicHeight(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _PillAction(
                                child: const Icon(
                                  Icons.menu_book_outlined,
                                  size: 28,
                                ),
                                onTap: () => showMemorizationSheet(context),
                              ),
                              const VerticalDivider(width: 1),
                              _PillAction(
                                child: Text(
                                  '${s.speed}x',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                onTap: () => showSpeedSheet(context),
                              ),
                              const VerticalDivider(width: 1),
                              _PillAction(
                                child: Icon(
                                  s.sleepTimerMinutes == null
                                      ? Icons.timer_outlined
                                      : Icons.timer_rounded,
                                  size: 28,
                                ),
                                onTap: () => showSleepTimerSheet(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _RoundArrow extends StatelessWidget {
  const _RoundArrow({required this.icon, required this.onTap});
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFEFEADD),
    shape: const CircleBorder(),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(
        width: 48,
        height: 48,
        child: Icon(icon, size: 28, color: AudioPlayerScreen._ink),
      ),
    ),
  );
}

class _PillAction extends StatelessWidget {
  const _PillAction({required this.child, required this.onTap});
  final Widget child;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(20),
    child: Container(
      width: 84,
      height: 48,
      alignment: Alignment.center,
      child: child,
    ),
  );
}

class _AyatCard extends StatelessWidget {
  const _AyatCard({
    required this.surahId,
    required this.ayatNumber,
    required this.arabic,
    required this.translation,
    required this.onFavorite,
  });

  final int surahId;
  final int ayatNumber;
  final String arabic;
  final String translation;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final saved = context.select<BookmarksBloc, bool>(
      (b) => b.state.isBookmarked(surahId, ayatNumber),
    );
    final ink = isDark ? Colors.white : AudioPlayerScreen._ink;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      decoration: BoxDecoration(
        color: isDark ? Colors.white10 : const Color(0xFFF3EFE4),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        children: [
          Container(
            width: 42,
            height: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: QuranAppColors.gold, width: 1.2),
            ),
            child: Text(
              '$ayatNumber',
              style: TextStyle(fontFamily: 'serif', fontSize: 18, color: ink),
            ),
          ),
          Text(
            arabic,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: QuranAppTextStyles.arabicQuran(fontSize: 26, color: ink),
          ),
          Text(
            translation,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontFamily: 'serif',
              fontSize: 15,
              color: Color(0xFF55615E),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                onPressed: onFavorite,
                icon: Icon(
                  saved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: saved ? Colors.redAccent : ink,
                ),
              ),
              Container(width: 1, height: 22, color: Colors.black12),
              IconButton(
                onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Sharing is not available yet.'),
                  ),
                ),
                icon: Icon(Icons.share_outlined, color: ink),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Only this widget rebuilds on each playback tick.
class _ProgressBar extends StatelessWidget {
  const _ProgressBar();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AudioPlayerBloc, AudioPlayerState>(
      buildWhen: (p, c) =>
          p.positionSeconds != c.positionSeconds ||
          p.durationSeconds != c.durationSeconds ||
          p.currentAyatIndex != c.currentAyatIndex,
      builder: (context, s) {
        final total = s.currentAyatDuration;
        const grey = TextStyle(fontSize: 14, color: Color(0xFF6B7470));
        return Column(
          children: [
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackHeight: 5,
                activeTrackColor: QuranAppColors.primary,
                inactiveTrackColor: const Color(0xFFE2E4DE),
                thumbColor: QuranAppColors.primary,
                overlayShape: SliderComponentShape.noOverlay,
              ),
              child: Slider(
                value: s.positionSeconds.clamp(0, total).toDouble(),
                max: total.toDouble(),
                onChanged: (v) => context.read<AudioPlayerBloc>().add(
                  SeekAudioEvent(v.round()),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formatDuration(s.positionSeconds), style: grey),
                  Text(formatDuration(total), style: grey),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
