/// Keys of the login service. None of these is a secret: they ship inside every
/// copy of the app, and the row rules in supabase/migrations protect the data.
///
/// While [supabaseUrl] or [supabasePublishableKey] is empty the app has no
/// login: nothing asks for it and nothing is sent. See docs/login-setup.md.
abstract final class AuthConfig {
  /// Such as https://abcdefgh.supabase.co
  static const supabaseUrl = 'https://hzxbkumhocvfdauhknxa.supabase.co';

  /// Starts with sb_publishable_. Never put a secret or service_role key here.
  static const supabasePublishableKey =
      'sb_publishable_vCeSDJvlPn2RA3dZcGdfpw_W2n7sSw4';

  /// OAuth client of type "Web application" in Google Cloud. The Google button
  /// is hidden while it is empty.
  static const googleWebClientId = '';

  /// OAuth client of type "iOS" in Google Cloud.
  static const googleIosClientId = '';

  /// Turn on together with the "Sign in with Apple" capability in Xcode. Apple
  /// requires it, or a similar login, next to Google (guideline 4.8).
  static const appleSignIn = false;

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
