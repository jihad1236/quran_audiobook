/// Form validators shared by the auth screens.
abstract final class AuthValidators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? username(String? v) {
    final name = v?.trim() ?? '';
    if (name.isEmpty) return 'Enter a username';
    if (name.length < 3) return 'At least 3 characters';
    if (name.length > 30) return 'At most 30 characters';
    return null;
  }

  static String? email(String? v) =>
      _email.hasMatch(v?.trim() ?? '') ? null : 'Enter a valid email address';

  /// For existing passwords: the rules may have been different at sign-up.
  static String? required(String? v) =>
      (v ?? '').isEmpty ? 'Enter your password' : null;

  static String? newPassword(String? v) {
    final p = v ?? '';
    if (p.length < 8) return 'At least 8 characters';
    if (!p.contains(RegExp('[A-Za-z]')) || !p.contains(RegExp('[0-9]'))) {
      return 'Use both letters and numbers';
    }
    return null;
  }

  static String? confirm(String? v, String password) =>
      v == password ? null : 'Passwords do not match';
}
