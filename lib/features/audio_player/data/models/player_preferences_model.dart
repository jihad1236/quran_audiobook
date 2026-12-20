import '../../domain/entities/playback_mode.dart';
import '../../domain/entities/player_preferences.dart';

class PlayerPreferencesModel extends PlayerPreferences {
  const PlayerPreferencesModel({
    super.reciterId,
    super.speed,
    super.surahId,
    super.ayatNumber,
    super.mode,
    super.memStartAyat,
    super.memEndAyat,
    super.memRepeatPerAyat,
    super.positionSeconds,
    super.sleepTimerEndEpochMs,
  });

  factory PlayerPreferencesModel.fromEntity(PlayerPreferences e) =>
      PlayerPreferencesModel(
        reciterId: e.reciterId,
        speed: e.speed,
        surahId: e.surahId,
        ayatNumber: e.ayatNumber,
        mode: e.mode,
        memStartAyat: e.memStartAyat,
        memEndAyat: e.memEndAyat,
        memRepeatPerAyat: e.memRepeatPerAyat,
        positionSeconds: e.positionSeconds,
        sleepTimerEndEpochMs: e.sleepTimerEndEpochMs,
      );

  factory PlayerPreferencesModel.fromJson(Map<String, dynamic> json) {
    final modeName = json['mode'] as String?;
    final mode = PlaybackMode.values.firstWhere(
      (m) => m.name == modeName,
      orElse: () => PlaybackMode.sequentialAyat,
    );
    return PlayerPreferencesModel(
      reciterId: json['reciterId'] as String?,
      speed: (json['speed'] as num?)?.toDouble() ?? 1.0,
      surahId: json['surahId'] as int?,
      ayatNumber: json['ayatNumber'] as int? ?? 1,
      mode: mode,
      memStartAyat: json['memStartAyat'] as int? ?? 1,
      memEndAyat: json['memEndAyat'] as int? ?? 5,
      memRepeatPerAyat: json['memRepeatPerAyat'] as int? ?? 3,
      positionSeconds: json['positionSeconds'] as int? ?? 0,
      sleepTimerEndEpochMs: json['sleepTimerEndEpochMs'] as int?,
    );
  }

  Map<String, dynamic> toJson() => {
    'reciterId': reciterId,
    'speed': speed,
    'surahId': surahId,
    'ayatNumber': ayatNumber,
    'mode': mode.name,
    'memStartAyat': memStartAyat,
    'memEndAyat': memEndAyat,
    'memRepeatPerAyat': memRepeatPerAyat,
    'positionSeconds': positionSeconds,
    'sleepTimerEndEpochMs': sleepTimerEndEpochMs,
  };
}
