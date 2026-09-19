import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/folders_dao.dart';
import 'daos/notes_dao.dart';
import 'daos/tags_dao.dart';
import 'tables/folders_table.dart';
import 'tables/note_tags_table.dart';
import 'tables/notes_table.dart';
import 'tables/tags_table.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [Folders, Notes, Tags, NoteTags],
  daos: [NotesDao, FoldersDao, TagsDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          // Indexes from spec
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_notes_folder_id ON notes(folder_id)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_notes_updated_at ON notes(updated_at)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_note_tags_note_id ON note_tags(note_id)',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_note_tags_tag_id ON note_tags(tag_id)',
          );
        },
      );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'notecalc.sqlite'));
    return NativeDatabase.createInBackground(file);
  });
}
