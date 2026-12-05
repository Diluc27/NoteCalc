import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notecalc/core/theme/app_theme.dart';
import 'package:notecalc/data/db/app_database.dart';
import 'package:notecalc/data/providers/data_providers.dart';
import 'package:notecalc/data/repositories/notes_repository.dart';
import 'package:notecalc/features/lock/services/lock_auth_service.dart';
import 'package:notecalc/features/lock/services/lock_platform_service.dart';
import 'package:notecalc/features/notes/presentation/note_editor_screen.dart';
import 'package:notecalc/l10n/generated/app_localizations.dart';

import 'helpers/test_db.dart';

class _FakeLockAuthService implements LockAuthService {
  @override
  Future<LockAuthResult> authenticate(String reason) async =>
      LockAuthResult.success;
}

class _FakeLockPlatformService implements LockPlatformService {
  @override
  Future<void> setSecure(bool secure) async {}

  @override
  Future<bool> openSecuritySettings() async => false;
}

void main() {
  late AppDatabase db;
  late NotesRepository notes;

  setUp(() {
    db = openTestDatabase();
    notes = NotesRepository(db);
  });

  Widget app(Widget home) => ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          lockAuthServiceProvider.overrideWithValue(_FakeLockAuthService()),
          lockPlatformServiceProvider.overrideWithValue(_FakeLockPlatformService()),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: home,
        ),
      );

  testWidgets('flushes pending autosave when app is paused', (tester) async {
    final id = await notes.createNote(title: 'Original', content: 'old');
    try {
      await tester.pumpWidget(app(NoteEditorScreen(noteId: id)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // Type into the title field without waiting for the 500ms debounce.
      final titleField = find.byType(TextField).first;
      await tester.enterText(titleField, 'Unsaved title');
      await tester.pump();

      // Simulate app going to background before debounce fires.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();

      final saved = await notes.getNoteById(id);
      expect(saved, isNotNull);
      expect(saved!.title, 'Unsaved title');
    } finally {
      // paused -> resumed is not a valid transition; step through inactive.
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await disposeWidgetTreeAndDb(tester, db);
    }
  });

  testWidgets('flushes pending autosave when app is inactive', (tester) async {
    final id = await notes.createNote(title: 'Original', content: 'old');
    try {
      await tester.pumpWidget(app(NoteEditorScreen(noteId: id)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      final titleField = find.byType(TextField).first;
      await tester.enterText(titleField, 'Inactive save');
      await tester.pump();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 100));
      });
      await tester.pump();

      final saved = await notes.getNoteById(id);
      expect(saved!.title, 'Inactive save');
    } finally {
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await disposeWidgetTreeAndDb(tester, db);
    }
  });
}
