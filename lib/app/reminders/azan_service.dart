import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../core/constants/storage_keys.dart';
import '../../core/location/device_location.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_endpoints.dart';
import '../../core/storage/local_storage.dart';
import '../../features/explore/domain/entities/prayer_location.dart';
import '../../features/explore/domain/entities/prayer_query.dart';

/// Downloads prayer times and hands them to the Android alarm scheduler, which
/// plays the azan even when the app is closed.
class AzanService extends ChangeNotifier {
  AzanService(
    this._api,
    this._storage, {
    DateTime Function()? clock,
    Future<PrayerLocation?> Function()? locate,
  }) : _clock = clock ?? DateTime.now,
       _locate = locate {
    _restore();
  }

  static const prayers = ['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'];
  static const channel = MethodChannel('quran_audiobook/azan');

  static bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  final ApiClient _api;
  final LocalStorage _storage;
  final DateTime Function() _clock;
  final Future<PrayerLocation?> Function()? _locate;

  bool _enabled = false;
  Set<String> _selected = prayers.toSet();
  PrayerQuery _query = PrayerQuery.initial;
  String? _problem;
  int _request = 0;
  bool _ramadan = false;
  PrayerQuery _ramadanQuery = PrayerQuery.initial;

  /// Whether Sehri and Iftar call the azan through Ramadan.
  bool get ramadanEnabled => _ramadan;
  PrayerQuery get ramadanQuery => _ramadanQuery;

  bool get enabled => _enabled;
  Set<String> get selected => _selected;
  PrayerQuery get query => _query;

  /// Why the alarms are not (fully) set, or null when all is well.
  String? get problem => _problem;

  Future<void> enable(PrayerQuery query) async {
    _enabled = true;
    _query = query;
    await _save();
    await channel.invokeMethod<void>('requestPermissions');
    await sync();
  }

  Future<void> disable() async {
    _request++;
    _enabled = false;
    _problem = null;
    await _save();
    await _rearm();
  }

  /// Arms every Sehri and Iftar of the current or coming Ramadan.
  Future<void> enableRamadan(PrayerQuery query) async {
    _ramadan = true;
    _ramadanQuery = query;
    await _save();
    await channel.invokeMethod<void>('requestPermissions');
    await sync();
  }

  Future<void> disableRamadan() async {
    _request++;
    _ramadan = false;
    _problem = null;
    await _save();
    await _rearm();
  }

  /// Keeps whatever is still switched on; cancels everything otherwise.
  Future<void> _rearm() async {
    if (_enabled || _ramadan) {
      await sync();
    } else {
      await channel.invokeMethod<void>('cancel');
    }
  }

  Future<void> useQuery(PrayerQuery query) async {
    if (query == _query) return;
    _query = query;
    await _save();
    await sync();
  }

  Future<void> togglePrayer(String prayer) async {
    _selected = _selected.contains(prayer)
        ? ({..._selected}..remove(prayer))
        : {..._selected, prayer};
    await _save();
    await sync();
  }

  /// Re-arms the azan alarms from this month and the next, and the whole of
  /// Ramadan. Offline, the schedule already stored on the Android side stays.
  Future<void> sync() async {
    if (!_enabled && !_ramadan) return;
    final ticket = ++_request;
    String? problem;
    try {
      // Follows the user when the alarms are set for the device's position.
      if ([_query, _ramadanQuery].any(_followsDevice)) {
        final here = await _locate?.call();
        if (ticket != _request) return;
        if (here != null) {
          if (_followsDevice(_query)) {
            _query = _query.copyWith(location: here);
          }
          if (_followsDevice(_ramadanQuery)) {
            _ramadanQuery = _ramadanQuery.copyWith(location: here);
          }
          await _save();
        }
      }
      final now = _clock();
      // Keyed by instant: Sehri is Fajr and Iftar is Maghrib, so during
      // Ramadan they replace the prayer alarm instead of doubling it.
      final alarms = <Object, Map<String, Object>>{};
      void add(List<Map<String, Object>> found) {
        for (final alarm in found) {
          alarms[alarm['at']!] = alarm;
        }
      }

      if (_enabled) {
        for (var i = 0; i < 2; i++) {
          final month = DateTime(now.year, now.month + i);
          add(alarmsFrom(await _month(_query, month), _selected, now));
        }
      }
      if (_ramadan) add(await _ramadanAlarms(now));
      if (ticket != _request) return;
      // The Android side expects the alarms in time order.
      final schedule = alarms.values.toList()
        ..sort((a, b) => (a['at']! as int).compareTo(b['at']! as int));
      await channel.invokeMethod<void>('schedule', jsonEncode(schedule));
      final allowed = await channel.invokeMethod<bool>('canScheduleExact');
      if (allowed != true) {
        problem = 'Allow "Alarms & reminders" for this app to hear the azan.';
      } else if (await channel.invokeMethod<bool>('canNotify') == false) {
        problem = 'Allow notifications for this app to get the Stop button.';
      }
    } catch (_) {
      problem = 'Could not update prayer times. Check your connection.';
    }
    if (ticket != _request) return;
    _problem = problem;
    notifyListeners();
  }

