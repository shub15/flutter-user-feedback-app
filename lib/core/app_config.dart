import 'package:firebase_core/firebase_core.dart';

/// Compile-time application configuration.
///
/// Firebase values are supplied with `--dart-define` (or
/// `--dart-define-from-file`), which keeps secrets out of source control.
/// See README.md for the full setup walkthrough.
class AppConfig {
  const AppConfig._();

  static const String appName = 'Echo Feedback';
  static const String appTagline = 'Feedback collection, simplified.';

  /// The folder created inside the public Downloads directory on the device.
  static const String downloadFolder = 'UserFeedback';

  static const String demoOwnerUid = 'demo-owner';
  static const String demoOwnerName = 'Demo Owner';
  static const String demoOwnerEmail = 'owner.preview@echo.app';

  static const String firebaseApiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
  );
  static const String firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
  static const String firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );
  static const String firebaseStorageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
  );
  static const String firebaseIosBundleId = String.fromEnvironment(
    'FIREBASE_IOS_BUNDLE_ID',
  );

  static const String googleWebClientId = String.fromEnvironment(
    'GOOGLE_WEB_CLIENT_ID',
  );
  static const String googleAndroidClientId = String.fromEnvironment(
    'GOOGLE_ANDROID_CLIENT_ID',
  );
  static const String googleIosClientId = String.fromEnvironment(
    'GOOGLE_IOS_CLIENT_ID',
  );

  static bool get hasFirebaseConfig =>
      firebaseApiKey.isNotEmpty &&
      firebaseAppId.isNotEmpty &&
      firebaseProjectId.isNotEmpty &&
      firebaseMessagingSenderId.isNotEmpty;

  static bool get hasGoogleSignInConfig => googleWebClientId.isNotEmpty;

  static FirebaseOptions get firebaseOptions => FirebaseOptions(
    apiKey: firebaseApiKey,
    appId: firebaseAppId,
    messagingSenderId: firebaseMessagingSenderId,
    projectId: firebaseProjectId,
    storageBucket: firebaseStorageBucket.isEmpty ? null : firebaseStorageBucket,
    iosBundleId: firebaseIosBundleId.isEmpty ? null : firebaseIosBundleId,
  );
}
