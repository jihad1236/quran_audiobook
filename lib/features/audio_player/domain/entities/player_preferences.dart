import 'package:equatable/equatable.dart';

import 'playback_mode.dart';

/// What the player remembers between launches.
class PlayerPreferences extends Equatable {
  const PlayerPreferences({
    this.reciterId,
    this.speed = 1.0,
    this.surahId,
    this.ayatNumber = 1,
    this.mode = PlaybackMode.sequentialAyat,
    this.memStartAyat = 1,
    this.memEndAyat = 5,
    this.memRepeatPerAyat = 3,
    this.positionSeconds = 0,
    this.sleepTimerEndEpochMs,
  });

  final String? reciterId;
  final double speed;
  final int? surahId;
  final int ayatNumber;
  final PlaybackMode mode;
  final int memStartAyat;
  final int memEndAyat;
  final int memRepeatPerAyat;
  final int positionSeconds;
  final int? sleepTimerEndEpochMs;

  @override
  List<Object?> get props => [
    reciterId,
    speed,
    surahId,
    ayatNumber,
    mode,
    memStartAyat,
    memEndAyat,
    memRepeatPerAyat,
    positionSeconds,
    sleepTimerEndEpochMs,
  ];
}
