import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../core/app_config.dart';
import '../../core/firebase_bootstrap.dart';
import '../models/owner.dart';

class AuthException implements Exception {
  const AuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Firebase Authentication + Google Sign-In integration.
///
/// The service only talks to Firebase when [FirebaseBootstrap] successfully
/// initialized, keeping preview builds usable without credentials.
class AuthService {
  AuthService();

  bool get isFirebaseAvailable =>
      FirebaseBootstrap.isInitialized && Firebase.apps.isNotEmpty;

  FirebaseAuth get _auth => FirebaseAuth.instance;

  Owner? get currentOwner {
    if (!isFirebaseAvailable) return null;
    return _ownerFromUser(_auth.currentUser);
  }

  Stream<Owner?> authStateChanges() {
    if (!isFirebaseAvailable) return const Stream<Owner?>.empty();
    return _auth.authStateChanges().map(_ownerFromUser);
  }

  Future<Owner> signInWithGoogle() async {
    if (!isFirebaseAvailable) {
      throw const AuthException(
        'Firebase is not configured. Add your Firebase credentials or try '
        'the preview session.',
        code: 'firebase-not-configured',
      );
    }
    if (!AppConfig.hasGoogleSignInConfig) {
      throw const AuthException(
        'Google Sign-In needs a Web client ID. Pass GOOGLE_WEB_CLIENT_ID '
        'with --dart-define.',
        code: 'google-client-missing',
      );
    }

    try {
      await _ensureGoogleInitialized();

      final GoogleSignInAccount account = await GoogleSignIn.instance
          .authenticate(scopeHint: const <String>['email']);

      final String? idToken = account.authentication.idToken;
      if (idToken == null || idToken.isEmpty) {
        throw const AuthException(
          'Google did not return an ID token. Check that the Android and '
          'Web OAuth clients belong to the same Firebase project.',
          code: 'missing-id-token',
        );
      }

      final OAuthCredential credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );
      final UserCredential userCredential = await _auth.signInWithCredential(
        credential,
      );
      final Owner? owner = _ownerFromUser(userCredential.user);
      if (owner == null) {
        throw const AuthException(
          'Sign-in completed, but the account could not be read.',
        );
      }
      return owner;
    } on GoogleSignInException catch (error) {
      throw AuthException(_googleMessage(error), code: error.code.name);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_firebaseMessage(error), code: error.code);
    } on AuthException {
      rethrow;
    } catch (error) {
      throw AuthException('Google Sign-In failed: $error');
    }
  }

  Future<void> signOut() async {
    if (!isFirebaseAvailable) return;
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {
      // The Google session may not have been initialized in this app run.
    }
    await _auth.signOut();
  }

  bool _googleInitialized = false;
  Future<void>? _googleInitialization;

  Future<void> _ensureGoogleInitialized() async {
    if (_googleInitialized) return;
    _googleInitialization ??= _initializeGoogle();
    try {
      await _googleInitialization;
      _googleInitialized = true;
    } catch (_) {
      _googleInitialization = null;
      rethrow;
    }
  }

  Future<void> _initializeGoogle() {
    final String? clientId = Platform.isIOS
        ? (AppConfig.googleIosClientId.isEmpty
              ? null
              : AppConfig.googleIosClientId)
        : (AppConfig.googleAndroidClientId.isEmpty
              ? null
              : AppConfig.googleAndroidClientId);

    return GoogleSignIn.instance.initialize(
      clientId: clientId,
      serverClientId: AppConfig.googleWebClientId,
    );
  }

  Owner? _ownerFromUser(User? user) {
    if (user == null) return null;
    final String fallbackName = (user.email ?? 'Owner')
        .split('@')
        .first
        .replaceAll(RegExp(r'[._-]'), ' ');
    return Owner(
      uid: user.uid,
      name: (user.displayName?.trim().isNotEmpty ?? false)
          ? user.displayName!.trim()
          : fallbackName,
      email: user.email ?? '',
      photoUrl: user.photoURL,
    );
  }

  String _googleMessage(GoogleSignInException error) {
    switch (error.code) {
      case GoogleSignInExceptionCode.canceled:
        return 'Sign-in was cancelled.';
      case GoogleSignInExceptionCode.providerConfigurationError:
        return 'Google Sign-In is misconfigured. Verify your OAuth client IDs.';
      case GoogleSignInExceptionCode.clientConfigurationError:
        return 'Google Sign-In is not configured for this platform.';
      case GoogleSignInExceptionCode.uiUnavailable:
        return 'Google Sign-In is unavailable right now. Try again shortly.';
      case GoogleSignInExceptionCode.userMismatch:
        return 'A different Google account is already signed in.';
      default:
        return error.description ?? 'Google Sign-In failed. Please try again.';
    }
  }

  String _firebaseMessage(FirebaseAuthException error) {
    switch (error.code) {
      case 'network-request-failed':
        return 'No internet connection. Check your network and try again.';
      case 'invalid-credential':
      case 'invalid-id-token':
        return 'Google could not verify this sign-in. Try again.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'operation-not-allowed':
        return 'Google sign-in is not enabled in the Firebase console.';
      case 'account-exists-with-different-credential':
        return 'This email is already linked to another sign-in method.';
      default:
        return error.message ?? 'Authentication failed. Please try again.';
    }
  }
}
