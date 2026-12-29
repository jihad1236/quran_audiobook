import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Used where Firebase is not configured (web, desktop, widget tests).
class DisabledAuthRepository implements AuthRepository {
  const DisabledAuthRepository();

  static const _error = AuthException(
    'Sign-in is not available on this platform.',
  );

  @override
  bool get isAvailable => false;

  @override
  AppUser? get currentUser => null;

  @override
  Stream<AppUser?> userChanges() => const Stream.empty();

  @override
  Future<void> signIn({required String email, required String password}) =>
      Future.error(_error);

  @override
  Future<void> signUp({
    required String username,
    required String email,
    required String password,
  }) => Future.error(_error);

  @override
  Future<void> signInWithGoogle() => Future.error(_error);

  @override
  Future<void> sendPasswordReset(String email) => Future.error(_error);

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => Future.error(_error);

  @override
  Future<String> loadProfileName() => Future.error(_error);

  @override
  Future<void> updateProfile({required String name}) => Future.error(_error);

  @override
  Future<void> signOut() async {}

  @override
  Future<void> reauthenticate({String? password}) => Future.error(_error);

  @override
  Future<void> deleteAccount() => Future.error(_error);
}
