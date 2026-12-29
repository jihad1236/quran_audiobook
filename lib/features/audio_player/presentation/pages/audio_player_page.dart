import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/route_names.dart';
import '../../../../app/theme/app_colors.dart';
import '../../../../core/shared/widgets/empty_state_widget.dart';
import '../../../bookmarks/presentation/bloc/bookmarks/bookmarks_bloc.dart';
import '../../../downloads/presentation/bloc/downloads/downloads_bloc.dart';
import '../../../quran/domain/entities/ayat_entity.dart';
import '../../../quran/domain/entities/surah_entity.dart';
import '../bloc/audio_player/audio_player_bloc.dart';
import '../widgets/player_artwork.dart';
import '../widgets/player_progress_bar.dart';
import '../widgets/player_sheets.dart';

/// Max width of the player column on wide windows (phones are unaffected).
const double _playerMaxWidth = 560;

/// Deep, rich obsidian-to-emerald gradient for the full-screen player.
const _playerBg = BoxDecoration(
  gradient: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF093525), Color(0xFF041C14), Color(0xFF020D09)],
    stops: [0.0, 0.52, 1.0],
  ),
);

const _glassFill = Color(0x16FFFFFF);
const _glassBorder = Color(0x24FFFFFF);
const _goldBorder = Color(0x40E8D28A);

/// Opens the full-screen player (the shell has no audio tab any more).
void openAudioPlayer(BuildContext context) => context.push(RouteNames.player);

class AudioPlayerPage extends StatelessWidget {
  const AudioPlayerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020D09),
      body: DecoratedBox(
        decoration: _playerBg,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _playerMaxWidth),
              child: BlocListener<AudioPlayerBloc, AudioPlayerState>(
                listenWhen: (p, c) => c.error != null && p.error != c.error,
                listener: (context, s) =>
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(s.error!))),
                child: BlocSelector<AudioPlayerBloc, AudioPlayerState, bool>(
                  selector: (s) =>
                      s.currentSurah != null && s.currentAyat != null,
                  builder: (context, hasTrack) =>
                      hasTrack ? const _PlayerBody() : const _EmptyPlayer(),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _modeLabel(PlaybackMode m) => switch (m) {
  PlaybackMode.fullSurah => 'Full surah',
  PlaybackMode.individualAyat => 'Ayah',
  PlaybackMode.sequentialAyat => 'Sequential',
  PlaybackMode.repeatAyat => 'Repeat ayah',
  PlaybackMode.memorization => 'Memorize',
};

void _onMenu(BuildContext context, int v) {
  if (v == 0) showReciterSheet(context);
  if (v == 1) showSleepTimerSheet(context);
  if (v == 2) showMemorizationSheet(context);
  if (v == 3) {
    final a = context.read<AudioPlayerBloc>().state;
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
}

class _EmptyPlayer extends StatelessWidget {
  const _EmptyPlayer();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _Header(),
        Expanded(
          child: EmptyStateWidget(
            icon: Icons.headphones_rounded,
            title: 'Nothing playing',
            subtitle: 'Pick a Surah from the Quran tab to start listening.',
          ),
        ),
      ],
    );
  }
}

