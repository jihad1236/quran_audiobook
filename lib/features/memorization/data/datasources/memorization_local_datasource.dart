import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/entities/memorization_entity.dart';
import '../models/memorization_model.dart';

abstract interface class MemorizationLocalDataSource {
  /// Saved plans, or an empty list when nothing is saved yet.
  /// Throws [CacheException] when the saved document is unreadable.
  List<MemorizationModel> read();

  Future<void> write(List<MemorizationEntity> items);
}

class MemorizationLocalDataSourceImpl implements MemorizationLocalDataSource {
  const MemorizationLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  @override
  List<MemorizationModel> read() {
    final raw = _storage.getString(StorageKeys.memorization);
    if (raw == null) return const [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => MemorizationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      throw const CacheException('Could not read saved memorization plans');
    }
  }

  @override
  Future<void> write(List<MemorizationEntity> items) => _storage.setString(
    StorageKeys.memorization,
    jsonEncode(
      items.map((e) => MemorizationModel.fromEntity(e).toJson()).toList(),
    ),
  );
}
