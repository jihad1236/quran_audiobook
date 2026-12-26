import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/prayer_location.dart';
import '../../../domain/entities/prayer_query.dart';
import '../../../domain/usecases/get_prayer_dashboard.dart';
import 'prayer_state.dart';

class PrayerCubit extends Cubit<PrayerState> {
  PrayerCubit(this._getDashboard, {Future<PrayerLocation?> Function()? locate})
    : _locate = locate,
      super(PrayerState.initial());

  final GetPrayerDashboard _getDashboard;
  final Future<PrayerLocation?> Function()? _locate;
  int _request = 0;

  /// Loads the schedule for the current selection (also used for retry).
  Future<void> load() async {
    final ticket = ++_request;
    final query = state.query;
    emit(state.copyWith(status: PrayerStatus.loading));
    final result = await _getDashboard(query);
    if (isClosed || ticket != _request) return;
    result.fold(
      (f) => emit(
        state.copyWith(status: PrayerStatus.failure, errorMessage: f.message),
      ),
      (d) => emit(state.copyWith(status: PrayerStatus.success, dashboard: d)),
    );
  }

  /// First-load hook for the page; no-op once something was requested.
  Future<void> loadIfNeeded() async {
    if (state.status != PrayerStatus.initial) return;
    if (_locate != null) {
      emit(state.copyWith(status: PrayerStatus.loading));
      await _findDevice();
      if (isClosed) return;
    }
    await load();
  }

  /// Switches to where the device is. False when that cannot be found.
  Future<bool> useDeviceLocation() async {
    final found = await _findDevice();
    if (found && !isClosed) await load();
    return found;
  }

  Future<bool> _findDevice() async {
    final here = await _locate?.call();
    if (here == null || isClosed) return false;
    emit(
      state.copyWith(
        query: state.query.copyWith(location: here),
        deviceLocation: here,
      ),
    );
    return true;
  }

  Future<void> selectLocation(PrayerLocation location) =>
      _select(state.query.copyWith(location: location));

  Future<void> selectMethod(String method) =>
      _select(state.query.copyWith(method: method));

  Future<void> selectMadhab(String madhab) =>
      _select(state.query.copyWith(madhab: madhab));

  Future<void> _select(PrayerQuery query) {
    if (query == state.query) return Future.value();
    emit(state.copyWith(query: query));
    return load();
  }
}
