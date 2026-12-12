import 'package:equatable/equatable.dart';

class BookmarkModel extends Equatable {
  const BookmarkModel({
    required this.id,
    required this.surahId,
    required this.surahName,
    required this.ayatNumber,
    required this.arabicSnippet,
    required this.translationSnippet,
    required this.createdAt,
    this.note = '',
    this.collectionName = 'Favorites',
  });

  final String id;
  final int surahId;
  final String surahName;
  final int ayatNumber;
  final String arabicSnippet;
  final String translationSnippet;
  final DateTime createdAt;
  final String note;
  final String collectionName;

  BookmarkModel copyWith({String? note, String? collectionName}) =>
      BookmarkModel(
        id: id,
        surahId: surahId,
        surahName: surahName,
        ayatNumber: ayatNumber,
        arabicSnippet: arabicSnippet,
        translationSnippet: translationSnippet,
        createdAt: createdAt,
        note: note ?? this.note,
        collectionName: collectionName ?? this.collectionName,
      );

  @override
  List<Object?> get props => [
    id,
    surahId,
    surahName,
    ayatNumber,
    arabicSnippet,
    translationSnippet,
    createdAt,
    note,
    collectionName,
  ];
}
