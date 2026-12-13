import 'dart:convert';

import '../../../../core/constants/storage_keys.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../models/app_settings_model.dart';

abstract interface class SettingsLocalDataSource {
  /// Saved settings, or defaults when nothing is stored. Synchronous.
  AppSettingsModel read();

  Future<void> write(AppSettingsModel settings);
}

class SettingsLocalDataSourceImpl implements SettingsLocalDataSource {
  const SettingsLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  @override
  AppSettingsModel read() {
    final raw = _storage.getString(StorageKeys.settings);
    if (raw == null || raw.isEmpty) return const AppSettingsModel();
    try {
      return AppSettingsModel.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      throw const CacheException('Saved settings are corrupted');
    }
  }

  @override
  Future<void> write(AppSettingsModel settings) =>
      _storage.setString(StorageKeys.settings, jsonEncode(settings.toJson()));
}
