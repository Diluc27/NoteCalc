import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';

import 'package:notecalc/core/theme/app_theme.dart';
import 'package:notecalc/core/widgets/empty_state.dart';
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

import '../helpers/test_db.dart';

/// Allows tiny anti-aliasing differences between host platforms while still
/// failing on real visual regressions. Goldens are generated on Windows and
/// compared on the Linux CI runner, so an exact byte match is too brittle.
class _TolerantLocalFileComparator extends LocalFileComparator {
  _TolerantLocalFileComparator(super.testFile);

  static const _channelTolerance = 12;
  static const _maxDifferingPixelRatio = 0.02;

  @override
  Future<bool> compare(Uint8List imageBytes, Uri golden) async {
    final goldenBytes = Uint8List.fromList(await getGoldenBytes(golden));
    final result =
        await GoldenFileComparator.compareLists(imageBytes, goldenBytes);
    if (result.passed) return true;

    final actual = img.decodePng(imageBytes);
    final expected = img.decodePng(goldenBytes);
    if (actual == null || expected == null) {
      throw FlutterError('Golden "$golden" could not be decoded as PNG.');
    }
    if (actual.width != expected.width || actual.height != expected.height) {
      throw FlutterError(
        'Golden "$golden" size mismatch: '
        '${actual.width}x${actual.height} vs '
        '${expected.width}x${expected.height}.',
      );
    }

    var differing = 0;
    final total = actual.width * actual.height;
    for (var y = 0; y < actual.height; y++) {
      for (var x = 0; x < actual.width; x++) {
        final a = actual.getPixel(x, y);
        final b = expected.getPixel(x, y);
        if ((a.r - b.r).abs() > _channelTolerance ||
            (a.g - b.g).abs() > _channelTolerance ||
            (a.b - b.b).abs() > _channelTolerance ||
            (a.a - b.a).abs() > _channelTolerance) {
          differing++;
        }
      }
    }

    final ratio = differing / total;
    if (ratio <= _maxDifferingPixelRatio) return true;

    throw FlutterError(
      'Golden "$golden" differs: '
      '${(ratio * 100).toStringAsFixed(2)}% of pixels '
      '(allowed ${_maxDifferingPixelRatio * 100}%).',
    );
  }
}

final _now = DateTime(2026, 12, 1, 12);

final _folder = Folder(
  id: 1,
  name: 'Coffee Log',
  createdAt: _now,
  emoji: '☕',
  color: null,
);

Note _note({
  required int id,
  required String title,
  required String content,
  required double total,
  int? folderId,
  bool pinned = false,
  Duration age = const Duration(hours: 2),
}) =>
    Note(
      id: id,
      title: title,
      content: content,
      folderId: folderId,
      total: total,
      isLocked: false,
      createdAt: _now.subtract(age),
      updatedAt: DateTime.now().subtract(age),
      isPinned: pinned,
    );

final _notes = [
  _note(
    id: 1,
    title: 'Morning Coffee Run',
    content: 'coffee 150\ncroissant 65\ntip 20',
    total: 235,
    folderId: 1,
    pinned: true,
  ),
  _note(
    id: 2,
    title: 'Goa Trip Expenses',
    content: 'flight 4200\nhotel 3100\nbeach cafe coffee 120',
    total: 7420,
    folderId: 1,
    age: const Duration(days: 1),
  ),
  _note(
    id: 3,
    title: 'Movie Night',
    content: 'tickets 400\npopcorn 180',
    total: 580,
    age: const Duration(days: 3),
  ),
];

Future<void> _loadFonts() async {
  for (final entry in {
    'Inter-Regular.ttf': null,
    'Inter-Medium.ttf': null,
    'Inter-SemiBold.ttf': null,
  }.entries) {
    final loader = FontLoader('Inter')
      ..addFont(rootBundle.load('assets/fonts/${entry.key}'));
    await loader.load();
  }

  // Material icons ship with the framework bundle; load them so goldens show
  // real glyphs instead of boxes.
  final icons = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await icons.load();
}

Widget _app({
  required Widget home,
  required ThemeData theme,
  List<Override> overrides = const [],
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: theme,
      home: home,
    ),
  );
}

Future<void> _pumpScreen(
  WidgetTester tester,
  Widget app, {
  Size size = const Size(390, 844),
}) async {
  tester.view.devicePixelRatio = 1.0;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(app);
  await tester.pumpAndSettle();
}

