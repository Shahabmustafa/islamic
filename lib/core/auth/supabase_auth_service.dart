import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' show ClientException;
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide AuthUser;

import 'auth_config.dart';
import 'auth_service.dart';

/// Login with Supabase Auth.
class SupabaseAuthService implements AuthService {
  SupabaseAuthService(this._client);

  final SupabaseClient _client;
  Future<void>? _googleReady;

  GoTrueClient get _auth => _client.auth;

  /// Connects to the project in [AuthConfig], or returns null when there is
  /// none. The saved login is restored without internet.
  static Future<SupabaseAuthService?> start() async {
    if (!AuthConfig.isConfigured) return null;
    try {
      final supabase = await Supabase.initialize(
        url: AuthConfig.supabaseUrl,
        publishableKey: AuthConfig.supabasePublishableKey,
        authOptions: const FlutterAuthClientOptions(
          // Emails carry a code to type in, so no link ever opens the app.
          authFlowType: AuthFlowType.implicit,
          detectSessionInUri: false,
        ),
      );
      return SupabaseAuthService(supabase.client);
    } catch (e) {
      // Prayer times and the Quran must open even if login cannot start.
      debugPrint('Login is not available: $e');
      return null;
    }
  }

  SupabaseClient get client => _client;

  static AuthUser? _toUser(User? u) =>
      u == null ? null : AuthUser(id: u.id, email: u.email ?? '');

  @override
  AuthUser? get user => _toUser(_auth.currentUser);

  @override
  Stream<AuthUser?> get changes => _auth.onAuthStateChange
      .map((s) => _toUser(s.session?.user))
      // A failed token refresh, for example without internet, is not a logout.
      .handleError((Object e) => debugPrint('Login state: $e'));

  @override
  bool get hasGoogle =>
      AuthConfig.googleWebClientId.isNotEmpty &&
      (!Platform.isIOS || AuthConfig.googleIosClientId.isNotEmpty);

  @override
  bool get hasApple => AuthConfig.appleSignIn && Platform.isIOS;

  @override
  Future<void> logInWithGoogle() => _run(() async {
    final google = GoogleSignIn.instance;
    try {
      await (_googleReady ??= google.initialize(
        clientId: Platform.isIOS ? AuthConfig.googleIosClientId : null,
        serverClientId: AuthConfig.googleWebClientId,
      ));
    } catch (_) {
      _googleReady = null; // The next press tries again.
      rethrow;
    }
    final account = await google.authenticate();
    final idToken = account.authentication.idToken;
    if (idToken == null) throw AuthFailure.unknown;
    String? accessToken;
    if (Platform.isIOS) {
      // The ID token on iOS is tied to an access token, and Supabase checks it.
      const scopes = ['email', 'profile'];
      final access = account.authorizationClient;
      accessToken =
          (await access.authorizationForScopes(scopes) ??
                  await access.authorizeScopes(scopes))
              .accessToken;
    }
    await _auth.signInWithIdToken(
      provider: OAuthProvider.google,
      idToken: idToken,
      accessToken: accessToken,
    );
  });

  @override
  Future<void> logInWithApple() => _run(() async {
    final random = Random.secure();
    final nonce = base64Url.encode([
      for (var i = 0; i < 32; i++) random.nextInt(256),
    ]);
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [AppleIDAuthorizationScopes.email],
      nonce: sha256.convert(utf8.encode(nonce)).toString(),
    );
    final idToken = credential.identityToken;
    if (idToken == null) throw AuthFailure.unknown;
    await _auth.signInWithIdToken(
      provider: OAuthProvider.apple,
      idToken: idToken,
      nonce: nonce,
    );
  });

  @override
  Future<void> logIn(String email, String password) =>
      _run(() => _auth.signInWithPassword(email: email, password: password));

  @override
  Future<bool> signUp(String email, String password) => _run(() async {
    final r = await _auth.signUp(email: email, password: password);
    if (r.session != null) return false;
    // Supabase answers this way, without an email, when the account exists.
    if (r.user?.identities?.isEmpty ?? false) throw AuthFailure.emailTaken;
    return true;
  });

  @override
  Future<void> confirmEmail(String email, String code) => _run(
    () => _auth.verifyOTP(email: email, token: code, type: OtpType.signup),
  );

  @override
  Future<void> resendCode(String email) =>
      _run(() => _auth.resend(email: email, type: OtpType.signup));

  @override
  Future<void> sendResetCode(String email) =>
      _run(() => _auth.resetPasswordForEmail(email));

  @override
  Future<void> resetPassword(String email, String code, String newPassword) =>
      _run(() async {
        // A code works once. After a refused password the user is logged in
        // already and only the password has to be sent again.
        if (_auth.currentUser?.email?.toLowerCase() != email.toLowerCase()) {
          await _auth.verifyOTP(
            email: email,
            token: code,
            type: OtpType.recovery,
          );
        }
        try {
          await _auth.updateUser(UserAttributes(password: newPassword));
        } on AuthException catch (e) {
          if (e.code != 'same_password') rethrow; // It already is the password.
        }
      });

  @override
  Future<void> logOut() => _run(() async {
    // Google forgets the choice too, so another account can be picked next.
    if (_googleReady != null) {
      await GoogleSignIn.instance.signOut().catchError((_) {});
    }
    try {
      await _auth.signOut();
    } catch (_) {
      // The phone is logged out before the server is told, also offline.
      if (_auth.currentUser != null) rethrow;
    }
  });

  @override
  Future<void> deleteAccount() => _run(() async {
    await _client.rpc<void>('delete_own_account');
    await logOut();
  });

  static Future<T> _run<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthFailure {
      rethrow;
    } catch (e) {
      debugPrint('Login failed: $e');
      throw failureFor(e);
    }
  }

  @visibleForTesting
  static AuthFailure failureFor(Object error) => switch (error) {
    GoogleSignInException(
      code: GoogleSignInExceptionCode.canceled ||
          GoogleSignInExceptionCode.interrupted,
    ) =>
      AuthFailure.cancelled,
    SignInWithAppleAuthorizationException(
      code: AuthorizationErrorCode.canceled,
    ) =>
      AuthFailure.cancelled,
    AuthRetryableFetchException() ||
    SocketException() ||
    ClientException() ||
    TimeoutException() => AuthFailure.offline,
    AuthWeakPasswordException() => AuthFailure.weakPassword,
    AuthException(:final code) => switch (code) {
      'invalid_credentials' => AuthFailure.wrongPassword,
      'email_not_confirmed' => AuthFailure.emailNotConfirmed,
      'user_already_exists' || 'email_exists' => AuthFailure.emailTaken,
      'weak_password' => AuthFailure.weakPassword,
      'otp_expired' => AuthFailure.wrongCode,
      'over_email_send_rate_limit' ||
      'over_request_rate_limit' => AuthFailure.tooMany,
      _ => AuthFailure.unknown,
    },
    _ => AuthFailure.unknown,
  };
}
