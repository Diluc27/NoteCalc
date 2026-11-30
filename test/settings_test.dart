import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notecalc/data/db/app_database.dart';
import 'package:notecalc/data/providers/data_providers.dart';
import 'package:notecalc/data/repositories/notes_repository.dart';
import 'package:notecalc/features/notes/providers/notes_providers.dart';
import 'package:notecalc/features/settings/providers/settings_providers.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer.test(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(db)),
      ],
    );
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> setTimestamps(
    int id, {
    required DateTime created,
    required DateTime updated,
  }) {
    return (db.update(db.notes)..where((t) => t.id.equals(id))).write(
      NotesCompanion(
        createdAt: Value(created),
        updatedAt: Value(updated),
      ),
    );
  }

  group('settings provider persistence', () {
    test('every wired setting is written to the database', () async {
      await container.read(themeModeProvider.notifier).setMode(ThemeMode.dark);
      await container.read(pureBlackDarkProvider.notifier).set(true);
      await container.read(sortByProvider.notifier).set(SortBy.title);
      await container
          .read(sortDirectionProvider.notifier)
          .set(SortDirection.asc);
      await container.read(defaultFolderIdProvider.notifier).set(7);
      await container.read(currencySymbolProvider.notifier).set('₹');
      await container
          .read(numberGroupingProvider.notifier)
          .set(NumberGrouping.indian);

      // Read through a fresh repository so this proves persistence rather
      // than just the in-memory notifier state.
      final repo = SettingsRepository(db);
      expect(await repo.getThemeMode(), ThemeMode.dark);
      expect(await repo.getPureBlackDark(), isTrue);
      expect(await repo.getSortBy(), SortBy.title);
      expect(await repo.getSortDirection(), SortDirection.asc);
      expect(await repo.getDefaultFolderId(), 7);
      expect(await repo.getCurrencySymbol(), '₹');
      expect(await repo.getNumberGrouping(), NumberGrouping.indian);
    });

    test('clearing the default folder removes the stored value', () async {
      await container.read(defaultFolderIdProvider.notifier).set(3);
      await container.read(defaultFolderIdProvider.notifier).set(null);

      expect(await SettingsRepository(db).getDefaultFolderId(), isNull);
      expect(container.read(defaultFolderIdProvider), isNull);
    });

    test('default folder seeds the selected folder filter', () {
      final seeded = ProviderContainer.test(
        overrides: [
          selectedFolderProvider.overrideWith(
            () => SelectedFolderNotifier(7),
          ),
        ],
      );

      expect(seeded.read(selectedFolderProvider), 7);
      seeded.read(selectedFolderProvider.notifier).select(null);
      expect(seeded.read(selectedFolderProvider), isNull);
    });
  });

  group('notes sort behaviour', () {
    late NotesRepository repo;
    late int banana;
    late int apple;
    late int cherry;

    setUp(() async {
      repo = NotesRepository(db);
      banana = await repo.createNote(title: 'banana');
      apple = await repo.createNote(title: 'Apple');
      cherry = await repo.createNote(title: 'cherry');

      await setTimestamps(
        banana,
        created: DateTime(2024, 3),
        updated: DateTime(2024, 5),
      );
      await setTimestamps(
        apple,
        created: DateTime(2024, 1),
        updated: DateTime(2024, 6),
      );
      await setTimestamps(
        cherry,
        created: DateTime(2024, 2),
        updated: DateTime(2024, 4),
      );
    });

    test('sorts by title case-insensitively in both directions', () async {
      final asc = await repo
          .watchAllNotes(sortBy: SortBy.title, sortDirection: SortDirection.asc)
          .first;
      expect(asc.map((n) => n.title).toList(), ['Apple', 'banana', 'cherry']);

      final desc = await repo
          .watchAllNotes(sortBy: SortBy.title, sortDirection: SortDirection.desc)
          .first;
      expect(desc.map((n) => n.title).toList(), ['cherry', 'banana', 'Apple']);
    });

    test('sorts by creation date in both directions', () async {
      final asc = await repo
          .watchAllNotes(
              sortBy: SortBy.created, sortDirection: SortDirection.asc)
          .first;
      expect(asc.map((n) => n.title).toList(), ['Apple', 'cherry', 'banana']);

      final desc = await repo
          .watchAllNotes(
              sortBy: SortBy.created, sortDirection: SortDirection.desc)
          .first;
      expect(desc.map((n) => n.title).toList(), ['banana', 'cherry', 'Apple']);
    });

    test('sorts by last modified in both directions', () async {
      final asc = await repo
          .watchAllNotes(
              sortBy: SortBy.updated, sortDirection: SortDirection.asc)
          .first;
      expect(asc.map((n) => n.title).toList(), ['cherry', 'banana', 'Apple']);

      final desc = await repo
          .watchAllNotes(
              sortBy: SortBy.updated, sortDirection: SortDirection.desc)
          .first;
      expect(desc.map((n) => n.title).toList(), ['Apple', 'banana', 'cherry']);
    });

    test('folder listing uses the same ordering', () async {
      final folderId = await db.foldersDao.insertFolder(
        FoldersCompanion(
          name: const Value('Trips'),
          createdAt: Value(DateTime(2024)),
        ),
      );
      final other = await repo.createNote(title: 'Aardvark');
      await repo.updateNote(id: banana, folderId: Value(folderId));
      await repo.updateNote(id: cherry, folderId: Value(folderId));
      expect(other, isPositive);

      final folderNotes = await repo
          .watchNotesByFolder(
            folderId,
            sortBy: SortBy.title,
            sortDirection: SortDirection.desc,
          )
          .first;
      expect(folderNotes.map((n) => n.title).toList(), ['cherry', 'banana']);
    });

    test('the notes list provider applies the sort settings', () async {
      await container.read(sortByProvider.notifier).set(SortBy.title);
      await container
          .read(sortDirectionProvider.notifier)
          .set(SortDirection.asc);

      final firstEmission = Completer<List<Note>>();
      final subscription = container.listen(
        activeNotesProvider,
        (_, next) {
          if (next.hasValue && !firstEmission.isCompleted) {
            firstEmission.complete(next.value!);
          }
        },
        fireImmediately: true,
      );
      addTearDown(subscription.close);

      final notes = await firstEmission.future;

      expect(notes.map((n) => n.title).toList(), [
        'Apple',
        'banana',
        'cherry',
      ]);
    });
  });
}
