import '../../../../core/network/api_client.dart';
import '../../domain/entities/prayer_dashboard.dart';
import '../../domain/entities/prayer_times.dart';
import '../../domain/entities/ramadan_timetable.dart';

Json _map(Object? v) => Json.from(v as Map);

class PrayerTimesModel extends PrayerTimes {
  const PrayerTimesModel({
    required super.times,
    required super.fetchedAt,
    super.datetimes,
    super.nextPrayer,
    super.minutesUntilNext,
  });

  factory PrayerTimesModel.fromJson(Json json, {required DateTime fetchedAt}) {
    final times = _map(json['prayer_times']);
    final status = json['current_status'] == null
        ? null
        : _map(json['current_status']);
    final rawDates = json['prayer_datetimes'] == null
        ? const <String, dynamic>{}
        : _map(json['prayer_datetimes']);
    final datetimes = <String, DateTime>{};
    for (final e in rawDates.entries) {
      final parsed = DateTime.tryParse('${e.value}');
      if (parsed != null) datetimes[e.key] = parsed;
    }
    return PrayerTimesModel(
      times: {for (final e in times.entries) e.key: '${e.value}'},
      datetimes: datetimes,
      // After Isha the API answers "none": tomorrow's Fajr is next.
      nextPrayer: status?['next_prayer'] == 'none'
          ? 'fajr'
          : status?['next_prayer'] as String?,
      minutesUntilNext: (status?['minutes_until_next'] as num?)?.toInt(),
      fetchedAt: fetchedAt,
    );
  }
}

class QiblaModel extends QiblaInfo {
  const QiblaModel({
    required super.direction,
    required super.compassBearing,
    required super.distanceKm,
  });

  factory QiblaModel.fromJson(Json json) => QiblaModel(
    direction: json['qibla_direction'] as num,
    compassBearing: '${json['compass_bearing']}',
    distanceKm: json['distance_km'] as num,
  );
}

class MoonModel extends MoonInfo {
  const MoonModel({
    required super.phase,
    required super.illuminationPct,
    required super.ageDays,
    required super.nextNewMoon,
    super.nextEventName,
    super.nextEventHijriDate,
  });

  /// [moonJson] is the `/moon` payload, [eventsJson] the `/islamic-events`
  /// payload (for the next event line).
  factory MoonModel.fromJson(Json moonJson, Json eventsJson) {
    final m = _map(moonJson['moon']);
    final next = eventsJson['next_event'] == null
        ? null
        : _map(eventsJson['next_event']);
    return MoonModel(
      phase: '${m['phase']}',
      illuminationPct: '${m['illumination_pct']}',
      ageDays: m['age_days'] as num,
      nextNewMoon: '${m['next_new_moon']}',
      nextEventName: next == null ? null : '${next['name']}',
      nextEventHijriDate: next == null ? null : '${next['hijri_date']}',
    );
  }
}

class PrayerDashboardModel extends PrayerDashboard {
  const PrayerDashboardModel({
    required super.prayerTimes,
    required super.qibla,
    required super.moon,
    required super.hijriFormatted,
    required super.gregorianFormatted,
  });

  factory PrayerDashboardModel.fromJson({
    required Json prayer,
    required Json qibla,
    required Json hijri,
    required Json moon,
    required Json events,
    required DateTime fetchedAt,
  }) => PrayerDashboardModel(
    prayerTimes: PrayerTimesModel.fromJson(prayer, fetchedAt: fetchedAt),
    qibla: QiblaModel.fromJson(qibla),
    moon: MoonModel.fromJson(moon, events),
    hijriFormatted: '${_map(hijri['hijri'])['formatted']}',
    gregorianFormatted: '${_map(hijri['gregorian'])['formatted']}',
  );
}

class RamadanDayModel extends RamadanDay {
  const RamadanDayModel({
    required super.day,
    required super.date,
    required super.suhoorEnds,
    required super.iftar,
    super.hijriDate,
    super.third,
    super.fajr,
    super.sunrise,
    super.dhuhr,
    super.asr,
    super.isha,
  });

  factory RamadanDayModel.fromJson(Json json) => RamadanDayModel(
    day: (json['day'] as num).toInt(),
    date: '${json['date']}',
    suhoorEnds: '${json['suhoor_ends']}',
    iftar: '${json['iftar']}',
    hijriDate: '${json['hijri_date'] ?? ''}',
    third: '${json['third'] ?? ''}',
    fajr: '${json['fajr'] ?? ''}',
    sunrise: '${json['sunrise'] ?? ''}',
    dhuhr: '${json['dhuhr'] ?? ''}',
    asr: '${json['asr'] ?? ''}',
    isha: '${json['isha'] ?? ''}',
  );
}

class RamadanTimetableModel extends RamadanTimetable {
  const RamadanTimetableModel({
    required super.hijriYear,
    required super.start,
    required super.end,
    required super.totalDays,
    required super.days,
  });

  factory RamadanTimetableModel.fromJson(Json json) => RamadanTimetableModel(
    hijriYear: (json['hijri_year'] as num).toInt(),
    start: '${json['ramadan_start']}',
    end: '${json['ramadan_end']}',
    totalDays: (json['total_days'] as num).toInt(),
    days: [
      for (final d in json['days'] as List) RamadanDayModel.fromJson(_map(d)),
    ],
  );
}
