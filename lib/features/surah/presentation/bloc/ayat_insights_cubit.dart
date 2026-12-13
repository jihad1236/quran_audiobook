import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../quran/domain/entities/similar_verse_entity.dart';
import '../../../quran/domain/entities/tafsir_entity.dart';
import '../../../quran/domain/entities/word_entity.dart';
import '../../../quran/domain/usecases/ayah_ref_params.dart';
import '../../../quran/domain/usecases/get_similar_verses.dart';
import '../../../quran/domain/usecases/get_tafsir.dart';
import '../../../quran/domain/usecases/get_words.dart';
import '../../../quran/presentation/bloc/load_status.dart';

/// One independently loaded section (tafsir, words, similar verses).
class Insight<T> extends Equatable {
  const Insight({this.status = LoadStatus.initial, this.data, this.error});

  final LoadStatus status;
  final T? data;
  final String? error;

  @override
  List<Object?> get props => [status, data, error];
}

class AyatInsightsState extends Equatable {
  const AyatInsightsState({
    this.tafsir = const Insight(),
    this.words = const Insight(),
    this.similar = const Insight(),
  });

  final Insight<TafsirEntity> tafsir;
  final Insight<List<WordEntity>> words;
  final Insight<List<SimilarVerseEntity>> similar;

  AyatInsightsState copyWith({
    Insight<TafsirEntity>? tafsir,
    Insight<List<WordEntity>>? words,
    Insight<List<SimilarVerseEntity>>? similar,
  }) => AyatInsightsState(
    tafsir: tafsir ?? this.tafsir,
    words: words ?? this.words,
    similar: similar ?? this.similar,
  );

  @override
  List<Object?> get props => [tafsir, words, similar];
}

/// Backs the ayah bottom sheets. Only one sheet is open at a time, so each
/// section simply holds the latest request.
class AyatInsightsCubit extends Cubit<AyatInsightsState> {
  AyatInsightsCubit({
    required this._getTafsir,
    required this._getWords,
    required this._getSimilarVerses,
  }) : super(const AyatInsightsState());

  final GetTafsir _getTafsir;
  final GetWords _getWords;
  final GetSimilarVerses _getSimilarVerses;

  // Guards against a slow earlier response overwriting a newer request.
  int _tafsirSeq = 0;

  Future<void> loadTafsir(String sourceKey, int surahId, int ayah) async {
    final seq = ++_tafsirSeq;
    emit(state.copyWith(tafsir: const Insight(status: LoadStatus.loading)));
    final result = await _getTafsir(GetTafsirParams(sourceKey, surahId, ayah));
    if (isClosed || seq != _tafsirSeq) return;
    emit(
      state.copyWith(
        tafsir: result.fold(
          (f) => Insight(status: LoadStatus.failure, error: f.message),
          (t) => Insight(status: LoadStatus.success, data: t),
        ),
      ),
    );
  }

  Future<void> loadWords(int surahId, int ayah) async {
    emit(state.copyWith(words: const Insight(status: LoadStatus.loading)));
    final result = await _getWords(AyahRefParams(surahId, ayah));
    if (isClosed) return;
    emit(
      state.copyWith(
        words: result.fold(
          (f) => Insight(status: LoadStatus.failure, error: f.message),
          (w) => Insight(status: LoadStatus.success, data: w),
        ),
      ),
    );
  }

  Future<void> loadSimilar(int surahId, int ayah) async {
    emit(state.copyWith(similar: const Insight(status: LoadStatus.loading)));
    final result = await _getSimilarVerses(AyahRefParams(surahId, ayah));
    if (isClosed) return;
    emit(
      state.copyWith(
        similar: result.fold(
          (f) => Insight(status: LoadStatus.failure, error: f.message),
          (s) => Insight(status: LoadStatus.success, data: s),
        ),
      ),
    );
  }
}
