/// Pure-Dart contract of the audio engine (implemented over `audioplayers`).
abstract interface class AudioPlaybackEngine {
  Stream<Duration> get positionStream;
  Stream<Duration> get durationStream;
  Stream<void> get completionStream;

  Future<void> playUrl(String url);
  Future<void> playFile(String path);
  Future<void> pause();
  Future<void> resume();
  Future<void> seek(Duration position);
  Future<void> setSpeed(double speed);
  Future<void> stop();
  Future<void> dispose();
}
