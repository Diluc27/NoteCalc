import 'dart:async';

import 'package:notecalc/core/widgets/empty_state.dart';

/// Shared test bootstrap.
///
/// The empty-state illustration drifts on a repeating ticker. Repeating
/// animations never settle, so `pumpAndSettle` would time out in every widget
/// and golden test that shows an empty screen. The ambient float has its own
/// dedicated test (which temporarily switches it back on) and is disabled for
/// the rest of the suite.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  EmptyIllustration.idleMotionEnabled = false;
  await testMain();
}
