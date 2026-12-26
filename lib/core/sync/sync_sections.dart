import 'dart:convert';

import '../constants/storage_keys.dart';
import 'cloud_store.dart';

/// Maps one [StorageKeys] document to its Firestore collections.
/// Values are the JSON strings kept in local storage.
abstract class SyncSection {
  const SyncSection(this.key, {this.personal = true});

  final String key;

  /// Personal data is removed from the device on sign-out; preferences stay.
  final bool personal;

  /// The cloud copy as a local JSON string, or null when there is none.
  Future<String?> pull(CloudStore store, String uid);

  Future<({Future<void> ack})> push(CloudStore store, String uid, String value);

  /// Combines data made as a guest with an existing account's data.
  String merge(String guest, String cloud) => cloud;
}

/// A list of items with an `id`: one document per item.
class ItemsSection extends SyncSection {
  const ItemsSection(super.key, this.collection);

  final String collection;

  static const _order = '_order';

  static String _docId(Object? id) => '$id'.replaceAll('/', '_');

  @override
  Future<String?> pull(CloudStore store, String uid) async {
    final docs = (await store.read(uid, collection)).values.toList()
      ..sort(
        (a, b) => (a[_order] as num? ?? 0).compareTo(b[_order] as num? ?? 0),
      );
    return jsonEncode([
      for (final d in docs) {...d}..remove(_order),
    ]);
  }

  @override
  Future<({Future<void> ack})> push(
    CloudStore store,
    String uid,
    String value,
  ) {
    final items = (jsonDecode(value) as List).cast<Map<String, dynamic>>();
    return store.write(uid, collection, {
      for (final (i, item) in items.indexed)
        _docId(item['id']): {...item, _order: i},
    }, mirror: true);
  }

  @override
  String merge(String guest, String cloud) {
    final cloudItems = (jsonDecode(cloud) as List).cast<Map<String, dynamic>>();
    final ids = {for (final item in cloudItems) item['id']};
    return jsonEncode([
      for (final item in (jsonDecode(guest) as List).cast<Map>())
        if (!ids.contains(item['id'])) item,
      ...cloudItems,
    ]);
  }
}

/// A single JSON object or array stored as one document.
class DocumentSection extends SyncSection {
  const DocumentSection(
    super.key,
    this.collection,
    this.document, {
    super.personal,
  });

  final String collection;
  final String document;

  @override
  Future<String?> pull(CloudStore store, String uid) async {
    final data = (await store.read(uid, collection))[document];
    if (data == null) return null;
    return jsonEncode(data.containsKey('items') ? data['items'] : data);
  }

  @override
  Future<({Future<void> ack})> push(
    CloudStore store,
    String uid,
    String value,
  ) {
    final json = jsonDecode(value);
    return store.write(uid, collection, {
      document: json is Map<String, dynamic> ? json : {'items': json},
    });
  }
}

/// Surah id lists (favorites, recents): merged without duplicates.
class IdListSection extends DocumentSection {
  const IdListSection(String key, String document, {this.limit})
    : super(key, 'library', document);

  final int? limit;

  @override
  String merge(String guest, String cloud) {
    final ids = <Object?>{
      ...jsonDecode(guest) as List,
      ...jsonDecode(cloud) as List,
    }.toList();
    return jsonEncode(limit == null ? ids : ids.take(limit!).toList());
  }
}

/// Goals, streak and reading position in `daily_goals`, with a per-day
/// `listening_history` and a per-surah `reading_history`.
class GoalsSection extends SyncSection {
  const GoalsSection() : super(StorageKeys.goals);

  static const _goals = 'daily_goals';
  static const _listening = 'listening_history';
  static const _reading = 'reading_history';
  static const _weekly = 'weeklyListeningMinutes';

  @override
  Future<String?> pull(CloudStore store, String uid) async {
    final current = (await store.read(uid, _goals))['current'];
    if (current == null) return null;
    final days = await store.read(uid, _listening);
    return jsonEncode({
      ...current,
      _weekly: {for (final day in days.entries) day.key: day.value['minutes']},
    });
  }

  @override
  Future<({Future<void> ack})> push(
    CloudStore store,
    String uid,
    String value,
  ) async {
    final json = jsonDecode(value) as Map<String, dynamic>;
    final weekly = json.remove(_weekly) as Map? ?? const {};
    final position = json['readingProgress'] as Map<String, dynamic>;
    // Histories are only added to: older entries stay in the cloud.
    final writes = [
      await store.write(uid, _goals, {'current': json}),
      await store.write(uid, _listening, {
        for (final day in weekly.entries) '${day.key}': {'minutes': day.value},
      }),
      await store.write(uid, _reading, {
        '${position['surahId']}': {
          ...position,
          'updatedAt': DateTime.now().toIso8601String(),
        },
      }),
    ];
    return (ack: Future.wait([for (final w in writes) w.ack]).then((_) {}));
  }

  /// The more recently active side wins (ties: the account), and each day keeps
  /// its highest listening total.
  @override
  String merge(String guest, String cloud) {
    final a = jsonDecode(guest) as Map<String, dynamic>;
    final b = jsonDecode(cloud) as Map<String, dynamic>;
    final guestIsNewer =
        '${a['lastActiveDate'] ?? ''}'.compareTo(
          '${b['lastActiveDate'] ?? ''}',
        ) >
        0;
    final weekly = <String, num>{};
    for (final side in [a, b]) {
      for (final day in (side[_weekly] as Map? ?? const {}).entries) {
        final minutes = day.value as num;
        final known = weekly['${day.key}'] ?? 0;
        weekly['${day.key}'] = minutes > known ? minutes : known;
      }
    }
    return jsonEncode({...guestIsNewer ? a : b, _weekly: weekly});
  }
}

/// Every collection below `users/{uid}`, removed with the account. The sync
/// markers come first, so an interrupted deletion never reads as emptied data.
const userCollections = [
  'sync_state',
  'bookmarks',
  'memorization',
  'daily_goals',
  'listening_history',
  'reading_history',
  'library',
  'preferences',
];

/// Every piece of user data that follows the account.
const List<SyncSection> syncSections = [
  ItemsSection(StorageKeys.bookmarks, 'bookmarks'),
  ItemsSection(StorageKeys.memorization, 'memorization'),
  GoalsSection(),
  IdListSection(StorageKeys.favoriteSurahs, 'favorites'),
  IdListSection(StorageKeys.recentSurahs, 'recents', limit: 10),
  DocumentSection(
    StorageKeys.settings,
    'preferences',
    'settings',
    personal: false,
  ),
  DocumentSection(StorageKeys.player, 'preferences', 'player', personal: false),
];
