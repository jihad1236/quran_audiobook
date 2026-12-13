import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../domain/entities/memorization_entity.dart';
import '../models/memorization_model.dart';

abstract interface class MemorizationLocalDataSource {
  /// Saved plans, or the first-launch defaults when nothing is saved.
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
    if (raw == null) return defaultPlans;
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

  /// First-launch content.
  static final List<MemorizationModel> defaultPlans = [
    MemorizationModel(
      id: 'mem_1',
      surahId: 1,
      surahName: 'Al-Fatihah',
      startAyat: 1,
      endAyat: 7,
      status: MemorizationStatus.memorized,
      repeatCount: 3,
      updatedAt: DateTime(2026, 12, 9),
    ),
    MemorizationModel(
      id: 'mem_2',
      surahId: 112,
      surahName: 'Al-Ikhlas',
      startAyat: 1,
      endAyat: 4,
      status: MemorizationStatus.practicing,
      repeatCount: 5,
      updatedAt: DateTime(2026, 12, 11),
    ),
    MemorizationModel(
      id: 'mem_3',
      surahId: 67,
      surahName: 'Al-Mulk',
      startAyat: 1,
      endAyat: 5,
      status: MemorizationStatus.learning,
      repeatCount: 3,
      updatedAt: DateTime(2026, 12, 12),
    ),
  ];
}
