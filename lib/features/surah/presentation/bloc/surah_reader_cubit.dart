import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../quran/domain/entities/ayat_entity.dart';
import '../../../quran/domain/usecases/get_surah_ayats.dart';
import '../../../quran/presentation/bloc/load_status.dart';

class SurahReaderState extends Equatable {
  const SurahReaderState({
    this.status = LoadStatus.initial,
    this.ayats = const [],
    this.error,
  });

  final LoadStatus status;
  final List<AyatEntity> ayats;
  final String? error;

  @override
  List<Object?> get props => [status, ayats, error];
}

/// Loads the ayats of the Surah shown by the reader route.
class SurahReaderCubit extends Cubit<SurahReaderState> {
  SurahReaderCubit({required this._getSurahAyats})
    : super(const SurahReaderState());

  final GetSurahAyats _getSurahAyats;

  Future<void> load(int surahId) async {
    emit(const SurahReaderState(status: LoadStatus.loading));
    final result = await _getSurahAyats(GetSurahAyatsParams(surahId));
    if (isClosed) return;
    result.fold(
      (f) =>
          emit(SurahReaderState(status: LoadStatus.failure, error: f.message)),
      (ayats) =>
          emit(SurahReaderState(status: LoadStatus.success, ayats: ayats)),
    );
  }
}
