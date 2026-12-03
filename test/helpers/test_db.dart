import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notecalc/data/db/app_database.dart';

/// Opens an isolated in-memory Drift database for tests without touching
/// on-disk app storage.
AppDatabase openTestDatabase() => AppDatabase(NativeDatabase.memory());

/// Replaces the mounted widget tree with an empty placeholder and advances the
/// test clock so Riverpod `StreamProvider` disposals and Drift's
/// `StreamQueryStore.markAsClosed` zero-duration cleanup timers flush before
/// `postTest` checks `!timersPending`.
///
/// When [db] is supplied, closes it afterward via [WidgetTester.runAsync] so
/// closing Drift's executor never deadlocks after `FakeAsync` stops pumping.
Future<void> disposeWidgetTreeAndDb(
  WidgetTester tester, [
  AppDatabase? db,
]) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(Duration.zero);
  await tester.pump(const Duration(milliseconds: 1));
  if (db != null) {
    await tester.runAsync(() => db.close());
  }
}
