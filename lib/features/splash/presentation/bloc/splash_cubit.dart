import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/route_names.dart';
import '../../../onboarding/domain/usecases/is_onboarding_completed.dart';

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

/// Owns splash startup timing and target route resolution: first launch goes
/// to onboarding, every later launch straight to Home.
class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    required this.isOnboardingCompleted,
    this.delay = const Duration(milliseconds: 1600),
  }) : super(const SplashState());

  final IsOnboardingCompleted isOnboardingCompleted;
  final Duration delay;
  Timer? _timer;

  void start() {
    _timer?.cancel();
    _timer = Timer(delay, () {
      if (isClosed) return;
      emit(
        SplashState(
          status: SplashStatus.ready,
          nextRoute: isOnboardingCompleted()
              ? RouteNames.home
              : RouteNames.onboarding,
        ),
      );
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
