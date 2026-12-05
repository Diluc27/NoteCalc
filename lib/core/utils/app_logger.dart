import 'package:flutter/foundation.dart';

/// Minimal local logger. Keeps the last errors in memory for debugging and
/// prints them in debug/profile. No network, no PII.
class AppLogger {
  AppLogger._();

  static final List<String> _recent = <String>[];
  static const int _maxEntries = 100;

  static List<String> get recent => List.unmodifiable(_recent);

  static void error(String source, Object error, [StackTrace? stack]) {
    final entry = '[$source] $error';
    _recent.add(entry);
    if (stack != null) {
      _recent.add(stack.toString());
    }
    while (_recent.length > _maxEntries) {
      _recent.removeAt(0);
    }
    debugPrint(entry);
    if (stack != null) {
      debugPrint(stack.toString());
    }
  }
}
