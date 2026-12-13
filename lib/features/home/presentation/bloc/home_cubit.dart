import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/usecase/usecase.dart';
import '../../../quran/domain/entities/ayat_entity.dart';
import '../../domain/usecases/get_daily_ayah.dart';

enum HomeStatus { loading, loaded, failure }

class HomeState extends Equatable {
  const HomeState({this.status = HomeStatus.loading, this.dailyAyat});

  final HomeStatus status;
  final AyatEntity? dailyAyat;

  @override
  List<Object?> get props => [status, dailyAyat];
}

class HomeCubit extends Cubit<HomeState> {
  HomeCubit(this._getDailyAyah) : super(const HomeState());

  final GetDailyAyah _getDailyAyah;

  Future<void> load() async {
    if (state.status != HomeStatus.loading) {
      emit(const HomeState());
    }
    final result = await _getDailyAyah(const NoParams());
    if (isClosed) return;
    result.fold(
      (_) => emit(const HomeState(status: HomeStatus.failure)),
      (ayat) => emit(HomeState(status: HomeStatus.loaded, dailyAyat: ayat)),
    );
  }
}
