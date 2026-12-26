import '../../../../core/network/api_client.dart';
import '../../../../core/network/api_endpoints.dart';
import '../../domain/entities/prayer_query.dart';
import '../models/prayer_models.dart';

abstract interface class PrayerRemoteDataSource {
  Future<PrayerDashboardModel> fetchDashboard(PrayerQuery query);

  Future<RamadanTimetableModel> fetchRamadan(PrayerQuery query, int year);
}

class PrayerRemoteDataSourceImpl implements PrayerRemoteDataSource {
  PrayerRemoteDataSourceImpl(this._api, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final ApiClient _api;
  final DateTime Function() _clock;

  @override
  Future<PrayerDashboardModel> fetchDashboard(PrayerQuery query) async {
    final loc = query.location;
    final tz = loc.timezone;
    final results = await Future.wait([
      _api.getJson(
        ApiEndpoints.prayerTimes,
        query: {
          'lat': loc.lat,
          'lng': loc.lng,
          'timezone': tz,
          'method': query.method,
          'madhab': query.madhab,
        },
        cache: false,
      ),
      _api.getJson(ApiEndpoints.qibla, query: {'lat': loc.lat, 'lng': loc.lng}),
      _api.getJson(
        ApiEndpoints.todayHijri,
        query: {'timezone': tz},
        cache: false,
      ),
      _api.getJson(ApiEndpoints.moon, query: {'timezone': tz}, cache: false),
      _api.getJson(
        ApiEndpoints.islamicEvents,
        query: {'timezone': tz},
        cache: false,
      ),
    ]);
    return PrayerDashboardModel.fromJson(
      prayer: results[0],
      qibla: results[1],
      hijri: results[2],
      moon: results[3],
      events: results[4],
      fetchedAt: _clock(),
    );
  }

  @override
  Future<RamadanTimetableModel> fetchRamadan(
    PrayerQuery query,
    int year,
  ) async {
    final loc = query.location;
    final data = await _api.getJson(
      ApiEndpoints.ramadan(year),
      query: {
        'lat': loc.lat,
        'lng': loc.lng,
        'timezone': loc.timezone,
        'method': query.method,
        'madhab': query.madhab,
      },
    );
    return RamadanTimetableModel.fromJson(data);
  }
}
