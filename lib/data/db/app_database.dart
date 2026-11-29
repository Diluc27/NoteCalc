import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'daos/folders_dao.dart';
import 'daos/notes_dao.dart';
import 'daos/tags_dao.dart';
import 'tables/app_settings_table.dart';
import 'tables/custom_emoji_table.dart';
import 'tables/folders_table.dart';
import 'tables/note_tags_table.dart';
import 'tables/notes_table.dart';
import 'tables/tags_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Folders, Notes, Tags, NoteTags, AppSettings, CustomEmoji],
  daos: [NotesDao, FoldersDao, TagsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
      : super(executor ?? driftDatabase(name: 'notecalc'));

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createIndexes(m);
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.createTable(appSettings);
            await m.createTable(customEmoji);
            await m.addColumn(notes, notes.deletedAt);
            await m.addColumn(notes, notes.isPinned);
            await m.addColumn(folders, folders.emoji);
            await m.addColumn(folders, folders.color);
            await _createIndexesCustom();
          }
        },
      );

  Future<void> _createIndexes(Migrator m) async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_notes_folder_id ON notes(folder_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_notes_updated_at ON notes(updated_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_notes_deleted_at ON notes(deleted_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_notes_folder_pinned ON notes(folder_id, is_pinned)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_note_tags_note_id ON note_tags(note_id)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_note_tags_tag_id ON note_tags(tag_id)',
    );
  }

  Future<void> _createIndexesCustom() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_notes_deleted_at ON notes(deleted_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_notes_updated_at ON notes(updated_at)',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_notes_folder_pinned ON notes(folder_id, is_pinned)',
    );
  }
}
