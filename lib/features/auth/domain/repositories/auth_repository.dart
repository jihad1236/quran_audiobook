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

  /// The signed-in user's name as saved in their cloud profile.
  Future<String> loadProfileName();

  /// Saves the new name to the cloud profile and the account.
  Future<void> updateProfile({required String name});

  Future<void> signOut();

  /// Confirms it is really the owner, which deleting an account requires.
  /// [password] is for email accounts; Google accounts show the account picker.
  Future<void> reauthenticate({String? password});

  /// Permanently removes the user's cloud data, then the account itself.
  /// Call [reauthenticate] first.
  Future<void> deleteAccount();
}
