import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../domain/entities/zakat_entities.dart';
import '../../../domain/usecases/calculate_ushr.dart';
import '../../../domain/usecases/calculate_zakat.dart';
import '../../../domain/usecases/get_zakat_nisab.dart';
import 'zakat_state.dart';

class ZakatCubit extends Cubit<ZakatState> {
  ZakatCubit(this._getNisab, this._calculateZakat, this._calculateUshr)
    : super(const ZakatState());

  final GetZakatNisab _getNisab;
  final CalculateZakat _calculateZakat;
  final CalculateUshr _calculateUshr;
  int _nisabRequest = 0;

  /// Nisab is informational: a failure simply hides the banner.
  Future<void> loadNisab() async {
    final ticket = ++_nisabRequest;
    final currency = state.currency;
    final result = await _getNisab(currency);
    if (isClosed || ticket != _nisabRequest) return;
    result.fold((_) {}, (n) => emit(state.copyWith(nisab: n)));
  }

  Future<void> setCurrency(String currency) {
    if (currency == state.currency) return Future.value();
    emit(state.copyWith(currency: currency, errorMessage: state.errorMessage));
    return loadNisab();
  }

  void setNisabStandard(String value) => emit(
    state.copyWith(nisabStandard: value, errorMessage: state.errorMessage),
  );

  void setWaterSource(String value) => emit(
    state.copyWith(waterSource: value, errorMessage: state.errorMessage),
  );

  /// [raw] maps API field names to the user's text; blanks are skipped and
  /// unparsable numbers count as 0 (as before).
  Future<void> calculate(Map<String, String> raw) async {
    emit(state.copyWith(calculating: true));
    final amounts = <String, double>{
      for (final e in raw.entries)
        if (e.value.trim().isNotEmpty)
          e.key: double.tryParse(e.value.trim()) ?? 0,
    };
    final result = await _calculateZakat(
      ZakatInput(
        currency: state.currency,
        nisabStandard: state.nisabStandard,
        amounts: amounts,
      ),
    );
    if (isClosed) return;
    result.fold(
      (f) => emit(
        state.copyWith(
          calculating: false,
          errorMessage: 'Could not calculate: ${f.message}',
        ),
      ),
      (r) => emit(state.copyWith(calculating: false, result: r)),
    );
  }

  Future<void> calculateUshr(String harvestValue) async {
    emit(state.copyWith());
    final result = await _calculateUshr(
      UshrInput(
        value: double.tryParse(harvestValue.trim()) ?? 0,
        waterSource: state.waterSource,
      ),
    );
    if (isClosed) return;
    result.fold(
      (f) => emit(state.copyWith(errorMessage: f.message)),
      (r) => emit(state.copyWith(ushrResult: r)),
    );
  }
}
