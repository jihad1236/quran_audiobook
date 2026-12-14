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

/// Owns splash startup timing and target route resolution: first launch skips
/// the splash and goes straight to onboarding; every later launch shows the
/// splash for [delay], then opens Home.
class SplashCubit extends Cubit<SplashState> {
  SplashCubit({
    required this.isOnboardingCompleted,
    this.delay = const Duration(milliseconds: 2500),
  }) : super(const SplashState());

  final IsOnboardingCompleted isOnboardingCompleted;
  final Duration delay;
  Timer? _timer;

  void start() {
    _timer?.cancel();
    // First launch skips the splash wait. A zero-delay timer (not a sync emit)
    // lets the page's BlocListener subscribe before the state changes.
    final firstLaunch = !isOnboardingCompleted();
    _timer = Timer(firstLaunch ? Duration.zero : delay, () {
      if (isClosed) return;
      emit(
        SplashState(
          status: SplashStatus.ready,
          nextRoute: firstLaunch ? RouteNames.onboarding : RouteNames.home,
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
