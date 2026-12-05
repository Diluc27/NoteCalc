import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notecalc/core/theme/app_theme.dart';
import 'package:notecalc/data/db/app_database.dart';
import 'package:notecalc/data/providers/data_providers.dart';
import 'package:notecalc/data/repositories/notes_repository.dart';
import 'package:notecalc/features/folders/presentation/folders_screen.dart';
import 'package:notecalc/features/folders/providers/folders_providers.dart';
import 'package:notecalc/features/notes/presentation/note_editor_screen.dart';
import 'package:notecalc/features/notes/presentation/notes_list_screen.dart';
import 'package:notecalc/features/notes/providers/notes_providers.dart';
import 'package:notecalc/features/search/presentation/search_screen.dart';
import 'package:notecalc/features/search/providers/search_providers.dart';
import 'package:notecalc/features/settings/presentation/settings_screen.dart';
import 'package:notecalc/features/settings/providers/settings_providers.dart';

import 'helpers/test_db.dart';

/// Phase 6 requires every screen to stay legible at 200% text size. These
/// tests pump each major screen at that scale and fail on any layout overflow.
final _now = DateTime(2026, 12, 1, 12);
final _folder = Folder(
  id: 1,
  name: 'Coffee Log',
  createdAt: _now,
  emoji: '☕',
  color: null,
);
final _notes = [
  Note(
    id: 1,
    title: 'Morning Coffee Run',
    content: 'coffee 150\ncroissant 65\ntip 20',
    folderId: 1,
    total: 235,
    isLocked: false,
    createdAt: _now,
    updatedAt: _now,
    isPinned: true,
  ),
  Note(
    id: 2,
    title: 'Goa Trip Expenses',
    content: 'flight 4200\nhotel 3100',
    folderId: null,
    total: 7300,
    isLocked: false,
    createdAt: _now,
    updatedAt: _now,
    isPinned: false,
  ),
];

Widget _scaledApp({
  required Widget home,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: AppTheme.light,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(2)),
        child: child!,
      ),
      home: home,
    ),
  );
}

Future<void> _pumpPhone(WidgetTester tester, Widget widget) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(widget);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('notes list at 200% text has no overflow', (tester) async {
    await _pumpPhone(
      tester,
      _scaledApp(
        home: const NotesListScreen(),
        overrides: [
          activeNotesProvider.overrideWith((ref) => Stream.value(_notes)),
          foldersListProvider.overrideWith((ref) => Stream.value([_folder])),
          allTagsProvider.overrideWith((ref) => Stream.value(const [])),
          noteTagMapProvider.overrideWith((ref) => Stream.value(const {})),
        ],
      ),
    );

    expect(find.text('Morning Coffee Run'), findsOneWidget);
    expect(find.text('New note'), findsOneWidget);
  });

  testWidgets('editor at 200% text has no overflow', (tester) async {
    final db = openTestDatabase();
    try {
      final id =
          await NotesRepository(db).createNote(title: 'Morning Coffee Run');
      await NotesRepository(db).updateNote(
        id: id,
        content: 'coffee 150\ncroissant 65\ntip 20\noat milk',
        total: 235,
      );

      await _pumpPhone(
        tester,
        _scaledApp(
          home: NoteEditorScreen(noteId: id),
          overrides: [appDatabaseProvider.overrideWithValue(db)],
        ),
      );

      expect(find.text('Total'), findsOneWidget);
      expect(find.text('4 lines'), findsOneWidget);
      expect(find.byTooltip('Copy total'), findsOneWidget);
    } finally {
      await disposeWidgetTreeAndDb(tester, db);
    }
  });

  testWidgets('settings at 200% text has no overflow', (tester) async {
    await _pumpPhone(
      tester,
      _scaledApp(
        home: const SettingsScreen(),
        overrides: [
          foldersListProvider.overrideWith((ref) => Stream.value([_folder])),
          appVersionProvider.overrideWith((ref) async => '1.0.0 (1)'),
        ],
      ),
    );

    expect(find.text('Pure black dark mode'), findsOneWidget);
  });

  testWidgets('folders at 200% text has no overflow', (tester) async {
    await _pumpPhone(
      tester,
      _scaledApp(
        home: const FoldersScreen(),
        overrides: [
          foldersListProvider.overrideWith((ref) => Stream.value([_folder])),
          noteCountPerFolderProvider.overrideWith((ref) => {1: 2}),
          unfiledNoteCountProvider.overrideWith((ref) async => 0),
        ],
      ),
    );

    expect(find.text('Coffee Log'), findsOneWidget);
  });

  testWidgets('search at 200% text has no overflow', (tester) async {
    await _pumpPhone(
      tester,
      _scaledApp(
        home: const SearchScreen(),
        overrides: [
          searchResultsProvider('coffee')
              .overrideWith((ref) => Stream.value(_notes)),
        ],
      ),
    );
    await tester.enterText(find.byType(TextField), 'coffee');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();

    expect(find.text('2 RESULTS'), findsOneWidget);
  });
}
