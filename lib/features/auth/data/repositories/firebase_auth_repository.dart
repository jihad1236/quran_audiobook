import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/sync/sync_sections.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';

/// Firebase Auth for credentials, Firestore `users/{uid}` for the profile.
/// Passwords are only ever handed to Firebase Auth, never stored by the app.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository(this._auth, this._db) {
    // Restored session: repair the profile document if an earlier write failed.
    final user = _auth.currentUser;
    if (user != null) unawaited(_saveProfile(user));
  }

  final FirebaseAuth _auth;
  final FirebaseFirestore _db;
  Future<void>? _googleInit;

  @override
  bool get isAvailable => true;

  @override
  AppUser? get currentUser => _map(_auth.currentUser);

  @override
  Stream<AppUser?> userChanges() => _auth.userChanges().map(_map);

  AppUser? _map(User? u) => u == null
      ? null
      : AppUser(
          id: u.uid,
          email: u.email ?? '',
          name: u.displayName ?? '',
          photoUrl: u.photoURL,
          hasPassword: u.providerData.any((p) => p.providerId == 'password'),
        );

  @override
  Future<void> signIn({required String email, required String password}) =>
      _guard(() async {
        final result = await _auth.signInWithEmailAndPassword(
          email: email.trim(),
          password: password,
        );
        unawaited(_saveProfile(result.user!));
      });

  @override
  Future<void> signUp({
    required String username,
    required String email,
    required String password,
  }) => _guard(() async {
    final result = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    final user = result.user!;
    final name = username.trim();
    // The account exists from here on: a failure below must not fail sign-up.
    try {
      await user.updateDisplayName(name);
      await user.reload();
    } on FirebaseAuthException catch (e) {
      logDebug('Display name not saved: ${e.code}');
    }
    unawaited(_saveProfile(user, username: name));
  });

  @override
  Future<void> signInWithGoogle() => _guard(() async {
    final google = GoogleSignIn.instance;
    // On Android the client ids come from google-services.json.
    await (_googleInit ??= google.initialize());
    final account = await google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) {
      throw const AuthException('Google did not return a sign-in token.');
    }
    final result = await _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    unawaited(_saveProfile(result.user!));
  });

  @override
  Future<void> sendPasswordReset(String email) =>
      _guard(() => _auth.sendPasswordResetEmail(email: email.trim()));

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) => _guard(() async {
    final user = _auth.currentUser;
    final email = user?.email;
    if (user == null || email == null) {
      throw const AuthException('Please sign in again.');
    }
    try {
      await user.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: email, password: currentPassword),
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        throw const AuthException('Your current password is incorrect.');
      }
      rethrow;
    }
    await user.updatePassword(newPassword);
  });

  @override
  Future<String> loadProfileName() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('Please sign in again.');
    try {
      final snapshot = await _db
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(const Duration(seconds: 10));
      final name = snapshot.data()?['username'];
      if (name is String && name.isNotEmpty) return name;
    } catch (e) {
      logDebug('User profile not loaded: $e');
    }
    return user.displayName ?? '';
  }

  @override
  Future<void> updateProfile({required String name}) => _guard(() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('Please sign in again.');
    const timeout = Duration(seconds: 20);
    final username = name.trim();
    await _db
        .collection('users')
        .doc(user.uid)
        .set({
          'uid': user.uid,
          'username': username,
          'email': user.email,
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true))
        .timeout(timeout);
    // The account's display name is what the app's screens show.
    await user.updateDisplayName(username).timeout(timeout);
    await user.reload().timeout(timeout);
  });

  @override
  Future<void> signOut() async {
    try {
      await (_googleInit ??= GoogleSignIn.instance.initialize());
      await GoogleSignIn.instance.signOut();
    } catch (e) {
      logDebug('Google sign-out skipped: $e');
    }
    await _auth.signOut();
  }

  @override
  Future<void> reauthenticate({String? password}) => _guard(() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('Please sign in again.');
    final AuthCredential credential;
    if (password != null) {
      credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );
    } else {
      final google = GoogleSignIn.instance;
      await (_googleInit ??= google.initialize());
      final account = await google.authenticate();
      credential = GoogleAuthProvider.credential(
        idToken: account.authentication.idToken,
      );
    }
    await user.reauthenticateWithCredential(credential);
  });

  @override
  Future<void> deleteAccount() => _guard(() async {
    final user = _auth.currentUser;
    if (user == null) throw const AuthException('Please sign in again.');
    const timeout = Duration(seconds: 20);
    final profile = _db.collection('users').doc(user.uid);
    // First, so that rules without delete permission fail before any data goes.
    await profile.delete().timeout(timeout);
    for (final name in userCollections) {
      final docs =
          (await profile
                  .collection(name)
                  .get(const GetOptions(source: Source.server))
                  .timeout(timeout))
              .docs;
      // Firestore rejects batches with more than 500 operations.
      for (var i = 0; i < docs.length; i += 450) {
        final batch = _db.batch();
        for (final doc in docs.skip(i).take(450)) {
          batch.delete(doc.reference);
        }
        await batch.commit().timeout(timeout);
      }
    }
    final usedGoogle = user.providerData.any(
      (p) => p.providerId == 'google.com',
    );
    await user.delete();
    if (usedGoogle) {
      try {
        await (_googleInit ??= GoogleSignIn.instance.initialize());
        await GoogleSignIn.instance.disconnect();
      } catch (e) {
        logDebug('Google disconnect skipped: $e');
      }
    }
  });

  /// Creates `users/{uid}` on first sign-in, then only refreshes the login time.
  /// Best effort: being offline or a rules problem must not block sign-in.
  Future<void> _saveProfile(User user, {String? username}) async {
    try {
      final doc = _db.collection('users').doc(user.uid);
      final snapshot = await doc.get();
      if (snapshot.exists) {
        await doc.update({
          'email': user.email,
          'lastLoginAt': FieldValue.serverTimestamp(),
          'username': ?username,
        });
      } else {
        await doc.set({
          'uid': user.uid,
          'username':
              username ?? user.displayName ?? user.email?.split('@').first,
          'email': user.email,
          'photoUrl': user.photoURL,
          'provider': user.providerData.firstOrNull?.providerId ?? 'password',
          'createdAt': FieldValue.serverTimestamp(),
          'lastLoginAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      logDebug('User profile not saved: $e');
    }
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on AuthException {
      rethrow;
    } on GoogleSignInException catch (e) {
      logDebug('Google sign-in failed: ${e.code} ${e.description}');
      // Android reports a missing SHA-1 fingerprint as "canceled ... [16]".
      if (e.code == GoogleSignInExceptionCode.canceled &&
          !(e.description ?? '').contains('[16]')) {
        throw const AuthCancelled();
      }
      throw const AuthException(
        'Google sign-in failed. Check the app\'s Google setup and try again.',
      );
    } on FirebaseAuthException catch (e) {
      logDebug('Auth failed: ${e.code}');
      throw AuthException(_message(e.code));
    } catch (e) {
      logDebug('Auth failed: $e');
      throw const AuthException('Something went wrong. Please try again.');
    }
  }

  static String _message(String code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'Incorrect email or password.',
    'email-already-in-use' => 'An account already exists for this email.',
    'invalid-email' => 'That email address is not valid.',
    'weak-password' => 'Please choose a stronger password.',
    'user-disabled' => 'This account has been disabled.',
    'too-many-requests' => 'Too many attempts. Please wait and try again.',
    'network-request-failed' => 'No internet connection.',
    'operation-not-allowed' => 'This sign-in method is not enabled.',
    'requires-recent-login' => 'Please sign in again to continue.',
    'user-mismatch' => 'Please choose the account you are signed in with.',
    _ => 'Something went wrong. Please try again.',
  };
}
