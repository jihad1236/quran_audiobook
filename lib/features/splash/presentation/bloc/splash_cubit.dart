import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/route_names.dart';

enum SplashStatus { loading, ready }

class SplashState extends Equatable {
  const SplashState({
    this.status = SplashStatus.loading,
    this.nextRoute = RouteNames.onboarding,
  });

  final SplashStatus status;
  final String nextRoute;

  @override
  List<Object?> get props => [status, nextRoute];
}

/// Owns splash startup timing and target route resolution.
class SplashCubit extends Cubit<SplashState> {
  SplashCubit({this.delay = const Duration(milliseconds: 1600)})
    : super(const SplashState());

  final Duration delay;
  Timer? _timer;

  void start() {
    _timer?.cancel();
    _timer = Timer(delay, () {
      if (isClosed) return;
      emit(const SplashState(status: SplashStatus.ready));
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
