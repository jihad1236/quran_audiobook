import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/entities/bookmark_entity.dart';
import '../models/bookmark_model.dart';

abstract interface class BookmarksLocalDataSource {
  /// Saved bookmarks, or an empty list when nothing is saved yet.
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
    if (raw == null) return const [];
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
}
