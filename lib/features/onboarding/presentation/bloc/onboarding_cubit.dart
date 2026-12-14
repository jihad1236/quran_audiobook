import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/usecases/complete_onboarding.dart';

/// Persists that the walkthrough was finished (or skipped). State is whether
/// that has happened in this session.
class OnboardingCubit extends Cubit<bool> {
  OnboardingCubit({required CompleteOnboarding completeOnboarding})
    : _complete = completeOnboarding,
      super(false);

  final CompleteOnboarding _complete;

  Future<void> complete() async {
    await _complete();
    if (!isClosed) emit(true);
  }
}
