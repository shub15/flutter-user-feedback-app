import 'package:firebase_core/firebase_core.dart';

import 'app_config.dart';

/// Initializes Firebase when credentials are available.
///
/// The app deliberately degrades to a clearly-labelled preview session instead
/// of crashing when the project has not been configured yet. Production builds
/// should always ship with Firebase credentials.
class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static bool _initialized = false;
  static String? _failureReason;

  static bool get isInitialized => _initialized;
  static String? get failureReason => _failureReason;

  static Future<void> initialize() async {
    if (!AppConfig.hasFirebaseConfig) {
      _failureReason = 'Firebase credentials have not been configured.';
      return;
    }

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(options: AppConfig.firebaseOptions);
      }
      _initialized = true;
      _failureReason = null;
    } catch (error) {
      _failureReason = error.toString();
      _initialized = false;
    }
  }
}
