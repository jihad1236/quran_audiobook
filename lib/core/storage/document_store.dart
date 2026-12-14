import 'package:sembast/sembast.dart';

/// Larger structured persistence (the offline Quran library, caches).
/// JSON-able values only (Map / List / String / num / bool). One collection
/// per kind of document. Works on mobile, desktop and web (IndexedDB).
abstract interface class DocumentStore {
  Future<Object?> read(String collection, String key);

  Future<void> write(String collection, String key, Object value);

  Future<bool> contains(String collection, String key);

  /// Every key stored in [collection].
  Future<List<String>> keys(String collection);

  Future<void> remove(String collection, String key);

  Future<void> clear(String collection);
}

class SembastDocumentStore implements DocumentStore {
  SembastDocumentStore(this._db);

  final Database _db;

  StoreRef<String, Object?> _store(String c) => StoreRef<String, Object?>(c);

  @override
  Future<Object?> read(String collection, String key) =>
      _store(collection).record(key).get(_db);

  @override
  Future<void> write(String collection, String key, Object value) async {
    await _store(collection).record(key).put(_db, value);
  }

  @override
  Future<bool> contains(String collection, String key) =>
      _store(collection).record(key).exists(_db);

  @override
  Future<List<String>> keys(String collection) =>
      _store(collection).findKeys(_db);

  @override
  Future<void> remove(String collection, String key) async {
    await _store(collection).record(key).delete(_db);
  }

  @override
  Future<void> clear(String collection) async {
    await _store(collection).delete(_db);
  }
}
