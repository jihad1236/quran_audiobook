import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// App-wide session: the signed-in user, or null.
class AuthCubit extends Cubit<AppUser?> {
  AuthCubit(
    this._repository, {
    this.beforeSignOut,
    this.beforeDelete,
    this.afterDelete,
  }) : super(_repository.currentUser) {
    _subscription = _repository.userChanges().listen(emit);
  }

  final AuthRepository _repository;

  /// Last chance to save the user's data while still signed in.
  final Future<void> Function()? beforeSignOut;

  /// Holds back data uploads while the account is being deleted.
  final Future<void> Function()? beforeDelete;
  final Future<void> Function(bool deleted)? afterDelete;
  late final StreamSubscription<AppUser?> _subscription;

  bool get isAvailable => _repository.isAvailable;

  Future<void> signOut() async {
    await beforeSignOut?.call();
    await _repository.signOut();
  }

  /// Throws [AuthException] or [AuthCancelled] when nothing could be done.
  Future<void> deleteAccount({String? password}) async {
    await _repository.reauthenticate(password: password);
    await beforeDelete?.call();
    var deleted = false;
    try {
      await _repository.deleteAccount();
      deleted = true;
    } finally {
      await afterDelete?.call(deleted);
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
