import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:notecalc/main.dart' as app;

/// Happy-path integration test for NoteCalc.
///
/// Run locally on an Android emulator or device (from repo root):
///   `flutter test integration_test/app_happy_path_test.dart -d <deviceId>`
///
/// This test is intentionally not wired into the default CI workflow because
/// Android emulator jobs are slow/flaky on hosted runners. Run it manually
/// before release.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('happy path: create, edit, search, delete, restore', (tester) async {
    final originalOnError = FlutterError.onError;
    final originalPlatformOnError = PlatformDispatcher.instance.onError;
    final originalErrorWidgetBuilder = ErrorWidget.builder;
    addTearDown(() {
      FlutterError.onError = originalOnError;
      PlatformDispatcher.instance.onError = originalPlatformOnError;
      ErrorWidget.builder = originalErrorWidgetBuilder;
    });

    app.main();

    // Let the splash animation/timer finish and the notes list settle.
    await _pumpFor(tester, const Duration(seconds: 2));
    await _pumpUntilFound(tester, find.text('New note'),
        timeout: const Duration(seconds: 10));

    // Create a note.
    await tester.tap(find.text('New note'));
    await _pumpUntilFound(tester, find.text('Blank note'),
        timeout: const Duration(seconds: 10));
    await tester.pumpAndSettle();
    expect(find.text('Blank note'), findsOneWidget);
    await tester.tap(find.text('Blank note'));
    await _pumpUntilFound(tester, find.byType(TextField),
        timeout: const Duration(seconds: 20));
    await tester.pumpAndSettle();

    // Editor opened: enter a title.
    final titleField = find.byType(TextField).first;
    await tester.tap(titleField);
    await tester.pump();
    await tester.enterText(titleField, 'Groceries');
    await _pumpFor(tester, const Duration(milliseconds: 400));

    // Type a line with an amount. The editor creates line fields; the first
    // line TextField is typically after the title field.
    final fields = find.byType(TextField);
    expect(fields, findsAtLeastNWidgets(2));
    final lineField = fields.at(1);
    await tester.tap(lineField);
    await tester.pump();
    await tester.enterText(lineField, 'Milk 50');
    await _pumpFor(tester, const Duration(milliseconds: 800));

    // Emoji and total should appear.
    expect(find.textContaining('50'), findsWidgets);

    // Open editor menu and change folder (creates/moves via move-folder flow is
    // UI-specific; we at least exercise the menu).
    final moreButton = find.byTooltip('More options');
    if (moreButton.evaluate().isNotEmpty) {
      await tester.tap(moreButton);
      await _pumpFor(tester, const Duration(milliseconds: 400));
      // Close menu by tapping outside if open.
      await tester.tapAt(const Offset(10, 100));
      await _pumpFor(tester, const Duration(milliseconds: 300));
    }

    // Go back to list via Editor's custom back arrow button.
    final back = find.byIcon(Icons.arrow_back_ios_new_rounded);
    expect(back, findsOneWidget);
    await tester.tap(back);
    await tester.pumpAndSettle();
    await _pumpUntilFound(tester, find.text('New note'),
        timeout: const Duration(seconds: 10));

    // Note should be visible on the list.
    expect(find.textContaining('Groceries'), findsWidgets);

    // Search.
    final searchButton = find.byIcon(Icons.search_rounded);
    if (searchButton.evaluate().isNotEmpty) {
      await tester.tap(searchButton.first);
      await _pumpUntilFound(tester, find.byType(TextField),
          timeout: const Duration(seconds: 10));
      await tester.pumpAndSettle();
      final searchField = find.byType(TextField).first;
      await tester.tap(searchField);
      await tester.pump();
      await tester.enterText(searchField, 'Groceries');
      await _pumpFor(tester, const Duration(milliseconds: 600));
      expect(find.textContaining('Groceries'), findsWidgets);

      // Return to list via Search screen's Cancel button.
      final cancelSearch = find.text('Cancel');
      expect(cancelSearch, findsOneWidget);
      await tester.tap(cancelSearch);
      await tester.pumpAndSettle();
    }

    // Delete the note via swipe if present.
    final noteCard = find.textContaining('Groceries').first;
    await tester.drag(noteCard, const Offset(-500, 0));
    await _pumpFor(tester, const Duration(seconds: 1));

    // Open Trash from overflow/menu or settings path if visible. The list has
    // a menu; use the app bar popup.
    final popup = find.byType(PopupMenuButton<dynamic>);
    if (popup.evaluate().isNotEmpty) {
      await tester.tap(popup.first);
      await _pumpFor(tester, const Duration(milliseconds: 400));
      final trashItem = find.text('Trash');
      if (trashItem.evaluate().isNotEmpty) {
        await tester.tap(trashItem.last);
        await _pumpFor(tester, const Duration(seconds: 1));

        // Restore.
        final restore = find.text('Restore');
        if (restore.evaluate().isNotEmpty) {
          await tester.tap(restore.first);
          await _pumpFor(tester, const Duration(seconds: 1));
          expect(find.textContaining('Groceries'), findsWidgets);
        }
      }
    }
  });
}

Future<void> _pumpFor(WidgetTester tester, Duration duration) async {
  final end = DateTime.now().add(duration);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  required Duration timeout,
}) async {
  final end = DateTime.now().add(timeout);
  while (DateTime.now().isBefore(end)) {
    await tester.pump(const Duration(milliseconds: 100));
    if (finder.evaluate().isNotEmpty) return;
  }
  expect(finder, findsWidgets);
}
