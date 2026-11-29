import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notecalc/data/db/app_database.dart';
import 'package:notecalc/data/repositories/notes_repository.dart';
import 'package:notecalc/data/repositories/settings_repository.dart';
import 'package:notecalc/features/settings/providers/settings_providers.dart';

void main() {
  late AppDatabase db;
  late NotesRepository repo;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = NotesRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('soft delete moves note to trash', () async {
    final id = await repo.createNote(title: 'A');
    await repo.deleteNote(id);
    final active = await repo.watchAllNotes().first;
    final trash = await repo.getTrashNotes();
    expect(active, isEmpty);
    expect(trash.length, 1);
    expect(trash.first.deletedAt != null, isTrue);
  });

  test('restore brings note back', () async {
    final id = await repo.createNote(title: 'A');
    await repo.deleteNote(id);
    await repo.restoreNote(id);
    final active = await repo.watchAllNotes().first;
    final trash = await repo.getTrashNotes();
    expect(active.length, 1);
    expect(trash, isEmpty);
  });

  test('delete forever removes note', () async {
    final id = await repo.createNote(title: 'A');
    await repo.deleteNote(id);
    await repo.deleteNoteForever(id);
    final trash = await repo.getTrashNotes();
    expect(trash, isEmpty);
  });

  test('empty trash removes all trashed', () async {
    final id1 = await repo.createNote(title: 'A');
    final id2 = await repo.createNote(title: 'B');
    await repo.deleteNote(id1);
    await repo.deleteNote(id2);
    await repo.emptyTrash();
    final trash = await repo.getTrashNotes();
    expect(trash, isEmpty);
  });

  test('purge removes items older than 30 days', () async {
    await repo.createNote(title: 'A');
    // mark trashed 31 days ago
    final old = DateTime.now().subtract(const Duration(days: 31));
    await db.update(db.notes).write(
          NotesCompanion(deletedAt: Value(old)),
        );
    // ensure note id matches (update all)
    final purged = await repo.purgeOldTrash();
    expect(purged, greaterThanOrEqualTo(1));
    final trash = await repo.getTrashNotes();
    expect(trash, isEmpty);
  });

  test('folder counts exclude trashed', () async {
    final folderId = await db.foldersDao.insertFolder(
      FoldersCompanion(name: const Value('F'), createdAt: Value(DateTime.now())),
    );
    final noteId = await repo.createNote(title: 'A', folderId: folderId);
    await repo.deleteNote(noteId);
    final counts = await db.foldersDao.getNoteCountPerFolder();
    expect(counts[folderId] ?? 0, 0);
  });

  test('search escapes special chars', () async {
    await repo.createNote(title: '100% done');
    await repo.createNote(title: 'under_score');
    // search for literal % should not match everything
    final r1 = await repo.searchNotes('%').first;
    expect(r1.length, 1);
    final r2 = await repo.searchNotes('_').first;
    expect(r2.length, 1);
  });

  test('locked notes match title only', () async {
    final id = await repo.createNote(title: 'secret');
    await repo.updateNote(id: id, content: 'password123', isLocked: true);
    final r = await repo.searchNotes('password123').first;
    expect(r, isEmpty);
    final r2 = await repo.searchNotes('secret').first;
    expect(r2.length, 1);
  });

  test('settings round trip', () async {
    final srepo = SettingsRepository(db);
    await srepo.setThemeMode(ThemeMode.dark);
    await srepo.setPureBlackDark(true);
    await srepo.setSortBy(SortBy.title);
    await srepo.setSortDirection(SortDirection.asc);
    await srepo.setDefaultFolderId(42);
    await srepo.setCurrencySymbol('€');
    await srepo.setNumberGrouping(NumberGrouping.indian);
    await srepo.setHapticsEnabled(false);
    await srepo.setReduceMotionOverride(true);

    expect(await srepo.getThemeMode(), ThemeMode.dark);
    expect(await srepo.getPureBlackDark(), isTrue);
    expect(await srepo.getSortBy(), SortBy.title);
    expect(await srepo.getSortDirection(), SortDirection.asc);
    expect(await srepo.getDefaultFolderId(), 42);
    expect(await srepo.getCurrencySymbol(), '€');
    expect(await srepo.getNumberGrouping(), NumberGrouping.indian);
    expect(await srepo.getHapticsEnabled(), isFalse);
    expect(await srepo.getReduceMotionOverride(), isTrue);
  });
}
