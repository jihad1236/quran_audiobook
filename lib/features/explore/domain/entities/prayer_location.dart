import 'package:equatable/equatable.dart';

/// A city the prayer tools can compute times for.
class PrayerLocation extends Equatable {
  const PrayerLocation(this.name, this.lat, this.lng, this.timezone);

  final String name;
  final double lat;
  final double lng;
  final String timezone;

  @override
  List<Object?> get props => [name, lat, lng, timezone];
}

const prayerLocations = <PrayerLocation>[
  PrayerLocation('Dhaka', 23.8103, 90.4125, 'Asia/Dhaka'),
  PrayerLocation('Makkah', 21.4225, 39.8262, 'Asia/Riyadh'),
  PrayerLocation('Madinah', 24.4672, 39.6111, 'Asia/Riyadh'),
  PrayerLocation('Istanbul', 41.0082, 28.9784, 'Europe/Istanbul'),
  PrayerLocation('Cairo', 30.0444, 31.2357, 'Africa/Cairo'),
  PrayerLocation('Karachi', 24.8607, 67.0011, 'Asia/Karachi'),
  PrayerLocation('Jakarta', -6.2088, 106.8456, 'Asia/Jakarta'),
  PrayerLocation('Kuala Lumpur', 3.139, 101.6869, 'Asia/Kuala_Lumpur'),
  PrayerLocation('London', 51.5072, -0.1276, 'Europe/London'),
  PrayerLocation('New York', 40.7128, -74.006, 'America/New_York'),
  PrayerLocation('Toronto', 43.6532, -79.3832, 'America/Toronto'),
];

const prayerCalcMethods = <String>[
  'MuslimWorldLeague',
  'Egyptian',
  'Karachi',
  'UmmAlQura',
  'Dubai',
  'Kuwait',
  'Qatar',
  'Singapore',
  'Turkey',
  'ISNA',
  'Tehran',
  'JAKIM',
];

const prayerMadhabs = <String>['Hanafi', 'Shafi'];
