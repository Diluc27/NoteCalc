import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Small platform bridge for two things Flutter cannot do on its own:
/// setting `FLAG_SECURE` while a private note is open (Android) and opening
/// the system security settings when no secure lock screen is configured.
///
/// Every call is best-effort: platforms without an implementation simply
/// return without throwing so the Dart side can fall back to instructions.
class LockPlatformService {
  static const MethodChannel _channel = MethodChannel('notecalc/lock');

  Future<void> setSecure(bool secure) async {
    try {
      await _channel.invokeMethod<void>('setSecure', {'secure': secure});
    } on MissingPluginException {
      // iOS and desktop have no FLAG_SECURE equivalent; see the known
      // limitation documented in the phase handoff.
    } on PlatformException {
      // Never let a security flag failure break note editing.
    }
  }

  /// Returns true when the platform accepted the request to open its security
  /// settings. iOS and desktop return false so the caller can show guidance.
  Future<bool> openSecuritySettings() async {
    try {
      await _channel.invokeMethod<void>('openSecuritySettings');
      return true;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
  }
}

final lockPlatformServiceProvider = Provider<LockPlatformService>((ref) {
  return LockPlatformService();
});
