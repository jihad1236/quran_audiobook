import '../../../../core/network/api_client.dart';
import '../../domain/entities/random_ayah.dart';

class RandomAyahModel extends RandomAyah {
  const RandomAyahModel({
    required super.arabic,
    required super.translation,
    required super.surahName,
    required super.verseKey,
  });

  factory RandomAyahModel.fromJson(Json json) {
    final verse = Json.from(json['verse'] as Map);
    final surah = Json.from(json['surah'] as Map);
    final translations = verse['translations'] as Map;
    return RandomAyahModel(
      arabic: '${verse['arabic']}',
      translation: '${translations['sahih_international']}',
      surahName: '${surah['name_english']}',
      verseKey: '${verse['verse_key']}',
    );
  }
}
