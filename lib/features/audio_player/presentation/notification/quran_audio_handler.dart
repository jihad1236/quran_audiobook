import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

import '../../../../core/constants/app_backgrounds.dart';
import '../../../../core/utils/logger.dart';
import '../bloc/audio_player/audio_player_bloc.dart';

/// Shows the recitation in the system's media controls (notification, lock
/// screen, headset buttons). The bloc stays in charge of playback: this only
/// mirrors its state and forwards the buttons to it.
class QuranAudioHandler extends BaseAudioHandler with SeekHandler {
  QuranAudioHandler(this._player, {this.artUri}) {
    _subscription = _player.stream.listen(_publish);
    _publish(_player.state);
  }

  final AudioPlayerBloc _player;
  final Uri? artUri;
  late final StreamSubscription<AudioPlayerState> _subscription;
  Object? _last;
  int _position = 0;

  static const _close = MediaControl(
    androidIcon: 'drawable/ic_media_close',
    label: 'Close',
    action: MediaAction.stop,
  );

  /// Call once at startup. Only phones have these controls, and failing to set
  /// them up must not stop the app.
  static Future<void> start(AudioPlayerBloc player) async {
    final isPhone =
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS);
    if (!isPhone) return;
    try {
      final art = await _artwork();
      await AudioService.init(
        builder: () => QuranAudioHandler(player, artUri: art),
        config: const AudioServiceConfig(
          androidNotificationChannelId: 'quran_audiobook.playback',
          androidNotificationChannelName: 'Recitation',
          androidNotificationIcon: 'drawable/ic_stat_recitation',
          // Keeps the controls usable while paused in the background.
          androidStopForegroundOnPause: false,
        ),
      );
    } catch (e) {
      logDebug('Media controls unavailable: $e');
    }
  }

  /// The system needs a file, not an asset, for the cover picture.
  static Future<Uri?> _artwork() async {
    try {
      final data = await rootBundle.load(AppBackgrounds.mediaArtworkPath);
      final directory = await getTemporaryDirectory();
      final file = File('${directory.path}/media_artwork.png');
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      );
      return file.uri;
    } catch (e) {
      logDebug('No cover picture: $e');
      return null;
    }
  }

  void _publish(AudioPlayerState s) {
    final surah = s.currentSurah;
    final ayat = s.currentAyat;
    final active = s.isActive && surah != null && ayat != null;
    final key = (
      active,
      s.isPlaying,
      s.isLoading,
      surah?.id,
      ayat?.ayatNumber,
      s.durationSeconds,
      s.speed,
      s.selectedReciter?.id,
    );
    // The system advances the position itself; only a seek needs telling.
    final jumped =
        s.positionSeconds < _position || s.positionSeconds > _position + 2;
    _position = s.positionSeconds;
    if (key == _last && !jumped) return;
    _last = key;

    if (!active) {
      // Removes the notification.
      playbackState.add(PlaybackState());
      return;
    }
    mediaItem.add(
      MediaItem(
        id: '${surah.id}:${ayat.ayatNumber}',
        title: '${surah.nameEnglish} · Ayah ${ayat.ayatNumber}',
        artist: s.selectedReciter?.name,
        album: 'Quran Audiobook',
        duration: s.durationSeconds == null
            ? null
            : Duration(seconds: s.durationSeconds!),
        artUri: artUri,
      ),
    );
    playbackState.add(
      PlaybackState(
        controls: [
          MediaControl.skipToPrevious,
          s.isPlaying ? MediaControl.pause : MediaControl.play,
          MediaControl.skipToNext,
          _close,
        ],
        androidCompactActionIndices: const [0, 1, 2],
        systemActions: const {MediaAction.seek},
        processingState: s.isLoading
            ? AudioProcessingState.loading
            : AudioProcessingState.ready,
        playing: s.isPlaying,
        updatePosition: Duration(seconds: s.positionSeconds),
        speed: s.speed,
      ),
    );
  }

  @override
  Future<void> play() async {
    if (!_player.state.isPlaying) _player.add(const TogglePlayPauseEvent());
  }

  @override
  Future<void> pause() async {
    if (_player.state.isPlaying) _player.add(const TogglePlayPauseEvent());
  }

  @override
  Future<void> skipToNext() async => _player.add(const NextAyatEvent());

  @override
  Future<void> skipToPrevious() async => _player.add(const PreviousAyatEvent());

  @override
  Future<void> seek(Duration position) async =>
      _player.add(SeekAudioEvent(position.inSeconds));

  @override
  Future<void> stop() async => _player.add(const DismissPlayerEvent());

  /// Swiping the app away keeps a playing recitation going, like a music app.
  @override
  Future<void> onTaskRemoved() async {
    if (!_player.state.isPlaying) await stop();
  }

  Future<void> dispose() => _subscription.cancel();
}
