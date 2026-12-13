import '../../domain/entities/player_preferences.dart';

class PlayerPreferencesModel extends PlayerPreferences {
  const PlayerPreferencesModel({
    super.reciterId,
    super.speed,
    super.surahId,
    super.ayatNumber,
  });

  factory PlayerPreferencesModel.fromEntity(PlayerPreferences e) =>
      PlayerPreferencesModel(
        reciterId: e.reciterId,
        speed: e.speed,
        surahId: e.surahId,
        ayatNumber: e.ayatNumber,
      );

  factory PlayerPreferencesModel.fromJson(Map<String, dynamic> json) =>
      PlayerPreferencesModel(
        reciterId: json['reciterId'] as String?,
        speed: (json['speed'] as num?)?.toDouble() ?? 1.0,
        surahId: json['surahId'] as int?,
        ayatNumber: json['ayatNumber'] as int? ?? 1,
      );

  Map<String, dynamic> toJson() => {
    'reciterId': reciterId,
    'speed': speed,
    'surahId': surahId,
    'ayatNumber': ayatNumber,
  };
}
