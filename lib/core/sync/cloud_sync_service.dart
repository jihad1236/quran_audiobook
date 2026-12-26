import 'dart:async';
import 'dart:convert';

import '../storage/local_storage.dart';
import '../utils/logger.dart';
import 'cloud_store.dart';
import 'sync_sections.dart';

/// Keeps the signed-in user's local data and Firestore in step.
///
/// Local storage stays the source the app reads from. Guests never touch the
/// cloud. Signing in adopts the account (merging any guest data into it),
/// later writes are pushed up, and signing out removes the personal data from
/// the device.
class CloudSyncService implements LocalStorage {
  CloudSyncService({
    required this._local,
    required this._cloud,
    this.sections = syncSections,
    this.delay = const Duration(seconds: 3),
  });

  /// Which account the device's data belongs to; unset for guest data.
  static const ownerKey = 'sync_owner_v1';

  /// Keys changed locally but not yet accepted by the server.
  static const dirtyKey = 'sync_dirty_v1';

  static const _state = 'sync_state';

  final LocalStorage _local;
  final CloudStore _cloud;
  final List<SyncSection> sections;
  final Duration delay;

  final _replaced = StreamController<void>.broadcast();
  final _revisions = <String, int>{};
  StreamSubscription<String?>? _subscription;
  Future<void> _queue = Future.value();
  Timer? _timer;
  String? _uid;
  bool _paused = false;

  /// Emits when stored data was replaced and must be read again.
  Stream<void> get dataReplaced => _replaced.stream;

  /// Follows the signed-in user id (null for guests).
  void start(Stream<String?> userIds) {
    _subscription ??= userIds.distinct().listen((uid) {
      _uid = uid;
      retry();
    });
  }

  /// Runs the account hand-over again, e.g. after an offline sign-in.
  Future<void> retry() => _queue = _queue
      .then((_) => _reconcile(_uid))
      .catchError((Object e) => logDebug('cloud sync failed: $e'));

  /// Stops all uploads, so nothing is written back while the account is deleted.
  Future<void> pause() async {
    _paused = true;
    _timer?.cancel();
    _timer = null;
    await _queue;
  }

  /// Uploads again. With [restore] the account survived a partial deletion, so
  /// everything on this device is sent back.
  Future<void> resume({bool restore = false}) async {
    _paused = false;
    if (restore && _uid != null && _local.getString(ownerKey) == _uid) {
      await _setDirty({for (final section in sections) section.key});
    }
    await retry();
  }

  @override
  String? getString(String key) => _local.getString(key);

  @override
  Future<void> setString(String key, String value) async {
    await _local.setString(key, value);
    await _changed(key);
  }

  @override
  Future<void> remove(String key) => _local.remove(key);

  Future<void> _changed(String key) async {
    if (!sections.any((s) => s.key == key)) return;
    _revisions[key] = (_revisions[key] ?? 0) + 1;
    // Guest data is not tracked: it is merged as a whole on sign-in.
    if (_local.getString(ownerKey) == null) return;
    await _setDirty(_dirty..add(key));
    // Throttled, not debounced: playback writes every few seconds.
    _timer ??= Timer(delay, flush);
  }

  /// Queues every unsent change now, without waiting for the server.
  Future<void> flush() async {
    _timer?.cancel();
    _timer = null;
    final uid = _uid;
    if (_paused || uid == null || _local.getString(ownerKey) != uid) return;
    for (final section in sections) {
      if (_dirty.contains(section.key)) await _push(uid, section);
    }
  }

  Future<void> _push(String uid, SyncSection section) async {
    final value = _local.getString(section.key);
    if (value == null) return;
    final revision = _revisions[section.key];
    try {
      final data = await section.push(_cloud, uid, value);
      final marker = await _cloud.write(uid, _state, {
        section.key: {'updatedAt': DateTime.now().toIso8601String()},
      });
      unawaited(
        Future.wait([data.ack, marker.ack])
            .then((_) async {
              if (_uid == uid && _revisions[section.key] == revision) {
                await _setDirty(_dirty..remove(section.key));
              }
            })
            .catchError((Object e) => logDebug('${section.key} not saved: $e')),
      );
    } catch (e) {
      logDebug('${section.key} not saved: $e'); // stays dirty, retried later
    }
  }

  Future<void> _reconcile(String? uid) async {
    if (uid != _uid) return; // a newer auth change is already queued
    final owner = _local.getString(ownerKey);
    if (owner != null && owner != uid) await _clearPersonalData();
    if (uid == null) return;

    // Which sections this account has ever saved. Throws when offline.
    final saved = (await _cloud.read(uid, _state)).keys.toSet();
    var replaced = false;
    for (final section in sections) {
      final key = section.key;
      final returning = _local.getString(ownerKey) == uid;
      // Unsent changes from this device are newer than the cloud.
      final localWins = returning && _dirty.contains(key);
      final cloud = saved.contains(key) && !localWins
          ? await section.pull(_cloud, uid)
          : null;
      if (uid != _uid) return;

      final local = _local.getString(key);
      if (cloud == null) {
        if (local != null && (!returning || localWins)) {
          await _setDirty(_dirty..add(key));
        }
        continue;
      }
      final value = returning || local == null
          ? cloud
          : section.merge(local, cloud);
      if (value != local) {
        await _local.setString(key, value);
        replaced = true;
      }
      // A merge added guest data that the account does not have yet.
      if (value != cloud) await _setDirty(_dirty..add(key));
    }
    await _local.setString(ownerKey, uid);
    if (replaced) _replaced.add(null);
    await flush();
  }

  Future<void> _clearPersonalData() async {
    _timer?.cancel();
    _timer = null;
    for (final section in sections) {
      if (section.personal) await _local.remove(section.key);
    }
    await _local.remove(dirtyKey);
    await _local.remove(ownerKey);
    _replaced.add(null);
  }

  Set<String> get _dirty {
    final raw = _local.getString(dirtyKey);
    return raw == null ? {} : (jsonDecode(raw) as List).cast<String>().toSet();
  }

  Future<void> _setDirty(Set<String> keys) =>
      _local.setString(dirtyKey, jsonEncode(keys.toList()));

  Future<void> dispose() async {
    _timer?.cancel();
    await _subscription?.cancel();
    await _replaced.close();
  }
}
