import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/usecase/usecase.dart';
import '../../../domain/entities/random_ayah.dart';
import '../../../domain/usecases/get_random_ayah.dart';

enum RandomAyahStatus { initial, loading, success, failure }

class RandomAyahState extends Equatable {
  const RandomAyahState({
    this.status = RandomAyahStatus.initial,
    this.ayah,
    this.errorMessage,
  });

  final RandomAyahStatus status;
  final RandomAyah? ayah;
  final String? errorMessage;

  @override
  List<Object?> get props => [status, ayah, errorMessage];
}

class RandomAyahCubit extends Cubit<RandomAyahState> {
  RandomAyahCubit(this._getRandomAyah) : super(const RandomAyahState());

  final GetRandomAyah _getRandomAyah;
  int _request = 0;

  Future<void> loadIfNeeded() async {
    if (state.status == RandomAyahStatus.initial) await refresh();
  }

  Future<void> refresh() async {
    final ticket = ++_request;
    emit(const RandomAyahState(status: RandomAyahStatus.loading));
    final result = await _getRandomAyah(const NoParams());
    if (isClosed || ticket != _request) return;
    emit(
      result.fold(
        (f) => RandomAyahState(
          status: RandomAyahStatus.failure,
          errorMessage: f.message,
        ),
        (a) => RandomAyahState(status: RandomAyahStatus.success, ayah: a),
      ),
    );
  }
}
