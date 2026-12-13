import '../../domain/entities/dua_entity.dart';

class DuaCategoryModel extends DuaCategory {
  const DuaCategoryModel({
    required super.id,
    required super.name,
    required super.count,
  });

  factory DuaCategoryModel.fromJson(Map<String, dynamic> json) =>
      DuaCategoryModel(
        id: '${json['id']}',
        name: '${json['name'] ?? ''}',
        count: (json['count'] as num?)?.toInt() ?? 0,
      );
}

class DuaModel extends Dua {
  const DuaModel({
    required super.title,
    required super.arabic,
    required super.transliteration,
    required super.translation,
    super.source,
  });

  factory DuaModel.fromJson(Map<String, dynamic> json) => DuaModel(
    title: '${json['title'] ?? ''}',
    arabic: '${json['arabic'] ?? ''}',
    transliteration: '${json['transliteration'] ?? ''}',
    translation: '${json['translation'] ?? ''}',
    source: json['source'] == null ? null : '${json['source']}',
  );
}
