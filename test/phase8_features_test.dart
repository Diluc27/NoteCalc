import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notecalc/core/parsing/note_parser.dart';
import 'package:notecalc/core/theme/app_theme.dart';
import 'package:notecalc/data/db/app_database.dart';
import 'package:notecalc/data/providers/data_providers.dart';
import 'package:notecalc/data/repositories/emoji_repository.dart';
import 'package:notecalc/data/repositories/notes_repository.dart';
import 'package:notecalc/data/repositories/tags_repository.dart';
import 'package:notecalc/features/emoji/presentation/emoji_dictionary_screen.dart';
import 'package:notecalc/features/notes/presentation/notes_list_screen.dart';

import 'helpers/test_db.dart';

void main() {
  late AppDatabase db;
  late NotesRepository notes;
  late TagsRepository tags;
  var dbClosed = false;

  setUp(() {
    db = openTestDatabase();
    dbClosed = false;
    notes = NotesRepository(db);
    tags = TagsRepository(db);
  });

  tearDown(() async {
    if (!dbClosed) await db.close();
  });

  group('Phase 8 data', () {
    test('duplicate copies content, folder, tags and is not pinned', () async {
      final folderId = await db.foldersDao.insertFolder(
        FoldersCompanion(name: const Value('Work'), createdAt: Value(DateTime.now())),
      );
      final id = await notes.createNote(
        title: 'Original',
        content: 'coffee 150',
        folderId: folderId,
        isPinned: true,
        total: 150,
      );
      final tagA = await tags.findOrCreateTag('travel');
      final tagB = await tags.findOrCreateTag('food');
      await tags.setTagsForNote(id, [tagA.id, tagB.id]);

      final copyId = await notes.duplicateNote(id);
      final copy = await notes.getNoteById(copyId);
      final copyTags = await tags.getTagsForNote(copyId);

      expect(copy, isNotNull);
      expect(copy!.title, 'Original (copy)');
      expect(copy.content, 'coffee 150');
      expect(copy.folderId, folderId);
      expect(copy.total, 150);
      expect(copy.isPinned, isFalse);
      expect(copy.deletedAt, isNull);
      expect(copyTags.map((t) => t.name), containsAll(['travel', 'food']));
      expect(copyTags.length, 2);
    });

    test('pin ordering keeps pinned notes before unpinned', () async {
      final a = await notes.createNote(title: 'A');
      final b = await notes.createNote(title: 'B');
      final c = await notes.createNote(title: 'C');
      await notes.updateNote(id: b, isPinned: true);

      final ordered = await notes.watchAllNotes().first;
      final ids = ordered.map((n) => n.id).toList();
      expect(ids.first, b);
      expect(ids.toSet(), {a, b, c});
      expect(ordered.first.isPinned, isTrue);
      expect(ordered.skip(1).every((n) => !n.isPinned), isTrue);
    });

    test('tag add and remove updates note tag set', () async {
      final noteId = await notes.createNote(title: 'Tagged');
      final tag = await tags.findOrCreateTag('work');

      await tags.addTagToNote(noteId, tag.id);
      var current = await tags.getTagsForNote(noteId);
      expect(current.map((t) => t.name), ['work']);

      await tags.removeTagFromNote(noteId, tag.id);
      current = await tags.getTagsForNote(noteId);
      expect(current, isEmpty);
    });

    test('trash round trip restores note and clears deletedAt', () async {
      final id = await notes.createNote(title: 'Round trip', content: 'x 10');
      await notes.trashNote(id);

      final trashed = await notes.getNoteById(id);
      expect(trashed?.deletedAt, isNotNull);
      expect(await notes.watchTrashNotes().first, hasLength(1));

      await notes.restoreNote(id);
      final restored = await notes.getNoteById(id);
      expect(restored?.deletedAt, isNull);
      final active = await notes.watchAllNotes().first;
      expect(active.map((n) => n.id), contains(id));
      expect(await notes.watchTrashNotes().first, isEmpty);
    });
  });

  group('custom emoji priority', () {
    test('custom emoji overrides built-in keyword', () {
      final parsed = parseLine('coffee 150', customEmoji: {'coffee': '🫖'});
      expect(parsed.emoji, '🫖');
      expect(parsed.amount, 150);
    });

    test('built-in emoji still used when no custom override', () {
      final parsed = parseLine('coffee 150', customEmoji: {'tea': '🫖'});
      expect(parsed.emoji, '☕');
    });

    testWidgets('custom entry can be deleted and falls back to built-in',
        (tester) async {
      try {
        final emojiRepo = EmojiRepository(db);
        await emojiRepo.addCustomEmoji('coffee', '🫖');

        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const EmojiDictionaryScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byTooltip('Delete coffee'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        expect(await emojiRepo.getCustomEmoji(), isEmpty);
        expect(
          parseLine(
            'coffee 150',
            customEmoji: await emojiRepo.getCustomEmojiMap(),
          ).emoji,
          '☕',
        );
        expect(find.byTooltip('Delete coffee'), findsNothing);
      } finally {
        dbClosed = true;
        await disposeWidgetTreeAndDb(tester, db);
      }
    });
  });

  group('multi-select actions', () {
    testWidgets('long press enters selection and bulk pin works', (tester) async {
      try {
        final repo = NotesRepository(db);
        final id1 = await repo.createNote(title: 'Note 1', content: 'a 10');
        final id2 = await repo.createNote(title: 'Note 2', content: 'b 20');

        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const NotesListScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Note 1'), findsOneWidget);
        expect(find.text('Note 2'), findsOneWidget);

        await tester.longPress(find.text('Note 1'));
        await tester.pumpAndSettle();
        expect(find.text('1 selected'), findsOneWidget);

        await tester.tap(find.text('Note 2'));
        await tester.pumpAndSettle();
        expect(find.text('2 selected'), findsOneWidget);

        await tester.tap(find.byTooltip('Pin'));
        await tester.pumpAndSettle();

        final n1 = await repo.getNoteById(id1);
        final n2 = await repo.getNoteById(id2);
        expect(n1?.isPinned, isTrue);
        expect(n2?.isPinned, isTrue);
        expect(find.text('Notes'), findsOneWidget);
      } finally {
        dbClosed = true;
        await disposeWidgetTreeAndDb(tester, db);
      }
    });
  });
}