void main() {
  goldenFileComparator = _TolerantLocalFileComparator(
    Uri.file(
      '${Directory.current.path}/test/golden/screens_golden_test.dart',
    ),
  );

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadFonts();
  });

  final notesOverrides = <Override>[
    activeNotesProvider.overrideWith((ref) => Stream.value(_notes)),
    foldersListProvider.overrideWith((ref) => Stream.value([_folder])),
    allTagsProvider.overrideWith((ref) => Stream.value(const [])),
    noteTagMapProvider.overrideWith((ref) => Stream.value(const {})),
  ];

  group('notes list golden', () {
    testWidgets('light', (tester) async {
      await _pumpScreen(
        tester,
        _app(
          home: const NotesListScreen(),
          theme: AppTheme.light,
          overrides: notesOverrides,
        ),
      );
      await expectLater(
        find.byType(NotesListScreen),
        matchesGoldenFile('goldens/notes_list_light.png'),
      );
    });

    testWidgets('dark', (tester) async {
      await _pumpScreen(
        tester,
        _app(
          home: const NotesListScreen(),
          theme: AppTheme.dark,
          overrides: notesOverrides,
        ),
      );
      await expectLater(
        find.byType(NotesListScreen),
        matchesGoldenFile('goldens/notes_list_dark.png'),
      );
    });

    testWidgets('pure black dark', (tester) async {
      await _pumpScreen(
        tester,
        _app(
          home: const NotesListScreen(),
          theme: AppTheme.darkPureBlack,
          overrides: notesOverrides,
        ),
      );
      await expectLater(
        find.byType(NotesListScreen),
        matchesGoldenFile('goldens/notes_list_pure_black.png'),
      );
    });
  });

  group('editor golden', () {
    late AppDatabase db;
    late int noteId;
    var dbClosed = false;

    setUp(() async {
      db = openTestDatabase();
      dbClosed = false;
      noteId = await NotesRepository(db).createNote(title: 'Morning Coffee Run');
      await NotesRepository(db).updateNote(
        id: noteId,
        content: 'coffee 150\ncroissant 65\ntip 20\noat milk',
        total: 235,
      );
    });

    tearDown(() async {
      if (!dbClosed) await db.close();
    });

    testWidgets('light', (tester) async {
      try {
        await _pumpScreen(
          tester,
          _app(
            home: NoteEditorScreen(noteId: noteId),
            theme: AppTheme.light,
            overrides: [appDatabaseProvider.overrideWithValue(db)],
          ),
        );
        await expectLater(
          find.byType(NoteEditorScreen),
          matchesGoldenFile('goldens/editor_light.png'),
        );
      } finally {
        dbClosed = true;
        await disposeWidgetTreeAndDb(tester, db);
      }
    });

    testWidgets('dark', (tester) async {
      try {
        await _pumpScreen(
          tester,
          _app(
            home: NoteEditorScreen(noteId: noteId),
            theme: AppTheme.dark,
            overrides: [appDatabaseProvider.overrideWithValue(db)],
          ),
        );
        await expectLater(
          find.byType(NoteEditorScreen),
          matchesGoldenFile('goldens/editor_dark.png'),
        );
      } finally {
        dbClosed = true;
        await disposeWidgetTreeAndDb(tester, db);
      }
    });
  });

  group('settings golden', () {
    final overrides = <Override>[
      foldersListProvider.overrideWith((ref) => Stream.value([_folder])),
      appVersionProvider.overrideWith((ref) async => '1.0.0 (1)'),
    ];

    testWidgets('light', (tester) async {
      await _pumpScreen(
        tester,
        _app(
          home: const SettingsScreen(),
          theme: AppTheme.light,
          overrides: overrides,
        ),
      );
      await expectLater(
        find.byType(SettingsScreen),
        matchesGoldenFile('goldens/settings_light.png'),
      );
    });

    testWidgets('dark', (tester) async {
      await _pumpScreen(
        tester,
        _app(
          home: const SettingsScreen(),
          theme: AppTheme.dark,
          overrides: overrides,
        ),
      );
      await expectLater(
        find.byType(SettingsScreen),
        matchesGoldenFile('goldens/settings_dark.png'),
      );
    });
  });

  group('empty states', () {
    testWidgets('folders empty illustrates a folder and offers an action',
        (tester) async {
      await _pumpScreen(
        tester,
        _app(
          home: const FoldersScreen(),
          theme: AppTheme.light,
          overrides: [
            foldersListProvider.overrideWith((ref) => Stream.value(const [])),
            unfiledNoteCountProvider.overrideWith((ref) async => 0),
          ],
        ),
      );
      expect(find.text('No folders yet'), findsOneWidget);
      expect(find.text('Create first folder'), findsOneWidget);
      expect(find.byType(EmptyIllustration), findsOneWidget);
    });

    testWidgets('search empty offers a clear action', (tester) async {
      await _pumpScreen(
        tester,
        _app(
          home: const SearchScreen(),
          theme: AppTheme.light,
          overrides: [
            searchResultsProvider('coffee')
                .overrideWith((ref) => Stream.value(const [])),
          ],
        ),
      );
      await tester.enterText(find.byType(TextField), 'coffee');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();

      expect(find.text('No results found'), findsOneWidget);
      expect(find.text('Clear search'), findsOneWidget);
    });

    testWidgets('trash empty state is available to the trash screen',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: EmptyState(
              kind: EmptyIllustrationKind.trash,
              title: 'Trash is empty',
              body: 'Deleted notes stay here for 30 days before they go away.',
            ),
          ),
        ),
      );
      expect(find.text('Trash is empty'), findsOneWidget);
      expect(find.byType(EmptyIllustration), findsOneWidget);
    });
  });
}
