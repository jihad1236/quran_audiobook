import 'package:equatable/equatable.dart';

/// Today's schedule plus the next-prayer status, with the countdown maths.
class PrayerTimes extends Equatable {
  const PrayerTimes({
    required this.times,
    required this.fetchedAt,
    this.datetimes = const {},
    this.nextPrayer,
    this.minutesUntilNext,
  });

  /// Display order of the schedule rows.
  static const order = ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha'];

  /// `HH:mm` per prayer key in the selected city's time zone.
  final Map<String, String> times;

  /// Exact instants per prayer key (today, absolute time).
  final Map<String, DateTime> datetimes;
  final String? nextPrayer;
  final int? minutesUntilNext;
  final DateTime fetchedAt;

  /// The hero shows "NEXT PRAYER" only when the API reported a status.
  bool get hasStatus => nextPrayer != null;

  /// Absolute time of the next prayer. Falls back to the server's minute
  /// count; rolls over to tomorrow when today's instant already passed
  /// (e.g. next prayer is tomorrow's Fajr).
  DateTime? get nextPrayerAt {
    final key = nextPrayer;
    if (key == null) return null;
    final at = datetimes[key];
    if (at != null) {
      return at.isBefore(fetchedAt) ? at.add(const Duration(days: 1)) : at;
    }
    final m = minutesUntilNext;
    return m == null ? null : fetchedAt.add(Duration(minutes: m));
  }

  /// Time left until the next prayer at [now]; never negative.
  Duration remainingAt(DateTime now) {
    final at = nextPrayerAt;
    if (at == null) return Duration.zero;
    final d = at.difference(now);
    return d.isNegative ? Duration.zero : d;
  }

  /// `2h 05m 09s`, `41m 09s`, `9s`, or `now` at zero.
  static String formatCountdown(Duration d) {
    final s = d.inSeconds;
    if (s <= 0) return 'now';
    final h = s ~/ 3600;
    final m = (s % 3600) ~/ 60;
    final sec = s % 60;
    String two(int v) => v.toString().padLeft(2, '0');
    if (h > 0) return '${h}h ${two(m)}m ${two(sec)}s';
    if (m > 0) return '${m}m ${two(sec)}s';
    return '${sec}s';
  }

  static String displayName(String? key) => switch (key) {
    'fajr' => 'Fajr',
    'sunrise' => 'Sunrise',
    'dhuhr' => 'Dhuhr',
    'asr' => 'Asr',
    'maghrib' => 'Maghrib',
    'isha' => 'Isha',
    _ => key ?? '',
  };

  @override
  List<Object?> get props => [
    times,
    datetimes,
    nextPrayer,
    minutesUntilNext,
    fetchedAt,
  ];
}
