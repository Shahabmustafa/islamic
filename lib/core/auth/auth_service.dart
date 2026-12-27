import 'package:flutter/foundation.dart';

/// Who is logged in.
@immutable
class AuthUser {
  const AuthUser({required this.id, required this.email});

  final String id;

  /// Can be a private relay address when the user logged in with Apple.
  final String email;

  @override
  bool operator ==(Object other) =>
      other is AuthUser && other.id == id && other.email == email;

  @override
  int get hashCode => Object.hash(id, email);
}

/// What went wrong, with the English source text of the message.
enum AuthFailure implements Exception {
  /// The user closed the Google or Apple window. Not shown as an error.
  cancelled(''),
  offline('No internet. Check your connection and try again.'),
  wrongPassword('The email or password is not right.'),
  emailNotConfirmed('This email is not confirmed yet.'),
  emailTaken('This email already has an account. Log in instead.'),
  weakPassword('Choose a stronger password.'),
  wrongCode('The code is wrong or too old. Ask for a new one.'),
  tooMany('Too many tries. Wait a few minutes and try again.'),
  unknown('Something went wrong. Please try again.');

  const AuthFailure(this.message);
  final String message;
}

/// The login provider. Every method throws an [AuthFailure] when it fails.
abstract interface class AuthService {
  AuthUser? get user;

  /// Emits after every login and logout.
  Stream<AuthUser?> get changes;

  bool get hasGoogle;
  bool get hasApple;

  Future<void> logInWithGoogle();
  Future<void> logInWithApple();
  Future<void> logIn(String email, String password);

  /// Creates an account. Returns true when a code was emailed that must go to
  /// [confirmEmail], and false when the user is logged in already.
  Future<bool> signUp(String email, String password);
  Future<void> confirmEmail(String email, String code);
  Future<void> resendCode(String email);

  Future<void> sendResetCode(String email);
  Future<void> resetPassword(String email, String code, String newPassword);

  Future<void> logOut();

  /// Deletes the account and all of its data on the server.
  Future<void> deleteAccount();
}
