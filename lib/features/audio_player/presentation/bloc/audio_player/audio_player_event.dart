part of 'audio_player_bloc.dart';

sealed class AudioPlayerEvent extends Equatable {
  const AudioPlayerEvent();
  @override
  List<Object?> get props => [];
}

class InitAudioPlayerEvent extends AudioPlayerEvent {
  const InitAudioPlayerEvent();
}

class PlaySurahEvent extends AudioPlayerEvent {
  const PlaySurahEvent(this.surah, {this.startAyatNumber = 1});
  final SurahEntity surah;
  final int startAyatNumber;
  @override
  List<Object?> get props => [surah, startAyatNumber];
}

class PlayAyatEvent extends AudioPlayerEvent {
  const PlayAyatEvent(this.surah, this.ayatNumber);
  final SurahEntity surah;
  final int ayatNumber;
  @override
  List<Object?> get props => [surah, ayatNumber];
}

class TogglePlayPauseEvent extends AudioPlayerEvent {
  const TogglePlayPauseEvent();
}

/// Stops listening and hides the mini player.
class DismissPlayerEvent extends AudioPlayerEvent {
  const DismissPlayerEvent();
}

class NextAyatEvent extends AudioPlayerEvent {
  const NextAyatEvent();
}

class PreviousAyatEvent extends AudioPlayerEvent {
  const PreviousAyatEvent();
}

class SeekAudioEvent extends AudioPlayerEvent {
  const SeekAudioEvent(this.seconds);
  final int seconds;
  @override
  List<Object?> get props => [seconds];
}

class ChangeSpeedEvent extends AudioPlayerEvent {
  const ChangeSpeedEvent(this.speed);
  final double speed;
  @override
  List<Object?> get props => [speed];
}

class ChangePlaybackModeEvent extends AudioPlayerEvent {
  const ChangePlaybackModeEvent(this.mode);
  final PlaybackMode mode;
  @override
  List<Object?> get props => [mode];
}

class ConfigureMemorizationRangeEvent extends AudioPlayerEvent {
  const ConfigureMemorizationRangeEvent({
    required this.startAyat,
    required this.endAyat,
    required this.repeatPerAyat,
  });
  final int startAyat;
  final int endAyat;
  final int repeatPerAyat;
  @override
  List<Object?> get props => [startAyat, endAyat, repeatPerAyat];
}

class SelectReciterEvent extends AudioPlayerEvent {
  const SelectReciterEvent(this.reciter);
  final ReciterEntity reciter;
  @override
  List<Object?> get props => [reciter];
}

class ToggleFavoriteReciterEvent extends AudioPlayerEvent {
  const ToggleFavoriteReciterEvent(this.reciterId);
  final String reciterId;
  @override
  List<Object?> get props => [reciterId];
}

class SetSleepTimerEvent extends AudioPlayerEvent {
  const SetSleepTimerEvent(this.minutes, {this.atSurahEnd = false});
  final int? minutes;

  /// Stop after the Surah's last Ayat instead of after [minutes].
  final bool atSurahEnd;
  @override
  List<Object?> get props => [minutes, atSurahEnd];
}

class _PositionEvent extends AudioPlayerEvent {
  const _PositionEvent(this.seconds);
  final int seconds;
  @override
  List<Object?> get props => [seconds];
}

class _DurationEvent extends AudioPlayerEvent {
  const _DurationEvent(this.seconds);
  final int seconds;
  @override
  List<Object?> get props => [seconds];
}

class _CompleteEvent extends AudioPlayerEvent {
  const _CompleteEvent();
}
