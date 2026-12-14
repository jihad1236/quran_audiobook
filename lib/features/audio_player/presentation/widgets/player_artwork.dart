import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../app/theme/app_text_styles.dart';
import '../../../../app/di/injection_container.dart';
import '../../../../core/constants/app_backgrounds.dart';
import '../../../quran/domain/usecases/ayah_ref_params.dart';
import '../../../quran/domain/usecases/get_words.dart';
import '../bloc/audio_player/audio_player_bloc.dart';

/// Rounded-square surah artwork using the emerald mandala asset background.
class PlayerArtwork extends StatelessWidget {
  const PlayerArtwork({
    super.key,
    this.size = 300,
    required this.arabicName,
    required this.surahNumber,
    this.ayahNumber,
    this.ayahText = '',
  });

  final double size;
  final String arabicName;
  final int surahNumber;
  final int? ayahNumber;

  /// Full ayah text, shown un-highlighted if word data is unavailable.
  final String ayahText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      padding: EdgeInsets.all(size * 0.08),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.18),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        image: DecorationImage(
          image: AppBackgrounds.playerMandala,
          fit: BoxFit.cover,
          alignment: Alignment.centerRight,
        ),
        border: Border.all(
          color: AppColors.softGold.withValues(alpha: 0.28),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.34),
            blurRadius: 34,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            arabicName,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:
                AppTextStyles.arabicQuran(
                  fontSize: size * 0.2,
                  color: AppColors.softGold,
                ).copyWith(
                  shadows: [
                    Shadow(
                      color: Colors.black.withValues(alpha: 0.4),
                      blurRadius: 12,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
          ),
          const SizedBox(height: 6),
          Text(
            'SURAH $surahNumber',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              letterSpacing: 4,
              color: Colors.white.withValues(alpha: 0.72),
            ),
          ),
          if (ayahNumber != null) ...[
            const SizedBox(height: 10),
            Flexible(
              child: AyahWordSync(
                key: ValueKey('$surahNumber:$ayahNumber'),
                surahId: surahNumber,
                ayah: ayahNumber!,
                fallbackText: ayahText,
                fontSize: size * 0.085,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Shows the playing ayah word by word, highlighting the word being recited.
///
/// The API gives no per-word timestamps, so each word's share of the ayah
/// duration is estimated from its length. Position is interpolated between
/// the bloc's whole-second ticks for smooth movement.
class AyahWordSync extends StatefulWidget {
  const AyahWordSync({
    super.key,
    required this.surahId,
    required this.ayah,
    required this.fallbackText,
    required this.fontSize,
  });

  final int surahId;
  final int ayah;
  final String fallbackText;
  final double fontSize;

  @override
  State<AyahWordSync> createState() => _AyahWordSyncState();
}

class _AyahWordSyncState extends State<AyahWordSync>
    with SingleTickerProviderStateMixin {
  List<String> _words = const [];
  List<double> _ends = const []; // cumulative fraction (0..1) per word
  final _active = ValueNotifier<int>(-1);
  late final Ticker _ticker;

  double _anchorSec = 0;
  Duration _anchorAt = Duration.zero;
  Duration _now = Duration.zero;
  bool _playing = false;
  double _duration = 1;

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((t) {
      _now = t;
      _update();
    });
    _syncFrom(context.read<AudioPlayerBloc>().state);
    _load();
  }

  Future<void> _load() async {
    final r = await sl<GetWords>()(AyahRefParams(widget.surahId, widget.ayah));
    if (!mounted) return;
    r.fold((_) {}, (words) {
      final list = words.map((w) => w.arabic).where((w) => w.isNotEmpty);
      _setWords(list.toList());
    });
  }

  void _setWords(List<String> words) {
    if (words.isEmpty) return;
    final weights = [for (final w in words) w.runes.length.toDouble() + 1];
    final total = weights.fold<double>(0, (a, b) => a + b);
    var acc = 0.0;
    setState(() {
      _words = words;
      _ends = [for (final w in weights) acc += w / total];
    });
    _update();
  }

  void _syncFrom(AudioPlayerState s) {
    _anchorSec = s.positionSeconds.toDouble();
    _anchorAt = _now;
    _duration = s.currentAyatDuration.toDouble();
    _playing = s.isPlaying;
    if (_playing && !_ticker.isActive) _ticker.start();
    if (!_playing && _ticker.isActive) _ticker.stop();
    _update();
  }

  void _update() {
    if (_ends.isEmpty) return;
    var sec = _anchorSec;
    if (_playing) {
      final dt = (_now - _anchorAt).inMilliseconds / 1000.0 * _speed;
      // Never run more than ~1s past the last real tick.
      sec += dt.clamp(0.0, 1.0);
    }
    final frac = (sec / _duration).clamp(0.0, 1.0);
    var i = _ends.indexWhere((e) => frac < e);
    if (i < 0) i = _ends.length - 1;
    _active.value = i;
  }

  double get _speed => context.read<AudioPlayerBloc>().state.speed;

  @override
  void dispose() {
    _ticker.dispose();
    _active.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppTextStyles.arabicQuran(
      fontSize: widget.fontSize,
      color: Colors.white.withValues(alpha: 0.65),
    );
    return BlocListener<AudioPlayerBloc, AudioPlayerState>(
      listenWhen: (p, c) =>
          p.positionSeconds != c.positionSeconds ||
          p.isPlaying != c.isPlaying ||
          p.durationSeconds != c.durationSeconds,
      listener: (_, s) => _syncFrom(s),
      child: _words.isEmpty
          ? Text(
              widget.fallbackText,
              textAlign: TextAlign.center,
              textDirection: TextDirection.rtl,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: base,
            )
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: ValueListenableBuilder<int>(
                valueListenable: _active,
                builder: (_, active, _) => ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: widget.fontSize * 14),
                  child: Wrap(
                    alignment: WrapAlignment.center,
                    textDirection: TextDirection.rtl,
                    spacing: widget.fontSize * 0.3,
                    children: [
                      for (var i = 0; i < _words.length; i++)
                        Text(
                          _words[i],
                          textDirection: TextDirection.rtl,
                          style: i == active
                              ? base.copyWith(color: AppColors.softGold)
                              : base,
                        ),
                    ],
                  ),
                ),
              ),
            ),
    );
  }
}
