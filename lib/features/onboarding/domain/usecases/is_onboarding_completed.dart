import '../repositories/onboarding_repository.dart';

/// Synchronous on purpose: the router and splash need the answer without a
/// loading state.
class IsOnboardingCompleted {
  const IsOnboardingCompleted(this._repository);

  final OnboardingRepository _repository;

  bool call() => _repository.isCompleted();
}
