import '../../domain/entities/surah_entity.dart';

class SurahModel extends SurahEntity {
  const SurahModel({
    required super.id,
    required super.nameArabic,
    required super.nameEnglish,
    required super.nameBangla,
    required super.revelationType,
    required super.totalAyat,
    super.description,
    super.isFeatured,
  });

  /// Builds from the UmmahAPI list item; [bundled] supplies the Bangla name
  /// and featured flag the API doesn't have.
  factory SurahModel.fromApi(Map<String, dynamic> j, {SurahEntity? bundled}) =>
      SurahModel(
        id: j['number'] as int,
        nameArabic: j['name_arabic'] as String,
        nameEnglish: j['name_english'] as String,
        nameBangla: bundled?.nameBangla ?? j['name_english'] as String,
        revelationType: j['revelation_place'] == 'madinah'
            ? RevelationType.madani
            : RevelationType.makki,
        totalAyat: j['verses_count'] as int,
        description: (j['name_translation'] as String?) ?? '',
        isFeatured: bundled?.isFeatured ?? false,
      );
}
