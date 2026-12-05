import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notecalc/core/theme/app_theme.dart';
import 'package:notecalc/data/db/app_database.dart';
import 'package:notecalc/data/providers/data_providers.dart';
import 'package:notecalc/data/repositories/notes_repository.dart';
import 'package:notecalc/data/repositories/tags_repository.dart';
import 'package:notecalc/features/lock/services/lock_auth_service.dart';
import 'package:notecalc/features/lock/services/lock_platform_service.dart';
import 'package:notecalc/features/notes/presentation/note_editor_screen.dart';
import 'package:notecalc/features/notes/presentation/notes_list_screen.dart';
import 'package:notecalc/features/settings/providers/settings_providers.dart';

import 'helpers/test_db.dart';

/// Deterministic stand-in for `local_auth`.
class FakeLockAuthService implements LockAuthService {
  FakeLockAuthService(this.results);

  final List<LockAuthResult> results;
  int calls = 0;

  @override
  Future<LockAuthResult> authenticate(String reason) async {
    calls++;
    if (results.isEmpty) return LockAuthResult.failed;
    return results.removeAt(0);
  }
}

class FakeLockPlatformService implements LockPlatformService {
  bool secure = false;
  bool openedSettings = false;

  @override
  Future<void> setSecure(bool secure) async {
    this.secure = secure;
  }

  @override
  Future<bool> openSecuritySettings() async {
    openedSettings = true;
    return true;
  }
}

