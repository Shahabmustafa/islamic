# Noorvia

Quran, prayer times, Qibla, masjid finder, duas and more. Flutter 3.35.3.

## Release for the Play Store

1. Make an upload key once, and keep it and its password in a safe place outside
   this repository:

   ```
   keytool -genkeypair -v -keystore ~/noorvia-upload.jks -alias upload -keyalg RSA -keysize 2048 -validity 10000
   ```

2. Create `android/key.properties` (git ignores it):

   ```
   storeFile=/full/path/to/noorvia-upload.jks
   storePassword=...
   keyAlias=upload
   keyPassword=...
   ```

3. Raise `version` in `pubspec.yaml`, then run `flutter build appbundle`.

Without `key.properties` a release build is signed with the debug key, which the
Play Store refuses. For login, see `docs/login-setup.md`.