/// Lays the player out; rebuilds only on constraint changes. Each section
/// below listens to just the state it shows.
class _PlayerBody extends StatelessWidget {
  const _PlayerBody();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final art = (box.maxWidth - 72).clamp(180.0, 320.0);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: box.maxHeight - 20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const _Header(),
                const SizedBox(height: 12),
                _Artwork(size: art),
                const SizedBox(height: 20),
                const _TitleRow(),
                const SizedBox(height: 14),
                const PlayerProgressBar(),
                const SizedBox(height: 10),
                const _Controls(),
                const SizedBox(height: 12),
                const _AutoPlayButton(),
                const SizedBox(height: 16),
                const _ActionTiles(),
                const SizedBox(height: 16),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Artwork extends StatelessWidget {
  const _Artwork({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      AudioPlayerBloc,
      AudioPlayerState,
      ({String arabic, int id, int? ayah, String text})
    >(
      selector: (s) => (
        arabic: s.currentSurah?.nameArabic ?? '',
        id: s.currentSurah?.id ?? 0,
        ayah: s.currentAyat?.ayatNumber,
        text: s.currentAyat?.arabicText ?? '',
      ),
      builder: (context, v) => RepaintBoundary(
        child: PlayerArtwork(
          size: size,
          arabicName: v.arabic,
          surahNumber: v.id,
          ayahNumber: v.ayah,
          ayahText: v.text,
        ),
      ),
    );
  }
}

class _TitleRow extends StatelessWidget {
  const _TitleRow();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      AudioPlayerBloc,
      AudioPlayerState,
      ({SurahEntity? surah, AyatEntity? ayat, String? reciter})
    >(
      selector: (s) => (
        surah: s.currentSurah,
        ayat: s.currentAyat,
        reciter: s.selectedReciter?.name,
      ),
      builder: (context, v) {
        final surah = v.surah;
        final ayat = v.ayat;
        if (surah == null || ayat == null) return const SizedBox.shrink();
        return Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    surah.nameEnglish,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${v.reciter ?? 'Reciter'} · Ayah ${ayat.ayatNumber} of ${surah.totalAyat}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            _HeartButton(
              surahId: surah.id,
              ayatNumber: ayat.ayatNumber,
              onTap: () => context.read<BookmarksBloc>().add(
                ToggleBookmarkAyatEvent(surah: surah, ayat: ayat),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<AudioPlayerBloc>();
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _IconBtn(
          icon: Icons.skip_previous_rounded,
          size: 34,
          onTap: () => bloc.add(const PreviousAyatEvent()),
        ),
        _IconBtn(
          icon: Icons.replay_10_rounded,
          size: 32,
          onTap: () => bloc.add(
            SeekAudioEvent(
              (bloc.state.positionSeconds - 10).clamp(
                0,
                bloc.state.currentAyatDuration,
              ),
            ),
          ),
        ),
        const _PlayPauseButton(),
        _IconBtn(
          icon: Icons.forward_10_rounded,
          size: 32,
          onTap: () => bloc.add(
            SeekAudioEvent(
              (bloc.state.positionSeconds + 10).clamp(
                0,
                bloc.state.currentAyatDuration,
              ),
            ),
          ),
        ),
        _IconBtn(
          icon: Icons.skip_next_rounded,
          size: 34,
          onTap: () => bloc.add(const NextAyatEvent()),
        ),
      ],
    );
  }
}

class _PlayPauseButton extends StatelessWidget {
  const _PlayPauseButton();

  static const _halo = BoxDecoration(
    shape: BoxShape.circle,
    boxShadow: [
      BoxShadow(color: Color(0x451FA86B), blurRadius: 28, spreadRadius: 2),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return BlocSelector<
      AudioPlayerBloc,
      AudioPlayerState,
      ({bool loading, bool playing})
    >(
      selector: (s) => (loading: s.isLoading, playing: s.isPlaying),
      builder: (context, v) => DecoratedBox(
        decoration: _halo,
        child: Material(
          color: Colors.white,
          shape: const CircleBorder(
            side: BorderSide(color: _goldBorder, width: 1.5),
          ),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () => context.read<AudioPlayerBloc>().add(
              const TogglePlayPauseEvent(),
            ),
            child: SizedBox(
              width: 76,
              height: 76,
              child: v.loading
                  ? const Padding(
                      padding: EdgeInsets.all(26),
                      child: CircularProgressIndicator(
                        strokeWidth: 3,
                        color: AppColors.primary,
                      ),
                    )
                  : Icon(
                      v.playing
                          ? Icons.pause_rounded
                          : Icons.play_arrow_rounded,
                      color: const Color(0xFF041C14),
                      size: 42,
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// On: each Ayat is followed by the next one, through the whole Quran.
/// Off: playback stops after the current Ayat.
class _AutoPlayButton extends StatelessWidget {
  const _AutoPlayButton();

  @override
  Widget build(BuildContext context) =>
      BlocSelector<AudioPlayerBloc, AudioPlayerState, bool>(
        selector: (s) => s.autoPlay,
        builder: (context, on) => SizedBox(
          height: 40,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ModePill(
                label: on ? 'Auto play: On' : 'Auto play: Off',
                selected: on,
                onTap: () => context.read<AudioPlayerBloc>().add(
                  ChangePlaybackModeEvent(
                    on
                        ? PlaybackMode.individualAyat
                        : PlaybackMode.sequentialAyat,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}

class _ActionTiles extends StatelessWidget {
  const _ActionTiles();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        BlocSelector<AudioPlayerBloc, AudioPlayerState, double>(
          selector: (s) => s.speed,
          builder: (context, speed) => _Tile(
            top: Text(
              '$speed×',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
            label: 'Speed',
            onTap: () => showSpeedSheet(context),
          ),
        ),
        BlocSelector<AudioPlayerBloc, AudioPlayerState, int?>(
          selector: (s) => s.sleepTimerMinutes,
          builder: (context, minutes) => _Tile(
            top: const Icon(
              Icons.nightlight_round,
              size: 18,
              color: AppColors.softGold,
            ),
            label: minutes == null ? 'Sleep · Off' : 'Sleep · ${minutes}m',
            onTap: () => showSleepTimerSheet(context),
          ),
        ),
        _Tile(
          top: const Icon(
            Icons.mic_rounded,
            size: 18,
            color: AppColors.softGold,
          ),
          label: 'Reciter',
          onTap: () => showReciterSheet(context),
        ),
        _Tile(
          top: const Icon(
            Icons.format_list_bulleted_rounded,
            size: 18,
            color: AppColors.softGold,
          ),
          label: 'Queue',
          onTap: () => showPlaybackModeSheet(context),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        children: [
          _GlassCircle(
            onTap: () {
              if (context.canPop()) context.pop();
            },
            child: const Icon(
              Icons.keyboard_arrow_down_rounded,
              color: Colors.white,
              size: 28,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'PLAYING FROM',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 2.5,
                    color: Colors.white.withValues(alpha: 0.6),
                  ),
                ),
                const SizedBox(height: 2),
                const _HeaderSubtitle(),
              ],
            ),
          ),
          PopupMenuButton<int>(
            onSelected: (v) => _onMenu(context, v),
            child: const _GlassCircle(
              child: Icon(Icons.more_horiz_rounded, color: Colors.white),
            ),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 0, child: Text('Change reciter')),
              PopupMenuItem(value: 1, child: Text('Sleep timer')),
              PopupMenuItem(value: 2, child: Text('Memorize range')),
              PopupMenuItem(value: 3, child: Text('Download this Surah')),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderSubtitle extends StatelessWidget {
  const _HeaderSubtitle();

  @override
  Widget build(BuildContext context) {
    return BlocSelector<AudioPlayerBloc, AudioPlayerState, String>(
      selector: (s) => s.currentSurah == null
          ? 'Nothing playing'
          : '${s.currentSurah!.nameEnglish} · ${_modeLabel(s.mode)}',
      builder: (context, subtitle) => Text(
        subtitle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _GlassCircle extends StatelessWidget {
  const _GlassCircle({required this.child, this.onTap});
  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: _glassFill,
    shape: const CircleBorder(side: BorderSide(color: _glassBorder)),
    child: InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: SizedBox(width: 44, height: 44, child: child),
    ),
  );
}

class _HeartButton extends StatelessWidget {
  const _HeartButton({
    required this.surahId,
    required this.ayatNumber,
    required this.onTap,
  });
  final int surahId;
  final int ayatNumber;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final saved = context.select<BookmarksBloc, bool>(
      (b) => b.state.isBookmarked(surahId, ayatNumber),
    );
    return _GlassCircle(
      onTap: onTap,
      child: Icon(
        saved ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: AppColors.softGold,
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.size, required this.onTap});
  final IconData icon;
  final double size;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    icon: Icon(icon),
    iconSize: size,
    color: Colors.white,
    onPressed: onTap,
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.top, required this.label, required this.onTap});
  final Widget top;
  final String label;
  final VoidCallback onTap;

  static final _radius = BorderRadius.circular(18);
  static final _shape = RoundedRectangleBorder(
    borderRadius: _radius,
    side: const BorderSide(color: _glassBorder),
  );

  @override
  Widget build(BuildContext context) => Expanded(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Material(
        color: _glassFill,
        shape: _shape,
        child: InkWell(
          borderRadius: _radius,
          onTap: onTap,
          child: SizedBox(
            height: 72,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 24, child: Center(child: top)),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xB8FFFFFF),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _ModePill extends StatelessWidget {
  const _ModePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  static final _radius = BorderRadius.circular(30);
  static final _unselectedShape = RoundedRectangleBorder(
    borderRadius: _radius,
    side: const BorderSide(color: _glassBorder),
  );

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.softGold : _glassFill,
    shape: selected ? const StadiumBorder() : _unselectedShape,
    child: InkWell(
      borderRadius: _radius,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: selected ? const Color(0xFF041C14) : Colors.white,
            ),
          ),
        ),
      ),
    ),
  );
}
