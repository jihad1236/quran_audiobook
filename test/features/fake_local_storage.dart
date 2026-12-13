import 'package:quran_audiobook/core/storage/local_storage.dart';

/// In-memory [LocalStorage] for hermetic data-source tests.
class FakeLocalStorage implements LocalStorage {
  FakeLocalStorage([Map<String, String>? initial]) : data = {...?initial};

  final Map<String, String> data;

  @override
  String? getString(String key) => data[key];

  @override
  Future<void> setString(String key, String value) async => data[key] = value;

  @override
  Future<void> remove(String key) async => data.remove(key);
}