  static bool _followsDevice(PrayerQuery q) =>
      q.location.name == DeviceLocation.name;

  Map<String, Object> _params(PrayerQuery q) => {
    'lat': q.location.lat,
    'lng': q.location.lng,
    'timezone': q.location.timezone,
    'method': q.method,
    'madhab': q.madhab,
  };

  Future<Json> _month(PrayerQuery q, DateTime month) => _api.getJson(
    ApiEndpoints.prayerTimesMonth,
    query: {..._params(q), 'month': month.month, 'year': month.year},
  );

  /// Sehri and Iftar of this year's Ramadan, or of next year's once it is over.
  Future<List<Map<String, Object>>> _ramadanAlarms(DateTime now) async {
    final today = now.toIso8601String().substring(0, 10);
    var dates = <String>{};
    for (final year in [now.year, now.year + 1]) {
      final data = await _api.getJson(
        ApiEndpoints.ramadan(year),
        query: _params(_ramadanQuery),
      );
      dates = {for (final d in data['days'] as List) '${(d as Map)['date']}'};
      if (dates.any((d) => d.compareTo(today) >= 0)) break;
    }
    // The month endpoint gives the times with their UTC offset.
    final months = {for (final d in dates) d.substring(0, 7)};
    return [
      for (final month in months)
        ...ramadanAlarmsFrom(
          await _month(_ramadanQuery, DateTime.parse('$month-01')),
          dates,
          now,
        ),
    ];
  }

  /// Future Sehri (Fajr) and Iftar (Maghrib) instants on the Ramadan [dates].
  @visibleForTesting
  static List<Map<String, Object>> ramadanAlarmsFrom(
    Json data,
    Set<String> dates,
    DateTime now,
  ) => [
    for (final day in data['days'] as List)
      if (dates.contains((day as Map)['date']))
        for (final (name, prayer) in [('sehri', 'fajr'), ('iftar', 'maghrib')])
          if (DateTime.tryParse('${day['prayer_datetimes']?[prayer]}')
              case final at? when at.isAfter(now))
            {'prayer': name, 'at': at.millisecondsSinceEpoch},
  ];

  /// Future alarm instants in a `/prayer-times/month` payload.
  @visibleForTesting
  static List<Map<String, Object>> alarmsFrom(
    Json data,
    Set<String> selected,
    DateTime now,
  ) => [
    for (final day in data['days'] as List)
      for (final prayer in prayers)
        if (selected.contains(prayer))
          if (DateTime.tryParse('${(day as Map)['prayer_datetimes']?[prayer]}')
              case final at? when at.isAfter(now))
            {'prayer': prayer, 'at': at.millisecondsSinceEpoch},
  ];

  void _restore() {
    final raw = _storage.getString(StorageKeys.azan);
    if (raw == null) return;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    _enabled = json['enabled'] as bool;
    _selected = {...(json['prayers'] as List).cast<String>()};
    _query = _queryFrom(json);
    if (json['ramadan'] case final Map<String, dynamic> ramadan) {
      _ramadan = ramadan['enabled'] as bool;
      _ramadanQuery = _queryFrom(ramadan);
    }
  }

  static PrayerQuery _queryFrom(Map<String, dynamic> json) => PrayerQuery(
    location: json['city'] == DeviceLocation.name
        ? PrayerLocation(
            DeviceLocation.name,
            (json['lat'] as num).toDouble(),
            (json['lng'] as num).toDouble(),
            json['timezone'] as String,
          )
        : prayerLocations.firstWhere(
            (l) => l.name == json['city'],
            orElse: () => prayerLocations.first,
          ),
    method: json['method'] as String,
    madhab: json['madhab'] as String,
  );

  static Map<String, Object> _queryJson(PrayerQuery q) => {
    'city': q.location.name,
    'lat': q.location.lat,
    'lng': q.location.lng,
    'timezone': q.location.timezone,
    'method': q.method,
    'madhab': q.madhab,
  };

  Future<void> _save() async {
    notifyListeners();
    await _storage.setString(
      StorageKeys.azan,
      jsonEncode({
        'enabled': _enabled,
        'prayers': _selected.toList(),
        ..._queryJson(_query),
        'ramadan': {'enabled': _ramadan, ..._queryJson(_ramadanQuery)},
      }),
    );
  }
}
