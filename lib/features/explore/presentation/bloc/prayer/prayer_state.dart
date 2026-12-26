import 'package:equatable/equatable.dart';

import '../../../domain/entities/prayer_dashboard.dart';
import '../../../domain/entities/prayer_location.dart';
import '../../../domain/entities/prayer_query.dart';

enum PrayerStatus { initial, loading, success, failure }

class PrayerState extends Equatable {
  const PrayerState({
    required this.query,
    this.status = PrayerStatus.initial,
    this.dashboard,
    this.errorMessage,
    this.deviceLocation,
  });

  factory PrayerState.initial() => PrayerState(query: PrayerQuery.initial);

  final PrayerQuery query;
  final PrayerStatus status;
  final PrayerDashboard? dashboard;
  final String? errorMessage;

  /// Where the device is, once known.
  final PrayerLocation? deviceLocation;

  PrayerState copyWith({
    PrayerQuery? query,
    PrayerStatus? status,
    PrayerDashboard? dashboard,
    String? errorMessage,
    PrayerLocation? deviceLocation,
  }) => PrayerState(
    query: query ?? this.query,
    status: status ?? this.status,
    dashboard: dashboard ?? this.dashboard,
    errorMessage: errorMessage,
    deviceLocation: deviceLocation ?? this.deviceLocation,
  );

  @override
  List<Object?> get props => [
    query,
    status,
    dashboard,
    errorMessage,
    deviceLocation,
  ];
}
