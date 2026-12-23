import 'package:equatable/equatable.dart';

/// The signed-in account, independent of the auth provider's own types.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.email,
    this.name = '',
    this.photoUrl,
    this.hasPassword = true,
  });

  final String id;
  final String email;
  final String name;
  final String? photoUrl;

  /// False for Google-only accounts, which have no password to change.
  final bool hasPassword;

  @override
  List<Object?> get props => [id, email, name, photoUrl, hasPassword];
}
