import 'package:local_auth/local_auth.dart';

enum BiometricStatus { authenticated, canceled, unavailable, failed }

class BiometricResult {
  const BiometricResult(this.status, {this.message});

  final BiometricStatus status;
  final String? message;

  bool get isSuccess => status == BiometricStatus.authenticated;
}

/// Wraps local authentication so the export bloc stays platform-agnostic.
class BiometricService {
  BiometricService({LocalAuthentication? localAuthentication})
    : _auth = localAuthentication ?? LocalAuthentication();

  final LocalAuthentication _auth;

  Future<BiometricResult> authenticate({
    String reason = 'Confirm your identity to export the collected feedback.',
  }) async {
    try {
      final bool supported = await _auth.isDeviceSupported();
      if (!supported) {
        return const BiometricResult(
          BiometricStatus.unavailable,
          message:
              'No screen lock is set up. Add a fingerprint, face unlock, or '
              'device PIN in your device settings, then try again.',
        );
      }

      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: reason,
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );

      if (didAuthenticate) {
        return const BiometricResult(BiometricStatus.authenticated);
      }
      return const BiometricResult(
        BiometricStatus.canceled,
        message: 'Authentication was cancelled. Nothing was exported.',
      );
    } on LocalAuthException catch (error) {
      switch (error.code) {
        case LocalAuthExceptionCode.userCanceled:
        case LocalAuthExceptionCode.systemCanceled:
        case LocalAuthExceptionCode.userRequestedFallback:
        case LocalAuthExceptionCode.timeout:
          return const BiometricResult(
            BiometricStatus.canceled,
            message: 'Authentication was cancelled. Nothing was exported.',
          );
        case LocalAuthExceptionCode.noBiometricHardware:
        case LocalAuthExceptionCode.noBiometricsEnrolled:
        case LocalAuthExceptionCode.noCredentialsSet:
          return const BiometricResult(
            BiometricStatus.unavailable,
            message:
                'Set up a screen lock or biometric unlock in your device '
                'settings before exporting.',
          );
        case LocalAuthExceptionCode.temporaryLockout:
        case LocalAuthExceptionCode.biometricLockout:
          return const BiometricResult(
            BiometricStatus.failed,
            message:
                'Authentication is temporarily locked. Unlock your device '
                'manually and try again.',
          );
        default:
          return BiometricResult(
            BiometricStatus.failed,
            message: error.description ?? 'Authentication failed.',
          );
      }
    } catch (error) {
      return BiometricResult(
        BiometricStatus.failed,
        message: 'Authentication could not start: $error',
      );
    }
  }
}
