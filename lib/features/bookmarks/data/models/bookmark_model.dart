import '../../domain/entities/bookmark_entity.dart';

class BookmarkModel extends BookmarkEntity {
  const BookmarkModel({
    required super.id,
    required super.surahId,
    required super.surahName,
    required super.ayatNumber,
    required super.arabicSnippet,
    required super.translationSnippet,
    required super.createdAt,
    super.note,
    super.collectionName,
  });

  factory BookmarkModel.fromEntity(BookmarkEntity e) => BookmarkModel(
    id: e.id,
    surahId: e.surahId,
    surahName: e.surahName,
    ayatNumber: e.ayatNumber,
    arabicSnippet: e.arabicSnippet,
    translationSnippet: e.translationSnippet,
    createdAt: e.createdAt,
    note: e.note,
    collectionName: e.collectionName,
  );

  factory BookmarkModel.fromJson(Map<String, dynamic> json) => BookmarkModel(
    id: json['id'] as String,
    surahId: json['surahId'] as int,
    surahName: json['surahName'] as String,
    ayatNumber: json['ayatNumber'] as int,
    arabicSnippet: json['arabicSnippet'] as String,
    translationSnippet: json['translationSnippet'] as String,
    createdAt: DateTime.parse(json['createdAt'] as String),
    note: json['note'] as String? ?? '',
    collectionName: json['collectionName'] as String? ?? 'Favorites',
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'surahId': surahId,
    'surahName': surahName,
    'ayatNumber': ayatNumber,
    'arabicSnippet': arabicSnippet,
    'translationSnippet': translationSnippet,
    'createdAt': createdAt.toIso8601String(),
    'note': note,
    'collectionName': collectionName,
  };
}
