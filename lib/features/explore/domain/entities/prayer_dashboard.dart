import 'package:equatable/equatable.dart';

import 'prayer_times.dart';

class QiblaInfo extends Equatable {
  const QiblaInfo({
    required this.direction,
    required this.compassBearing,
    required this.distanceKm,
  });

  /// Degrees from true north.
  final num direction;
  final String compassBearing;
  final num distanceKm;

  @override
  List<Object?> get props => [direction, compassBearing, distanceKm];
}

class MoonInfo extends Equatable {
  const MoonInfo({
    required this.phase,
    required this.illuminationPct,
    required this.ageDays,
    required this.nextNewMoon,
    this.nextEventName,
    this.nextEventHijriDate,
  });

  final String phase;
  final String illuminationPct;
  final num ageDays;
  final String nextNewMoon;
  final String? nextEventName;
  final String? nextEventHijriDate;

  bool get hasNextEvent => nextEventName != null;

  @override
  List<Object?> get props => [
    phase,
    illuminationPct,
    ageDays,
    nextNewMoon,
    nextEventName,
    nextEventHijriDate,
  ];
}

/// Everything the prayer screen shows for one location.
class PrayerDashboard extends Equatable {
  const PrayerDashboard({
    required this.prayerTimes,
    required this.qibla,
    required this.moon,
    required this.hijriFormatted,
    required this.gregorianFormatted,
  });

  final PrayerTimes prayerTimes;
  final QiblaInfo qibla;
  final MoonInfo moon;
  final String hijriFormatted;
  final String gregorianFormatted;

  @override
  List<Object?> get props => [
    prayerTimes,
    qibla,
    moon,
    hijriFormatted,
    gregorianFormatted,
  ];
}
