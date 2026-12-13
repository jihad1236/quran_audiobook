import '../../domain/entities/reciter_entity.dart';

class ReciterModel extends ReciterEntity {
  const ReciterModel({
    required super.id,
    required super.name,
    required super.style,
    required super.description,
    super.audioFormat,
    super.supportedSurahsCount,
    super.isFavorite,
  });

  factory ReciterModel.fromApi(Map<String, dynamic> j) => ReciterModel(
    id: '${j['id']}',
    name: j['name'] as String,
    style: (j['style'] as String?) ?? 'Murattal',
    description: (j['name_arabic'] as String?) ?? '',
    audioFormat: 'MP3 • Ayat-by-Ayat',
  );
}
