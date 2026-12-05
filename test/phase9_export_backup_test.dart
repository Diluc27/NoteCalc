import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:notecalc/core/format/amount_formatter.dart'
    show NumberGrouping;
import 'package:notecalc/core/theme/app_theme.dart';
import 'package:notecalc/data/db/app_database.dart';
import 'package:notecalc/data/providers/data_providers.dart';
import 'package:notecalc/data/repositories/notes_repository.dart';
import 'package:notecalc/features/backup/data/backup_service.dart';
import 'package:notecalc/features/backup/domain/backup_data.dart';
import 'package:notecalc/features/backup/presentation/backup_screen.dart';
import 'package:notecalc/features/export/domain/export_document.dart';
import 'package:notecalc/features/export/presentation/note_export_sheet.dart';

import 'helpers/test_db.dart';

void main() {
  late AppDatabase db;
  var dbClosed = false;

  setUp(() {
    db = openTestDatabase();
    dbClosed = false;
  });

  tearDown(() async {
    if (!dbClosed) await db.close();
  });

  group('export document', () {
    test('builds parsed lines, display text and total', () async {
      final notes = NotesRepository(db);
      final id = await notes.createNote(
        title: 'Groceries',
        content: 'Groceries\ncoffee 150\nbus 250\n',
      );
      final note = await notes.getNoteById(id);

      final document = buildExportDocument(note!);

      expect(document.title, 'Groceries');
      expect(document.lines, hasLength(3));
      expect(document.lines.first.number, 1);
      expect(document.lines.first.text, 'Groceries');
      expect(document.lines[1].emoji, '☕');
      expect(document.lines[1].amount, 150);
      expect(document.lines[2].amount, 250);
      expect(document.total, 400);
    });

    test('empty note lines are omitted but keep original numbering', () {
      final note = Note(
        id: 1,
        title: '',
        content: 'a 10\n\nb 20',
        folderId: null,
        total: 30,
        isLocked: false,
        isPinned: false,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026),
        deletedAt: null,
      );

      final document = buildExportDocument(note);

      expect(document.title, 'Untitled');
      expect(document.lines.map((line) => line.number), [1, 3]);
    });
  });

  group('plain-text and CSV builders', () {
    test('share text contains every line, a divider and the formatted total',
        () {
      final document = ExportDocument(
        title: 'Trip',
        date: DateTime(2026, 5, 4),
        lines: const [
          ExportLine(number: 1, emoji: '🚌', text: 'bus', amount: 250),
          ExportLine(number: 2, text: 'snack', amount: 50),
        ],
        total: 300,
      );

      final text = buildShareText(document, currencySymbol: r'$');

      expect(text, contains('Trip'));
      expect(text, contains(DateFormat.yMMMd().format(DateTime(2026, 5, 4))));
      expect(text, contains('🚌 bus'));
      expect(text, contains('snack'));
      expect(text, contains(r'$250.00'));
      expect(text, contains(kExportDivider));
      expect(text, contains(r'$300.00'));
    });

    test('CSV quotes commas and quotes, then ends with a total row', () {
      final document = ExportDocument(
        title: 'CSV',
        date: DateTime(2026),
        lines: const [
          ExportLine(number: 1, text: 'lunch, "deluxe"', amount: 12.5),
          ExportLine(number: 2, text: 'no amount'),
        ],
        total: 12.5,
      );

      final lines = buildCsv(document).split('\r\n');

      expect(lines.first, 'line_number,emoji,text,amount');
      expect(lines[1], '1,,"lunch, ""deluxe""",12.50');
      expect(lines[2], '2,,no amount,');
      expect(lines.last, 'total,,,12.50');
    });

    test('file base name strips unsafe characters and truncates', () {
      expect(exportFileBaseName('  Q1: travel/budget?  '), 'Q1 travelbudget');
      expect(exportFileBaseName('   '), 'notecalc-note');
      expect(exportFileBaseName('x' * 80).length, lessThanOrEqualTo(60));
    });
  });

  group('backup JSON', () {
    test('round trips schema, notes, folders, tags and settings', () {
      final backup = BackupData(
        schemaVersion: kBackupSchemaVersion,
        appVersion: '1.0.0+1',
        exportedAt: DateTime(2026, 12, 5, 10, 30),
        notes: [
          BackupNote(
            id: 7,
            title: 'Locked',
            content: 'secret 42',
            total: 42,
            isLocked: true,
            isPinned: false,
            createdAt: DateTime(2026, 1, 2),
            updatedAt: DateTime(2026, 1, 3),
            deletedAt: DateTime(2026, 1, 4),
            folderId: 2,
          ),
        ],
        folders: [
          BackupFolder(
            id: 2,
            name: 'Work',
            createdAt: DateTime(2026, 1, 1),
            emoji: '💼',
            color: 0xFF00AA00,
          ),
        ],
        tags: const [BackupTag(id: 3, name: 'urgent')],
        noteTags: const [BackupNoteTag(noteId: 7, tagId: 3)],
        customEmoji: [
          BackupCustomEmoji(
            id: 4,
            keyword: 'coffee',
            emoji: '🫖',
            createdAt: DateTime(2026, 1, 5),
          ),
        ],
        settings: const [BackupSetting(key: 'currency_symbol', value: '€')],
      );

      final decoded = BackupData.decode(backup.encode());

      expect(decoded.schemaVersion, kBackupSchemaVersion);
      expect(decoded.appVersion, '1.0.0+1');
      expect(decoded.notes.single.title, 'Locked');
      expect(decoded.notes.single.isLocked, isTrue);
      expect(decoded.notes.single.deletedAt, DateTime(2026, 1, 4));
      expect(decoded.folders.single.name, 'Work');
      expect(decoded.tags.single.name, 'urgent');
      expect(decoded.noteTags.single.noteId, 7);
      expect(decoded.customEmoji.single.emoji, '🫖');
      expect(decoded.settings.single.value, '€');
    });

    test('rejects a newer schema with an actionable message', () {
      final json = BackupData(
        schemaVersion: kBackupSchemaVersion,
        appVersion: '1.0.0',
        exportedAt: DateTime(2026),
        notes: const [],
        folders: const [],
        tags: const [],
        noteTags: const [],
        customEmoji: const [],
        settings: const [],
      ).toJson()
        ..['schemaVersion'] = kBackupSchemaVersion + 1;

      expect(
        () => BackupData.fromJson(json),
        throwsA(
          isA<BackupException>().having(
            (error) => error.message,
            'message',
            contains('newer version'),
          ),
        ),
      );
    });

    test('rejects malformed JSON', () {
      expect(
        () => BackupData.decode('{not json'),
        throwsA(isA<BackupException>()),
      );
    });
  });

  group('backup service', () {
    test('backup captures everything and replace restore reproduces it',
        () async {
      final folderId = await db.into(db.folders).insert(
            FoldersCompanion(
              name: const Value('Work'),
              createdAt: Value(DateTime(2026, 1, 1)),
              emoji: const Value('💼'),
            ),
          );
      final tagId = await db.into(db.tags).insert(
            TagsCompanion(name: const Value('urgent')),
          );
      final repo = NotesRepository(db);
      final noteId = await repo.createNote(
        title: 'Locked',
        content: 'secret 42',
        folderId: folderId,
        total: 42,
      );
      await repo.updateNote(id: noteId, isLocked: true);
      await db.into(db.noteTags).insert(
            NoteTagsCompanion(
              noteId: Value(noteId),
              tagId: Value(tagId),
            ),
          );
      await db.into(db.customEmoji).insert(
            CustomEmojiCompanion(
              keyword: const Value('coffee'),
              emoji: const Value('🫖'),
              createdAt: Value(DateTime(2026, 1, 5)),
            ),
          );
      await db.into(db.appSettings).insert(
            AppSettingsCompanion(
              key: const Value('currency_symbol'),
              value: const Value('€'),
            ),
          );
      final trashedId = await NotesRepository(db).createNote(
        title: 'Old',
        content: 'trash 1',
      );
      await NotesRepository(db).trashNote(trashedId);

      final backup = await BackupService(db).createBackup(appVersion: '1.0.0');
      expect(backup.notes, hasLength(2));
      expect(backup.notes.where((note) => note.deletedAt != null), hasLength(1));
      expect(backup.notes.where((note) => note.isLocked), hasLength(1));
      expect(backup.folders.single.name, 'Work');
      expect(backup.tags.single.name, 'urgent');
      expect(backup.noteTags.single.tagId, tagId);
      expect(backup.customEmoji.single.emoji, '🫖');
      expect(backup.settings.single.value, '€');

      final restoredDb = openTestDatabase();
      try {
        final summary = await BackupService(restoredDb).restore(
          BackupData.decode(backup.encode()),
          mode: RestoreMode.replace,
        );

        expect(summary.notes, 2);
        expect(summary.folders, 1);

        final restoredNotes = await restoredDb.select(restoredDb.notes).get();
        expect(restoredNotes, hasLength(2));
        final locked =
            restoredNotes.singleWhere((note) => note.title == 'Locked');
        expect(locked.isLocked, isTrue);
        expect(locked.total, 42);
        expect(locked.folderId, folderId);
        expect(
          restoredNotes.singleWhere((note) => note.title == 'Old').deletedAt,
          isNotNull,
        );

        final restoredFolder = await restoredDb.select(restoredDb.folders).getSingle();
        expect(restoredFolder.name, 'Work');
        expect(restoredFolder.emoji, '💼');

        final restoredLinks = await restoredDb.select(restoredDb.noteTags).get();
        expect(restoredLinks.single.noteId, noteId);
        expect(restoredLinks.single.tagId, tagId);

        final restoredSettings =
            await restoredDb.select(restoredDb.appSettings).get();
        expect(restoredSettings.single.value, '€');
      } finally {
        await restoredDb.close();
      }
    });

    test('merge reuses existing folders by name and adds new notes', () async {
      final existingFolderId = await db.into(db.folders).insert(
            FoldersCompanion(
              name: const Value('Work'),
              createdAt: Value(DateTime(2026, 1, 1)),
            ),
          );
      await NotesRepository(db).createNote(title: 'Existing', content: 'a 1');

      final backup = BackupData(
        schemaVersion: kBackupSchemaVersion,
        appVersion: '1.0.0',
        exportedAt: DateTime(2026, 2, 1),
        notes: [
          BackupNote(
            id: 10,
            title: 'Imported',
            content: 'b 2',
            total: 2,
            isLocked: false,
            isPinned: false,
            createdAt: DateTime(2026, 2, 1),
            updatedAt: DateTime(2026, 2, 1),
            deletedAt: null,
            folderId: 5,
          ),
        ],
        folders: [
          BackupFolder(
            id: 5,
            name: 'Work',
            createdAt: DateTime(2026, 1, 1),
            emoji: null,
            color: null,
          ),
        ],
        tags: const [],
        noteTags: const [],
        customEmoji: const [],
        settings: const [],
      );

      final summary =
          await BackupService(db).restore(backup, mode: RestoreMode.merge);

      expect(summary.notes, 1);
      final notes = await db.select(db.notes).get();
      expect(notes, hasLength(2));
      final imported = notes.singleWhere((note) => note.title == 'Imported');
      expect(imported.folderId, existingFolderId);
      expect(await db.select(db.folders).get(), hasLength(1));
    });
  });

  group('export widgets', () {
    testWidgets('share card shows title, lines and total', (tester) async {
      final document = ExportDocument(
        title: 'Weekend',
        date: DateTime(2026, 5, 4),
        lines: const [
          ExportLine(number: 1, emoji: '🚌', text: 'bus', amount: 250),
          ExportLine(number: 2, text: 'snack', amount: 50),
        ],
        total: 300,
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: SingleChildScrollView(
              child: NoteExportCard(
                document: document,
                currencySymbol: r'$',
                numberGrouping: NumberGrouping.international,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Weekend'), findsOneWidget);
      expect(find.text('bus'), findsOneWidget);
      expect(find.text('snack'), findsOneWidget);
      expect(find.text(r'$300.00'), findsOneWidget);
      expect(find.text('Made with NoteCalc'), findsOneWidget);
    });
  });

  group('backup screen', () {
    testWidgets('warns that backups are not encrypted', (tester) async {
      try {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: AppTheme.light,
              home: const BackupScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Backup & restore'), findsOneWidget);
        expect(
          find.text(
            'Backups are not encrypted. Locked notes are stored as-is.',
          ),
          findsOneWidget,
        );
        expect(find.text('Create backup'), findsOneWidget);
        expect(find.text('Restore from file'), findsOneWidget);
      } finally {
        dbClosed = true;
        await disposeWidgetTreeAndDb(tester, db);
      }
    });
  });
}
