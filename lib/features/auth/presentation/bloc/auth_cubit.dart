import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// App-wide session: the signed-in user, or null.
class AuthCubit extends Cubit<AppUser?> {
  AuthCubit(this._repository) : super(_repository.currentUser) {
    _subscription = _repository.userChanges().listen(emit);
  }

  final AuthRepository _repository;
  late final StreamSubscription<AppUser?> _subscription;

  Future<void> signOut() => _repository.signOut();

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
