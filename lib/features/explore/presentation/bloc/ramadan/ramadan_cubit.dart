import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/prayer_query.dart';
import '../../../domain/entities/ramadan_timetable.dart';
import '../../../domain/usecases/get_ramadan_timetable.dart';

enum RamadanStatus { initial, loading, success, failure }

class RamadanState extends Equatable {
  const RamadanState({
    this.status = RamadanStatus.initial,
    this.timetable,
    this.errorMessage,
  });

  final RamadanStatus status;
  final RamadanTimetable? timetable;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, timetable, errorMessage];
}

class RamadanCubit extends Cubit<RamadanState> {
  RamadanCubit(this._getTimetable, {DateTime Function()? clock})
    : _clock = clock ?? DateTime.now,
      super(const RamadanState());

  final GetRamadanTimetable _getTimetable;
  final DateTime Function() _clock;
  PrayerQuery? _query;
  int? _year;
  int _request = 0;

  /// Loads the Ramadan of [year], or else the current or upcoming one.
  Future<void> load(PrayerQuery query, {int? year}) async {
    _query = query;
    _year = year;
    final ticket = ++_request;
    emit(const RamadanState(status: RamadanStatus.loading));
    final now = _clock();
    var result = await _getTimetable(RamadanParams(query, year ?? now.year));
    // Once this year's Ramadan is over, show next year's.
    final over =
        year == null &&
        result.fold((_) => false, (t) {
          final end = DateTime.tryParse(t.end);
          return end != null &&
              end.isBefore(DateTime(now.year, now.month, now.day));
        });
    if (over) {
      result = await _getTimetable(RamadanParams(query, now.year + 1));
    }
    if (isClosed || ticket != _request) return;
    emit(
      result.fold(
        (f) => RamadanState(
          status: RamadanStatus.failure,
          errorMessage: f.message,
        ),
        (t) => RamadanState(status: RamadanStatus.success, timetable: t),
      ),
    );
  }

  Future<void> retry() {
    final q = _query;
    return q == null ? Future.value() : load(q, year: _year);
  }
}
