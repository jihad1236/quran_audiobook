import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/entities/bookmark_entity.dart';
import '../models/bookmark_model.dart';

abstract interface class BookmarksLocalDataSource {
  /// Saved bookmarks, or the first-launch defaults when nothing is saved.
  /// Throws [CacheException] when the saved document is unreadable.
  List<BookmarkModel> read();

  Future<void> write(List<BookmarkEntity> items);
}

class BookmarksLocalDataSourceImpl implements BookmarksLocalDataSource {
  const BookmarksLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  @override
  List<BookmarkModel> read() {
    final raw = _storage.getString(StorageKeys.bookmarks);
    if (raw == null) return defaultBookmarks;
    try {
      return (jsonDecode(raw) as List)
          .map((e) => BookmarkModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const CacheException('Could not read saved bookmarks');
    }
  }

  @override
  Future<void> write(List<BookmarkEntity> items) => _storage.setString(
    StorageKeys.bookmarks,
    jsonEncode(items.map((e) => BookmarkModel.fromEntity(e).toJson()).toList()),
  );

  /// First-launch content.
  static final List<BookmarkModel> defaultBookmarks = [
    BookmarkModel(
      id: 'bm_1',
      surahId: 1,
      surahName: 'Al-Fatihah',
      ayatNumber: 5,
      arabicSnippet: 'إِيَّاكَ نَعْبُدُ وَإِيَّاكَ نَسْتَعِينُ',
      translationSnippet: 'It is You we worship and You we ask for help.',
      createdAt: DateTime(2026, 12, 10),
      note: 'Reflect on reliance upon Allah before starting any work.',
      collectionName: 'Daily Reflection',
    ),
    BookmarkModel(
      id: 'bm_2',
      surahId: 55,
      surahName: 'Ar-Rahman',
      ayatNumber: 5,
      arabicSnippet: 'فَبِأَيِّ آلَاءِ رَبِّكُمَا تُكَذِّبَانِ',
      translationSnippet: 'So which of the favors of your Lord would you deny?',
      createdAt: DateTime(2026, 12, 11),
      note: 'Gratitude reminder.',
      collectionName: 'Gratitude',
    ),
    BookmarkModel(
      id: 'bm_3',
      surahId: 112,
      surahName: 'Al-Ikhlas',
      ayatNumber: 1,
      arabicSnippet: 'قُلْ هُوَ اللَّهُ أَحَدٌ',
      translationSnippet: 'Say, "He is Allah, [who is] One,',
      createdAt: DateTime(2026, 12, 12),
      collectionName: 'Memorization',
    ),
  ];
}
