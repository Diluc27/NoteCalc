import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

/// Outcome of a local-authentication attempt.
///
/// [unavailable] means the device has no secure screen lock at all, so the UI
/// must explain how to set one up instead of retrying.
enum LockAuthResult { success, failed, cancelled, unavailable, error }

/// Thin seam around `local_auth` so widget tests can mock authentication.
abstract class LockAuthService {
  Future<LockAuthResult> authenticate(String reason);
}

/// Production implementation backed by biometrics with the device PIN,
/// pattern or passcode as the fallback.
class LocalLockAuthService implements LockAuthService {
  LocalLockAuthService([LocalAuthentication? auth])
      : _auth = auth ?? LocalAuthentication();

  final LocalAuthentication _auth;

  @override
  Future<LockAuthResult> authenticate(String reason) async {
    try {
      if (!await _auth.isDeviceSupported()) {
        return LockAuthResult.unavailable;
      }
      final authenticated = await _auth.authenticate(
        localizedReason: reason,
        // Fallback to the device PIN / pattern / passcode is intentional.
        biometricOnly: false,
        persistAcrossBackgrounding: true,
      );
      return authenticated ? LockAuthResult.success : LockAuthResult.failed;
    } on LocalAuthException catch (error) {
      return switch (error.code) {
        LocalAuthExceptionCode.noCredentialsSet ||
        LocalAuthExceptionCode.noBiometricHardware =>
          LockAuthResult.unavailable,
        LocalAuthExceptionCode.userCanceled ||
        LocalAuthExceptionCode.systemCanceled ||
        LocalAuthExceptionCode.timeout =>
          LockAuthResult.cancelled,
        _ => LockAuthResult.failed,
      };
    } catch (_) {
      return LockAuthResult.error;
    }
  }
}

final lockAuthServiceProvider = Provider<LockAuthService>((ref) {
  return LocalLockAuthService();
});
