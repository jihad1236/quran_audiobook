import '../../domain/entities/tafsir_entity.dart';

class TafsirModel extends TafsirEntity {
  const TafsirModel({required super.sourceKey, required super.text});

  /// `/tafsir/{key}/surah/{s}/ayah/{a}` payload: `{tafsir: {text}}`.
  factory TafsirModel.fromJson(String sourceKey, Map<String, dynamic> j) =>
      TafsirModel(
        sourceKey: sourceKey,
        text: (((j['tafsir'] as Map?)?['text'] as String?) ?? '').trim(),
      );
}
