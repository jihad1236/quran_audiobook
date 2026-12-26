import 'package:cloud_firestore/cloud_firestore.dart';

/// Documents of one user collection, keyed by document id.
typedef CloudDocs = Map<String, Map<String, dynamic>>;

/// Per-user storage: `users/{uid}/{collection}/{id}`.
abstract interface class CloudStore {
  /// Reads from the server. Throws when it cannot be reached, so that an
  /// offline device is never mistaken for an empty account.
  Future<CloudDocs> read(String uid, String collection);

  /// Queues [docs] for writing; with [mirror] every other document in the
  /// collection is deleted. Completes once queued; `ack` completes when the
  /// server has accepted the write (which may be much later when offline).
  Future<({Future<void> ack})> write(
    String uid,
    String collection,
    CloudDocs docs, {
    bool mirror = false,
  });
}

class FirestoreCloudStore implements CloudStore {
  /// [database] is resolved lazily: Firebase is absent on web and desktop.
  FirestoreCloudStore(this._database);

  final FirebaseFirestore Function() _database;

  /// Firestore rejects batches with more than 500 operations.
  static const _batchLimit = 450;

  CollectionReference<Map<String, dynamic>> _collection(String uid, String c) =>
      _database().collection('users').doc(uid).collection(c);

  @override
  Future<CloudDocs> read(String uid, String collection) async {
    final result = await _collection(uid, collection)
        .get(const GetOptions(source: Source.server))
        .timeout(const Duration(seconds: 20));
    return {for (final doc in result.docs) doc.id: doc.data()};
  }

  @override
  Future<({Future<void> ack})> write(
    String uid,
    String collection,
    CloudDocs docs, {
    bool mirror = false,
  }) async {
    final ref = _collection(uid, collection);
    final operations = <void Function(WriteBatch)>[
      for (final entry in docs.entries)
        (batch) => batch.set(ref.doc(entry.key), entry.value),
    ];
    if (mirror) {
      // The cache holds everything read or written here, and works offline.
      final cached = await ref.get(const GetOptions(source: Source.cache));
      for (final doc in cached.docs) {
        if (!docs.containsKey(doc.id)) {
          operations.add((batch) => batch.delete(doc.reference));
        }
      }
    }
    final commits = <Future<void>>[];
    for (var i = 0; i < operations.length; i += _batchLimit) {
      final batch = _database().batch();
      for (final operation in operations.skip(i).take(_batchLimit)) {
        operation(batch);
      }
      commits.add(batch.commit());
    }
    return (ack: Future.wait(commits).then((_) {}));
  }
}
