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

  Future<void> load(PrayerQuery query) async {
    _query = query;
    emit(const RamadanState(status: RamadanStatus.loading));
    final result = await _getTimetable(RamadanParams(query, _clock().year));
    if (isClosed) return;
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
    return q == null ? Future.value() : load(q);
  }
}
