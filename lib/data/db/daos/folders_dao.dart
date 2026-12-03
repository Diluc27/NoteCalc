import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/folders_table.dart';
import '../tables/notes_table.dart';

part 'folders_dao.g.dart';

@DriftAccessor(tables: [Folders, Notes])
class FoldersDao extends DatabaseAccessor<AppDatabase>
    with _$FoldersDaoMixin {
  FoldersDao(super.db);

  Stream<List<Folder>> watchAllFolders() =>
      (select(folders)..orderBy([(t) => OrderingTerm.asc(t.name)])).watch();

  Future<List<Folder>> getAllFolders() =>
      (select(folders)..orderBy([(t) => OrderingTerm.asc(t.name)])).get();

  Future<int> insertFolder(FoldersCompanion folder) =>
      into(folders).insert(folder);

  Future<void> renameFolder(int id, String name) =>
      (update(folders)..where((t) => t.id.equals(id)))
          .write(FoldersCompanion(name: Value(name)));

  Future<void> updateFolder(int id, FoldersCompanion changes) =>
      (update(folders)..where((t) => t.id.equals(id)))
          .write(changes)
          .then((_) {});

  /// Spec: deleting a folder does NOT delete its notes — sets folder_id to null.
  Future<int> deleteFolder(int id) async {
    await (update(notes)..where((t) => t.folderId.equals(id)))
        .write(NotesCompanion(folderId: Value<int?>(null)));
    return (delete(folders)..where((t) => t.id.equals(id))).go();
  }

  /// Returns folderId → note count map for all folders with at least one note.
  /// Excludes trashed notes.
  Future<Map<int, int>> getNoteCountPerFolder() async {
    final countExp = notes.id.count();
    final query = selectOnly(notes)
      ..addColumns([notes.folderId, countExp])
      ..groupBy([notes.folderId])
      ..where(notes.folderId.isNotNull() & notes.deletedAt.isNull());

    final rows = await query.get();
    return {
      for (final row in rows)
        row.read(notes.folderId)!: row.read(countExp)!,
    };
  }

  /// Number of active notes with no folder (the permanent "Unfiled" view).
  Future<int> getUnfiledNoteCount() async {
    final countExp = notes.id.count();
    final query = selectOnly(notes)
      ..addColumns([countExp])
      ..where(notes.folderId.isNull() & notes.deletedAt.isNull());
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }
}
