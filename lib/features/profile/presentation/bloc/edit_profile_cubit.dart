import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/repositories/auth_repository.dart';

class EditProfileState extends Equatable {
  const EditProfileState({
    this.loading = true,
    this.saving = false,
    this.saved = false,
    this.name = '',
    this.error,
  });

  final bool loading;
  final bool saving;
  final bool saved;

  /// The name in the cloud profile when the page opened.
  final String name;
  final String? error;

  bool get busy => loading || saving;

  @override
  List<Object?> get props => [loading, saving, saved, name, error];
}

class EditProfileCubit extends Cubit<EditProfileState> {
  EditProfileCubit(this._repository) : super(const EditProfileState());

  final AuthRepository _repository;

  Future<void> load() async {
    var next = const EditProfileState(loading: false);
    try {
      next = EditProfileState(
        loading: false,
        name: await _repository.loadProfileName(),
      );
    } on AuthException catch (e) {
      next = EditProfileState(loading: false, error: e.message);
    }
    if (!isClosed) emit(next);
  }

  Future<void> save(String name) async {
    if (state.busy) return;
    final current = state.name;
    emit(EditProfileState(loading: false, saving: true, name: current));
    var next = EditProfileState(loading: false, saved: true, name: name);
    try {
      await _repository.updateProfile(name: name);
    } on AuthException catch (e) {
      next = EditProfileState(loading: false, name: current, error: e.message);
    }
    if (!isClosed) emit(next);
  }
}
