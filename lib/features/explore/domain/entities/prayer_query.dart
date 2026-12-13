import 'package:equatable/equatable.dart';

import 'prayer_location.dart';

/// Location + calculation settings that determine a prayer schedule.
class PrayerQuery extends Equatable {
  const PrayerQuery({
    required this.location,
    this.method = 'Karachi',
    this.madhab = 'Hanafi',
  });

  /// Initial selection (Dhaka, Karachi method, Hanafi).
  static PrayerQuery get initial =>
      PrayerQuery(location: prayerLocations.first);

  final PrayerLocation location;
  final String method;
  final String madhab;

  PrayerQuery copyWith({
    PrayerLocation? location,
    String? method,
    String? madhab,
  }) => PrayerQuery(
    location: location ?? this.location,
    method: method ?? this.method,
    madhab: madhab ?? this.madhab,
  );

  @override
  List<Object?> get props => [location, method, madhab];
}
