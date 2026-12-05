import 'package:drift/drift.dart' hide isNotNull;
import 'package:flutter_test/flutter_test.dart';

import 'package:notecalc/data/db/app_database.dart';
import 'package:notecalc/data/models/settings_enums.dart';
import 'package:notecalc/data/repositories/notes_repository.dart';

import 'helpers/test_db.dart';

void main() {
  test('performance guard: 5000 notes with 50 lines remain responsive',
      () async {
    final db = openTestDatabase();
    final repo = NotesRepository(db);
    addTearDown(db.close);

    final line = List<String>.generate(50, (i) => 'Item ${i + 1} 10').join('\n');
    final now = DateTime.now();

    final insertWatch = Stopwatch()..start();
    await db.batch((batch) {
      for (var i = 0; i < 5000; i++) {
        batch.insert(
          db.notes,
          NotesCompanion.insert(
            title: 'Note $i groceries milk',
            content: line,
            total: const Value(500.0),
            createdAt: now.subtract(Duration(seconds: i)),
            updatedAt: now.subtract(Duration(seconds: i)),
          ),
        );
      }
    });
    insertWatch.stop();

    final listWatch = Stopwatch()..start();
    final all = await db.notesDao
        .watchAllNotes(sortBy: SortBy.updated, sortDirection: SortDirection.desc)
        .first;
    listWatch.stop();

    final searchWatch = Stopwatch()..start();
    final results = await db.notesDao.searchNotes('groceries').first;
    searchWatch.stop();

    final editorWatch = Stopwatch()..start();
    final one = await repo.getNoteById(all.first.id);
    final updatedContent = '$line\nExtra 5';
    await repo.updateNote(
      id: all.first.id,
      content: updatedContent,
      total: 505.0,
    );
    final reloaded = await repo.getNoteById(all.first.id);
    editorWatch.stop();

    // Sanity checks.
    expect(all.length, 5000);
    expect(results, isNotEmpty);
    expect(one, isNotNull);
    expect(reloaded!.content, updatedContent);

    // Generous upper bounds: these catch catastrophic regressions (missing
    // indexes, accidental N+1 work) without being flaky on CI.
    expect(listWatch.elapsed, lessThan(const Duration(seconds: 2)));
    expect(searchWatch.elapsed, lessThan(const Duration(seconds: 2)));
    expect(editorWatch.elapsed, lessThan(const Duration(seconds: 1)));

    // ignore: avoid_print
    print(
      'perf: insert=${insertWatch.elapsedMilliseconds}ms '
      'list=${listWatch.elapsedMilliseconds}ms '
      'search=${searchWatch.elapsedMilliseconds}ms '
      'editor=${editorWatch.elapsedMilliseconds}ms',
    );
  });
}