void main() {
  late AppDatabase db;
  late NotesRepository notes;
  var dbClosed = false;

  setUp(() {
    db = openTestDatabase();
    dbClosed = false;
    notes = NotesRepository(db);
  });

  tearDown(() async {
    if (!dbClosed) await db.close();
  });

  List<Override> overrides({
    required FakeLockAuthService auth,
    required FakeLockPlatformService platform,
    AutoLockDelay? autoLock,
  }) =>
      [
        appDatabaseProvider.overrideWithValue(db),
        lockAuthServiceProvider.overrideWithValue(auth),
        lockPlatformServiceProvider.overrideWithValue(platform),
        if (autoLock != null)
          autoLockDelayProvider.overrideWith(
            () => AutoLockDelayNotifier(autoLock),
          ),
      ];

  Widget app(Widget home, List<Override> overrides) => ProviderScope(
        overrides: overrides,
        child: MaterialApp(theme: AppTheme.light, home: home),
      );

  /// Pumps past the editor's initial spinner and its first-load animations.
  /// `pumpAndSettle` alone would keep pumping the spinner if a load stalls.
  Future<void> settleEditor(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
  }

  Future<void> pumpEditor(WidgetTester tester, Widget widget) async {
    await tester.pumpWidget(widget);
    await settleEditor(tester);
  }

  test('auto-lock delay round trips through settings', () async {
    final repo = SettingsRepository(db);
    expect(await repo.getAutoLockDelay(), AutoLockDelay.thirtySeconds);

    await repo.setAutoLockDelay(AutoLockDelay.immediately);
    expect(await repo.getAutoLockDelay(), AutoLockDelay.immediately);
  });

  test('locked notes match title only, never content or tags', () async {
    final id = await notes.createNote(
      title: 'Secret plans',
      content: 'coffee 150',
    );
    final tags = TagsRepository(db);
    final tag = await tags.findOrCreateTag('hidden-tag');
    await tags.setTagsForNote(id, [tag.id]);
    await notes.updateNote(id: id, isLocked: true);

    expect(await notes.searchNotes('coffee').first, isEmpty);
    expect(await notes.searchNotes('hidden-tag').first, isEmpty);

    final byTitle = await notes.searchNotes('Secret').first;
    expect(byTitle.single.id, id);
  });

  testWidgets('locked note shows a lock icon and masks preview and total',
      (tester) async {
    final id = await notes.createNote(
      title: 'Secret plans',
      content: 'coffee 150',
      total: 150,
    );
    await notes.updateNote(id: id, isLocked: true);

    final auth = FakeLockAuthService([]);
    final platform = FakeLockPlatformService();

    try {
      await tester.pumpWidget(
        app(const NotesListScreen(), overrides(auth: auth, platform: platform)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Secret plans'), findsOneWidget);
      expect(find.byIcon(Icons.lock_rounded), findsWidgets);
      expect(find.text('••••••••••'), findsOneWidget);
      expect(find.text('••••'), findsOneWidget);
      expect(find.text('coffee 150'), findsNothing);
      expect(find.textContaining('150'), findsNothing);
    } finally {
      dbClosed = true;
      await disposeWidgetTreeAndDb(tester, db);
    }
  });

  testWidgets('successful authentication unlocks the note', (tester) async {
    final id = await notes.createNote(
      title: 'Secret plans',
      content: 'coffee 150',
      total: 150,
    );
    await notes.updateNote(id: id, isLocked: true);

    final auth = FakeLockAuthService([LockAuthResult.success]);
    final platform = FakeLockPlatformService();

    try {
      await pumpEditor(
        tester,
        app(
          NoteEditorScreen(noteId: id),
          overrides(auth: auth, platform: platform),
        ),
      );

      expect(auth.calls, 1);
      expect(find.text('This note is locked'), findsNothing);
      expect(find.text('coffee 150'), findsOneWidget);
      expect(platform.secure, isTrue);
    } finally {
      dbClosed = true;
      await disposeWidgetTreeAndDb(tester, db);
    }
  });

  testWidgets('failed authentication keeps the note closed', (tester) async {
    final id = await notes.createNote(
      title: 'Secret plans',
      content: 'coffee 150',
      total: 150,
    );
    await notes.updateNote(id: id, isLocked: true);

    final auth = FakeLockAuthService([LockAuthResult.failed]);
    final platform = FakeLockPlatformService();

    try {
      await pumpEditor(
        tester,
        app(
          NoteEditorScreen(noteId: id),
          overrides(auth: auth, platform: platform),
        ),
      );

      expect(find.text('This note is locked'), findsOneWidget);
      expect(find.text('Unlock'), findsOneWidget);
      expect(find.text('coffee 150'), findsNothing);
    } finally {
      dbClosed = true;
      await disposeWidgetTreeAndDb(tester, db);
    }
  });

  testWidgets('unavailable authentication offers to open security settings',
      (tester) async {
    final id = await notes.createNote(title: 'Secret plans');
    await notes.updateNote(id: id, isLocked: true);

    final auth = FakeLockAuthService([LockAuthResult.unavailable]);
    final platform = FakeLockPlatformService();

    try {
      await pumpEditor(
        tester,
        app(
          NoteEditorScreen(noteId: id),
          overrides(auth: auth, platform: platform),
        ),
      );

      expect(find.text('Set up a screen lock'), findsOneWidget);
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(platform.openedSettings, isTrue);
    } finally {
      dbClosed = true;
      await disposeWidgetTreeAndDb(tester, db);
    }
  });

  testWidgets('lock action authenticates and sets isLocked', (tester) async {
    final id = await notes.createNote(
      title: 'Private',
      content: 'coffee 150',
      total: 150,
    );

    final auth = FakeLockAuthService([LockAuthResult.success]);
    final platform = FakeLockPlatformService();

    try {
      await pumpEditor(
        tester,
        app(
          NoteEditorScreen(noteId: id),
          overrides(auth: auth, platform: platform),
        ),
      );

      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lock note'));
      await tester.pumpAndSettle();

      expect(auth.calls, 1);
      expect((await notes.getNoteById(id))!.isLocked, isTrue);
      expect(find.text('This note is locked'), findsOneWidget);
    } finally {
      dbClosed = true;
      await disposeWidgetTreeAndDb(tester, db);
    }
  });

  testWidgets('unlock action authenticates and clears isLocked', (tester) async {
    final id = await notes.createNote(
      title: 'Private',
      content: 'coffee 150',
      total: 150,
    );
    await notes.updateNote(id: id, isLocked: true);

    final auth = FakeLockAuthService(
      [LockAuthResult.success, LockAuthResult.success],
    );
    final platform = FakeLockPlatformService();

    try {
      await pumpEditor(
        tester,
        app(
          NoteEditorScreen(noteId: id),
          overrides(auth: auth, platform: platform),
        ),
      );

      await tester.tap(find.byIcon(Icons.more_vert_rounded));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unlock note'));
      await tester.pumpAndSettle();

      expect(auth.calls, 2);
      expect((await notes.getNoteById(id))!.isLocked, isFalse);
      expect(find.text('coffee 150'), findsOneWidget);
    } finally {
      dbClosed = true;
      await disposeWidgetTreeAndDb(tester, db);
    }
  });

  testWidgets('an open locked note closes when the app is backgrounded',
      (tester) async {
    final id = await notes.createNote(
      title: 'Private',
      content: 'coffee 150',
      total: 150,
    );
    await notes.updateNote(id: id, isLocked: true);

    final auth = FakeLockAuthService([LockAuthResult.success]);
    final platform = FakeLockPlatformService();

    try {
      await tester.pumpWidget(
        ProviderScope(
          overrides: overrides(
            auth: auth,
            platform: platform,
            autoLock: AutoLockDelay.immediately,
          ),
          child: MaterialApp(
            theme: AppTheme.light,
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => NoteEditorScreen(noteId: id),
                      ),
                    ),
                    child: const Text('Open note'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open note'));
      await settleEditor(tester);
      expect(find.text('coffee 150'), findsOneWidget);

      // Backgrounding closes the note immediately. Frames are suspended while
      // the app is paused, so resume (as the OS would when the user returns)
      // before asserting that the editor popped.
      tester.binding
          .handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding
          .handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding
          .handleAppLifecycleStateChanged(AppLifecycleState.paused);
      tester.binding
          .handleAppLifecycleStateChanged(AppLifecycleState.hidden);
      tester.binding
          .handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      tester.binding
          .handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pumpAndSettle();

      expect(find.text('Open note'), findsOneWidget);
      expect(find.text('coffee 150'), findsNothing);
    } finally {
      dbClosed = true;
      await disposeWidgetTreeAndDb(tester, db);
    }
  });
}
