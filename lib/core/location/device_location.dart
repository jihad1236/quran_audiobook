import 'dart:convert';

import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';

import '../../features/explore/domain/entities/prayer_location.dart';
import '../constants/storage_keys.dart';
import '../storage/local_storage.dart';

/// Where the device is and which timezone it is set to.
class DeviceLocation {
  DeviceLocation(this._storage);

  static const name = 'My location';

  final LocalStorage _storage;

  /// The current position, or the last one found when it cannot be read now.
  /// Null when it was never available. [prompt] allows asking for permission.
  Future<PrayerLocation?> current({bool prompt = true}) async {
    try {
      final here = await _read(prompt);
      if (here != null) {
        await _storage.setString(
          StorageKeys.location,
          jsonEncode([here.lat, here.lng, here.timezone]),
        );
        return here;
      }
    } catch (_) {
      // Location is off, unsupported or timed out: use the last one.
    }
    final raw = _storage.getString(StorageKeys.location);
    if (raw == null) return null;
    final [num lat, num lng, String zone] = jsonDecode(raw) as List;
    return PrayerLocation(name, lat.toDouble(), lng.toDouble(), zone);
  }

  Future<PrayerLocation?> _read(bool prompt) async {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied && prompt) {
      permission = await Geolocator.requestPermission();
    }
    if (permission != LocationPermission.whileInUse &&
        permission != LocationPermission.always) {
      return null;
    }
    // Without [prompt] nothing may pop up, so only the known position is read:
    // asking for a fresh one can open the system's location accuracy dialog.
    Position? position;
    if (prompt) {
      try {
        position = await Geolocator.getCurrentPosition(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.low,
            timeLimit: Duration(seconds: 10),
          ),
        );
      } catch (_) {}
    }
    position ??= await Geolocator.getLastKnownPosition();
    if (position == null) return null;
    final zone = await FlutterTimezone.getLocalTimezone();
    // About 100 m, so small GPS jitter does not count as a new place.
    double round(double v) => (v * 1000).round() / 1000;
    return PrayerLocation(
      name,
      round(position.latitude),
      round(position.longitude),
      zone.identifier,
    );
  }
}
