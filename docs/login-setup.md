# Turning on login

The app has login (Google, email and password, Apple on iPhone) and keeps a
copy of a logged-in user's data in Supabase. The project URL and key are filled
in, so login is on. (With both empty, no feature asks for a login and nothing is
sent.)

On Android the extras (beads, masjid search, voices and so on) need an account:
do not release before the email steps below work.

## 1. Supabase

1. Done on 28 Dec 2026: `supabase/migrations/*.sql` has been run on the project
   "Noorvia". Run every new migration there too, and give the file the version
   number that the project lists for it.
2. Done: the project URL and the publishable key are in
   `lib/core/auth/auth_config.dart`. Never put a secret or `service_role` key
   there.
3. Authentication, Sign In / Providers, Email: on, with "Confirm email" on and
   a minimum password length of 8.
4. Authentication, Emails, SMTP: add your own SMTP sender (Resend, Brevo, ...).
   Without it Supabase sends only 2 emails an hour, and only to members of the
   Supabase team, so nobody else could confirm an account.
5. Email templates: the app asks for a code, not a link. In "Confirm signup" and
   "Reset password" replace the link with `{{ .Token }}`.

## 2. Google

Off since 29 Dec 2026: with an empty `googleWebClientId` the app shows no Google
button, and the privacy policy does not name Google or Apple login. Put that
back into `lib/data/privacy_policy.dart` when you turn either of them on.

In Google Cloud, Google Auth Platform, for the final app id:

1. Consent screen: app name, support email, scopes `email` and `profile`, then
   publish it.
2. OAuth client "Web application". Its id goes into `googleWebClientId`, and its
   id and secret into the Google provider in Supabase.
3. OAuth client "Android": package name and the SHA-1 of the signing key. One
   client for each key: test APK, upload key, and the Play App Signing key. With
   a missing SHA-1 the Google window just closes, as if the user cancelled.
4. OAuth client "iOS": bundle id. Its id goes into `googleIosClientId` and into
   the client ids in Supabase. Turn on "Skip nonce check" there, and add the
   reversed client id as a URL scheme in `ios/Runner/Info.plist`
   (`CFBundleURLTypes`).

The app id is `com.noorvia.app`: the Android package name and the iOS bundle id.
Before making the clients, check that `android/app/build.gradle.kts` and the
Xcode project already have it. A client for the old `com.example` id does not
work with the renamed app.

## 3. Apple (before the iPhone release)

App Store guideline 4.8 asks for a login such as Sign in with Apple next to
Google. Add the capability "Sign in with Apple" in Xcode, turn on the Apple
provider in Supabase with the bundle id as client id, and set `appleSignIn` to
true. Apple also asks apps to revoke its token when an account is deleted. That
needs a small server function with an Apple key and is not built yet.

## 4. Stores

- Google Play, Data safety: declare email, user id and the app activity that is
  kept in the account, and give a web address where people can ask for deletion.
  The privacy page (`docs/privacy-policy.html`) can serve once it is online and
  `privacyContact` is filled in.
- Both stores need a test login for their reviewers.
