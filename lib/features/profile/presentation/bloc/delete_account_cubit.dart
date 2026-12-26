import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter/widgets.dart' show TextEditingController;
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../auth/domain/repositories/auth_repository.dart';
import '../../../auth/presentation/bloc/auth_cubit.dart';

class DeleteAccountState extends Equatable {
  const DeleteAccountState({
    required this.secondsLeft,
    this.busy = false,
    this.deleted = false,
    this.error,
  });

  /// Seconds until deleting becomes possible.
  final int secondsLeft;
  final bool busy;
  final bool deleted;
  final String? error;

  bool get canDelete => !busy && secondsLeft == 0;

  /// [error] is cleared unless given.
  DeleteAccountState copyWith({
    int? secondsLeft,
    bool? busy,
    bool? deleted,
    String? error,
  }) => DeleteAccountState(
    secondsLeft: secondsLeft ?? this.secondsLeft,
    busy: busy ?? this.busy,
    deleted: deleted ?? this.deleted,
    error: error,
  );

  @override
  List<Object?> get props => [secondsLeft, busy, deleted, error];
}

/// The countdown, password and deletion behind the delete account warning.
class DeleteAccountCubit extends Cubit<DeleteAccountState> {
  DeleteAccountCubit(this._auth, {required this.askPassword})
    : super(const DeleteAccountState(secondsLeft: waitSeconds)) {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final left = state.secondsLeft - 1;
      emit(state.copyWith(secondsLeft: left, error: state.error));
      if (left == 0) timer.cancel();
    });
  }

  /// How long the warning must be on screen before deleting is possible.
  static const waitSeconds = 10;

  final AuthCubit _auth;

  /// Email accounts confirm with their password, Google ones with Google.
  final bool askPassword;
  final password = TextEditingController();
  late final Timer _timer;

  Future<void> delete() async {
    if (!state.canDelete) return;
    if (askPassword && password.text.isEmpty) {
      emit(state.copyWith(error: 'Enter your password to continue.'));
      return;
    }
    emit(state.copyWith(busy: true));
    try {
      await _auth.deleteAccount(password: askPassword ? password.text : null);
      _finish(state.copyWith(deleted: true));
    } on AuthCancelled {
      // The Google picker was closed: nothing was deleted.
      _finish(state.copyWith(busy: false));
    } on AuthException catch (e) {
      _finish(state.copyWith(busy: false, error: e.message));
    } catch (_) {
      _finish(
        state.copyWith(
          busy: false,
          error: 'Could not delete the account. Please try again.',
        ),
      );
    }
  }

  void _finish(DeleteAccountState next) {
    if (!isClosed) emit(next);
  }

  @override
  Future<void> close() {
    _timer.cancel();
    password.dispose();
    return super.close();
  }
}
