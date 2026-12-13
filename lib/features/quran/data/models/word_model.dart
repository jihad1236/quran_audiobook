import '../../domain/entities/word_entity.dart';

class WordModel extends WordEntity {
  const WordModel({
    required super.arabic,
    required super.transliteration,
    required super.translation,
  });

  factory WordModel.fromJson(Map<String, dynamic> w) => WordModel(
    arabic: '${w['arabic'] ?? ''}',
    transliteration: '${(w['transliteration'] as Map?)?['text'] ?? ''}',
    translation: '${w['translation'] ?? ''}',
  );
}
