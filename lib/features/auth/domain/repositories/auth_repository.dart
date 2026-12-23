import '../entities/app_user.dart';

/// A failed auth action, with a message that can be shown to the user.
class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => 'AuthException: $message';
}

/// The user closed the sign-in sheet; not an error.
class AuthCancelled implements Exception {
  const AuthCancelled();
}

abstract interface class AuthRepository {
  /// False on platforms without Firebase configuration: no sign-in is required.
  bool get isAvailable;

  AppUser? get currentUser;

  /// Emits on sign-in, sign-out and profile changes.
  Stream<AppUser?> userChanges();

  Future<void> signIn({required String email, required String password});

  Future<void> signUp({
    required String username,
    required String email,
    required String password,
  });

  Future<void> signInWithGoogle();

  Future<void> sendPasswordReset(String email);

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  });

  Future<void> signOut();
}
