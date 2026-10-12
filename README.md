# Unibooker Classify Rantal

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Firebase Setup (required before running the app)

This project ships **without** real Firebase credentials. The included
`android/app/google-services.json` and `ios/Runner/GoogleService-Info.plist`
are disposable placeholders that only exist so the project compiles out of
the box — they do not point at a working Firebase backend. Push
notifications, Firebase Auth, Realtime Database, and Firebase Storage will
not function until you configure your own Firebase project.

1. Create (or select) a Firebase project at https://console.firebase.google.com.
2. Add an Android app using package name `com.sizh.unibooker.classify.bloc`
   and download the generated `google-services.json` into `android/app/`,
   replacing the placeholder file.
3. Add an iOS app using bundle ID `com.sizh.unibooker.classify.bloc` and
   download the generated `GoogleService-Info.plist` into `ios/Runner/`,
   replacing the placeholder file.
4. (Optional, recommended) Install the FlutterFire CLI and run:
   ```
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```
   to generate a `lib/app/firebase_options.dart` matching your project.
5. Run `flutter pub get`.
6. Update `lib/core/services/config.dart` with your own API base URL,
   secret key, Google Maps key, and OneSignal credentials.
7. Build the app (`flutter build apk` / `flutter build ios`).

## Authentication token storage

Authentication tokens (`token`, `bearerToken`) are stored using
[`flutter_secure_storage`](https://pub.dev/packages/flutter_secure_storage),
backed by the iOS Keychain and Android Keystore, via the centralized
`SecureStorageService` (`lib/core/services/secure_storage_service.dart`).
Non-sensitive app data (preferences, cached UI state, flags) continues to
use Hive. Tokens from older app versions stored in Hive are migrated to
secure storage automatically on first run and removed from Hive.
# onerent-mobile
