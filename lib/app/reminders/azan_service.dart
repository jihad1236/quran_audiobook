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
    await channel.invokeMethod<void>('cancel');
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

  /// Re-arms the alarms from this month and the next. Offline, the schedule
  /// already stored on the Android side stays in place.
  Future<void> sync() async {
    if (!_enabled) return;
    final ticket = ++_request;
    String? problem;
    try {
      // Follows the user when the alarms are set for the device's position.
      if (_query.location.name == DeviceLocation.name) {
        final here = await _locate?.call();
        if (ticket != _request) return;
        if (here != null && here != _query.location) {
          _query = _query.copyWith(location: here);
          await _save();
        }
      }
      final now = _clock();
      final months = [
        DateTime(now.year, now.month),
        DateTime(now.year, now.month + 1),
      ];
      final schedule = <Map<String, Object>>[];
      for (final month in months) {
        final data = await _api.getJson(
          ApiEndpoints.prayerTimesMonth,
          query: {
            'lat': _query.location.lat,
            'lng': _query.location.lng,
            'timezone': _query.location.timezone,
            'method': _query.method,
            'madhab': _query.madhab,
            'month': month.month,
            'year': month.year,
          },
        );
        schedule.addAll(alarmsFrom(data, _selected, now));
      }
      if (ticket != _request) return;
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
    _query = PrayerQuery(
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
  }

  Future<void> _save() async {
    notifyListeners();
    await _storage.setString(
      StorageKeys.azan,
      jsonEncode({
        'enabled': _enabled,
        'prayers': _selected.toList(),
        'city': _query.location.name,
        'lat': _query.location.lat,
        'lng': _query.location.lng,
        'timezone': _query.location.timezone,
        'method': _query.method,
        'madhab': _query.madhab,
      }),
    );
  }
}
