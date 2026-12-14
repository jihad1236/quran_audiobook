/// Whether the first-run walkthrough has been completed on this device.
abstract interface class OnboardingRepository {
  bool isCompleted();

  Future<void> markCompleted();
}
