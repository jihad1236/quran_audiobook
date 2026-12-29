import '../../domain/entities/hadith_entity.dart';

String? _nonNull(Object? v) => v == null ? null : '$v';

class HadithCollectionModel extends HadithCollection {
  const HadithCollectionModel({
    required super.key,
    required super.name,
    super.author,
    super.reliability,
    super.totalHadiths,
  });

  factory HadithCollectionModel.fromJson(Map<String, dynamic> json) =>
      HadithCollectionModel(
        key: '${json['key']}',
        name: '${json['name'] ?? json['key']}',
        author: _nonNull(json['author']),
        reliability: _nonNull(json['reliability']),
        totalHadiths: (json['total_hadiths'] as num?)?.toInt(),
      );
}

class HadithModel extends Hadith {
  const HadithModel({
    required super.collectionName,
    required super.number,
    super.arabic,
    super.english,
    super.bangla,
    super.banglaSource,
    super.grade,
  });

  factory HadithModel.fromJson(Map<String, dynamic> json) => HadithModel(
    collectionName: '${json['collection_name'] ?? ''}',
    number: '${json['hadithnumber'] ?? ''}',
    arabic: _nonNull(json['arabic']),
    english: _nonNull(json['english']),
    bangla: _nonNull(json['bangla']),
    banglaSource: _nonNull(json['bangla_source']),
    grade: _nonNull(json['grade']),
  );

  /// Top-level so it can run in an isolate via `compute`.
  static List<HadithModel> parseList(List<dynamic> raw) => [
    for (final j in raw)
      HadithModel.fromJson(Map<String, dynamic>.from(j as Map)),
  ];
}
