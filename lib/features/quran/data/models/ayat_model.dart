import '../../domain/entities/ayat_entity.dart';

class AyatModel extends AyatEntity {
  const AyatModel({
    required super.id,
    required super.surahId,
    required super.ayatNumber,
    required super.arabicText,
    required super.transliteration,
    required super.englishTranslation,
    required super.banglaTranslation,
    super.juzNumber,
    super.pageNumber,
    super.sajdahInfo,
    super.durationSeconds,
    super.tafsirText,
    super.tafsirSource,
    super.audioUrl,
  });

  AyatModel withAudioUrl(String url) => AyatModel(
    id: id,
    surahId: surahId,
    ayatNumber: ayatNumber,
    arabicText: arabicText,
    transliteration: transliteration,
    englishTranslation: englishTranslation,
    banglaTranslation: banglaTranslation,
    juzNumber: juzNumber,
    pageNumber: pageNumber,
    sajdahInfo: sajdahInfo,
    durationSeconds: durationSeconds,
    tafsirText: tafsirText,
    tafsirSource: tafsirSource,
    audioUrl: url,
  );

  /// Cache form. The audio URL is reciter-specific and cached separately.
  Map<String, dynamic> toJson() => {
    'id': id,
    'surahId': surahId,
    'n': ayatNumber,
    'ar': arabicText,
    'tr': transliteration,
    'en': englishTranslation,
    'bn': banglaTranslation,
    'juz': juzNumber,
    'page': pageNumber,
    'sajdah': sajdahInfo,
    'dur': durationSeconds,
  };

  factory AyatModel.fromJson(Map<String, dynamic> j) => AyatModel(
    id: j['id'] as int,
    surahId: j['surahId'] as int,
    ayatNumber: j['n'] as int,
    arabicText: j['ar'] as String,
    transliteration: j['tr'] as String,
    englishTranslation: j['en'] as String,
    banglaTranslation: j['bn'] as String,
    juzNumber: (j['juz'] as int?) ?? 1,
    pageNumber: (j['page'] as int?) ?? 1,
    sajdahInfo: j['sajdah'] as String?,
    durationSeconds: (j['dur'] as int?) ?? 8,
  );

  /// One verse of `/quran/surah/{n}`.
  factory AyatModel.fromVerse(int surahId, Map<String, dynamic> v) {
    final tr = (v['translations'] as Map?)?.cast<String, dynamic>() ?? {};
    final audio = v['audio'];
    final n = v['ayah'] as int;
    return AyatModel(
      id: surahId * 1000 + n,
      surahId: surahId,
      ayatNumber: n,
      arabicText: v['arabic'] as String,
      transliteration: (v['transliteration'] as String?) ?? '',
      englishTranslation:
          (tr['sahih_international'] ?? v['translation'] ?? '') as String,
      banglaTranslation: (tr['bengali'] ?? '') as String,
      audioUrl: audio is Map ? (audio['ayah_audio'] as String?) ?? '' : '',
    );
  }

  /// One hit of `/quran/search`.
  factory AyatModel.fromSearchHit(Map<String, dynamic> r) {
    final s = r['surah_number'] as int;
    final n = r['ayah'] as int;
    return AyatModel(
      id: s * 1000 + n,
      surahId: s,
      ayatNumber: n,
      arabicText: r['arabic'] as String,
      transliteration: (r['transliteration'] as String?) ?? '',
      englishTranslation: (r['translation'] as String?) ?? '',
      banglaTranslation: '',
    );
  }

  /// Isolate-friendly parser for `/quran/surah/{n}`.
  static List<AyatModel> parseVerses((int, List<dynamic>) args) {
    final (surahId, raw) = args;
    return raw
        .cast<Map<String, dynamic>>()
        .map((v) => AyatModel.fromVerse(surahId, v))
        .toList(growable: false);
  }
}
