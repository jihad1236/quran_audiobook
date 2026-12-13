import '../../domain/entities/asma_name_entity.dart';

class AsmaNameModel extends AsmaName {
  const AsmaNameModel({
    required super.number,
    required super.arabic,
    required super.transliteration,
    super.english,
    super.meaning,
  });

  factory AsmaNameModel.fromJson(Map<String, dynamic> json) => AsmaNameModel(
    number: '${json['number'] ?? ''}',
    arabic: '${json['arabic'] ?? ''}',
    transliteration: '${json['transliteration'] ?? ''}',
    english: json['english'] == null ? null : '${json['english']}',
    meaning: json['meaning'] == null ? null : '${json['meaning']}',
  );
}
