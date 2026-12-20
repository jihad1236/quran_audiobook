import 'package:equatable/equatable.dart';

import '../../../quran/domain/entities/ayat_entity.dart';
import '../../../quran/domain/entities/reciter_entity.dart';
import '../../../quran/domain/entities/surah_entity.dart';
import 'playback_mode.dart';

/// Everything the player needs to show a track before anything is played.
class InitialPlayback extends Equatable {
  const InitialPlayback({
    required this.reciters,
    required this.reciter,
    required this.surah,
    required this.ayats,
    required this.ayatIndex,
    required this.speed,
    this.mode = PlaybackMode.sequentialAyat,
    this.memStartAyat = 1,
    this.memEndAyat = 5,
    this.memRepeatPerAyat = 3,
    this.positionSeconds = 0,
    this.sleepTimerMinutes,
  });

  final List<ReciterEntity> reciters;
  final ReciterEntity reciter;
  final SurahEntity surah;
  final List<AyatEntity> ayats;
  final int ayatIndex;
  final double speed;
  final PlaybackMode mode;
  final int memStartAyat;
  final int memEndAyat;
  final int memRepeatPerAyat;
  final int positionSeconds;
  final int? sleepTimerMinutes;

  @override
  List<Object?> get props => [
    reciters,
    reciter,
    surah,
    ayats,
    ayatIndex,
    speed,
    mode,
    memStartAyat,
    memEndAyat,
    memRepeatPerAyat,
    positionSeconds,
    sleepTimerMinutes,
  ];
}
