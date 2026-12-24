import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/repositories/auth_repository.dart';

enum AuthAction { none, submit, google }

class AuthFormState extends Equatable {
  const AuthFormState({
    this.pending = AuthAction.none,
    this.error,
    this.succeeded = false,
  });

  final AuthAction pending;
  final String? error;
  final bool succeeded;

  bool get busy => pending != AuthAction.none;

  @override
  List<Object?> get props => [pending, error, succeeded];
}

/// One per auth screen, so loading and errors never leak between screens.
class AuthFormCubit extends Cubit<AuthFormState> {
  AuthFormCubit(this._repository) : super(const AuthFormState());

  final AuthRepository _repository;

  Future<void> signIn(String email, String password) =>
      _run(() => _repository.signIn(email: email, password: password));

  Future<void> signUp(String username, String email, String password) => _run(
    () => _repository.signUp(
      username: username,
      email: email,
      password: password,
    ),
  );

  Future<void> signInWithGoogle() =>
      _run(_repository.signInWithGoogle, AuthAction.google);

  Future<void> sendPasswordReset(String email) =>
      _run(() => _repository.sendPasswordReset(email));

  Future<void> changePassword(String current, String next) => _run(
    () =>
        _repository.changePassword(currentPassword: current, newPassword: next),
  );

  void reset() => emit(const AuthFormState());

  Future<void> _run(
    Future<void> Function() action, [
    AuthAction kind = AuthAction.submit,
  ]) async {
    if (state.busy) return;
    emit(AuthFormState(pending: kind));
    var next = const AuthFormState(succeeded: true);
    try {
      await action();
    } on AuthCancelled {
      next = const AuthFormState();
    } on AuthException catch (e) {
      next = AuthFormState(error: e.message);
    }
    // A successful sign-in redirects away and closes this cubit.
    if (!isClosed) emit(next);
  }
}
