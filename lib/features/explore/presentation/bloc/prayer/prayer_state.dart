import 'package:equatable/equatable.dart';

import '../../../domain/entities/prayer_dashboard.dart';
import '../../../domain/entities/prayer_query.dart';

enum PrayerStatus { initial, loading, success, failure }

class PrayerState extends Equatable {
  const PrayerState({
    required this.query,
    this.status = PrayerStatus.initial,
    this.dashboard,
    this.errorMessage,
  });

  factory PrayerState.initial() => PrayerState(query: PrayerQuery.initial);

  final PrayerQuery query;
  final PrayerStatus status;
  final PrayerDashboard? dashboard;
  final String? errorMessage;

  PrayerState copyWith({
    PrayerQuery? query,
    PrayerStatus? status,
    PrayerDashboard? dashboard,
    String? errorMessage,
  }) => PrayerState(
    query: query ?? this.query,
    status: status ?? this.status,
    dashboard: dashboard ?? this.dashboard,
    errorMessage: errorMessage,
  );

  @override
  List<Object?> get props => [query, status, dashboard, errorMessage];
}
