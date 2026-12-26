import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:quran_audiobook/core/constants/storage_keys.dart';
import 'package:quran_audiobook/core/sync/cloud_store.dart';
import 'package:quran_audiobook/core/sync/cloud_sync_service.dart';

import '../../features/fake_local_storage.dart';

class FakeCloudStore implements CloudStore {
  final data = <String, CloudDocs>{};
  bool offline = false;

  @override
  Future<CloudDocs> read(String uid, String collection) async {
    if (offline) throw TimeoutException('offline');
    return {...?data['$uid/$collection']};
  }

  @override
  Future<({Future<void> ack})> write(
    String uid,
    String collection,
    CloudDocs docs, {
    bool mirror = false,
  }) async {
    final target = data.putIfAbsent('$uid/$collection', () => {});
    if (mirror) target.clear();
    target.addAll(docs);
    return (ack: Future<void>.value());
  }
}

void main() {
  late FakeCloudStore cloud;
  late FakeLocalStorage local;
  late CloudSyncService sync;
  late StreamController<String?> users;

  setUp(() {
    cloud = FakeCloudStore();
    local = FakeLocalStorage();
    sync = CloudSyncService(local: local, cloud: cloud);
    users = StreamController<String?>();
    sync.start(users.stream);
  });
  tearDown(() => sync.dispose());

  Future<void> settle() => Future<void>.delayed(Duration.zero);
  Future<void> signIn(String? uid) async {
    users.add(uid);
    for (var i = 0; i < 5; i++) {
      await settle();
    }
  }

  String bookmarks(List<String> ids) => jsonEncode([
    for (final id in ids) {'id': id},
  ]);
  List<Object?> localIds() => [
    for (final b
        in jsonDecode(local.data[StorageKeys.bookmarks] ?? '[]') as List)
      (b as Map)['id'],
  ];
  Iterable<String> cloudIds(String uid) => cloud.data['$uid/bookmarks']!.keys;

  test('guest data stays on the device', () async {
    await signIn(null);
    await sync.setString(StorageKeys.bookmarks, bookmarks(['a']));
    await sync.flush();
    expect(cloud.data, isEmpty);
  });

  test(
    'sign-up uploads guest data, sign-out removes it, login restores',
    () async {
      await sync.setString(StorageKeys.bookmarks, bookmarks(['a']));
      await signIn('u1');
      expect(cloudIds('u1'), ['a']);

      await signIn(null);
      expect(local.data[StorageKeys.bookmarks], isNull);

      await signIn('u1');
      expect(localIds(), ['a']);
    },
  );

  test('login merges guest data into an existing account', () async {
    await sync.setString(StorageKeys.bookmarks, bookmarks(['a']));
    await signIn('u1');
    await signIn(null);
    await sync.setString(StorageKeys.bookmarks, bookmarks(['b']));
    await signIn('u1');
    expect(localIds(), ['b', 'a']);
    expect(cloudIds('u1'), unorderedEquals(['a', 'b']));
  });

  test('accounts do not see each other', () async {
    await sync.setString(StorageKeys.bookmarks, bookmarks(['a']));
    await signIn('u1');
    await signIn('u2');
    expect(localIds(), isEmpty);
    expect(cloud.data['u2/bookmarks'], isNull);
  });

  test('deleting the last item reaches the cloud', () async {
    await sync.setString(StorageKeys.bookmarks, bookmarks(['a']));
    await signIn('u1');
    await sync.setString(StorageKeys.bookmarks, bookmarks([]));
    await sync.flush();
    expect(cloudIds('u1'), isEmpty);
  });

  test('offline sign-in keeps local data and uploads on retry', () async {
    cloud.offline = true;
    await sync.setString(StorageKeys.bookmarks, bookmarks(['a']));
    await signIn('u1');
    expect(cloud.data, isEmpty);
    expect(localIds(), ['a']);

    cloud.offline = false;
    await sync.retry();
    expect(cloudIds('u1'), ['a']);
  });

  test('goals split into daily goals, listening and reading history', () async {
    final goals = jsonEncode({
      'goals': <Object>[],
      'readingProgress': {'surahId': 2, 'ayatNumber': 5},
      'weeklyListeningMinutes': {'2026-12-26': 7},
      'lastActiveDate': '2026-12-26',
    });
    await sync.setString(StorageKeys.goals, goals);
    await signIn('u1');
    expect(cloud.data['u1/daily_goals'], contains('current'));
    expect(cloud.data['u1/listening_history']!['2026-12-26'], {'minutes': 7});
    expect(cloud.data['u1/reading_history']!['2']!['ayatNumber'], 5);

    await signIn(null);
    await signIn('u1');
    expect(jsonDecode(local.data[StorageKeys.goals]!), jsonDecode(goals));
  });
}
