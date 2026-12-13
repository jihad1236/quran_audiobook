import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import '../../domain/engine/audio_playback_engine.dart';

/// [AudioPlaybackEngine] over `audioplayers`.
class AudioPlaybackEngineImpl implements AudioPlaybackEngine {
  AudioPlaybackEngineImpl([AudioPlayer? player])
    : _player = player ?? AudioPlayer();

  final AudioPlayer _player;

  @override
  Stream<Duration> get positionStream => _player.onPositionChanged;

  @override
  Stream<Duration> get durationStream => _player.onDurationChanged;

  @override
  Stream<void> get completionStream => _player.onPlayerComplete;

  @override
  Future<void> playUrl(String url) => _player.play(UrlSource(url));

  @override
  Future<void> playFile(String path) {
    // Downloads never exist on web: callers always stream there.
    if (kIsWeb) {
      throw UnsupportedError('Local files are not available on web.');
    }
    return _player.play(DeviceFileSource(path));
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> resume() => _player.resume();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setSpeed(double speed) => _player.setPlaybackRate(speed);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
