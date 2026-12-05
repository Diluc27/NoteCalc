import 'package:drift/drift.dart';

import '../db/app_database.dart';

class FoldersRepository {
  const FoldersRepository(this._db);
  final AppDatabase _db;

  Stream<List<Folder>> watchAllFolders() =>
      _db.foldersDao.watchAllFolders();

  Future<List<Folder>> getAllFolders() => _db.foldersDao.getAllFolders();

  /// Returns folderId → note count for all folders that have at least one note.
  Future<Map<int, int>> getNoteCountPerFolder() =>
      _db.foldersDao.getNoteCountPerFolder();

  /// Number of active notes with no folder.
  Future<int> getUnfiledNoteCount() => _db.foldersDao.getUnfiledNoteCount();

  Future<int> createFolder(
    String name, {
    String? emoji,
    int? color,
  }) =>
      _db.foldersDao.insertFolder(
        FoldersCompanion(
          name: Value(name),
          createdAt: Value(DateTime.now()),
          emoji: Value(emoji),
          color: Value(color),
        ),
      );

  Future<void> renameFolder(int id, String name) =>
      _db.foldersDao.renameFolder(id, name);

  /// Updates the visible name, emoji and colour together.
  Future<void> updateFolder(
    int id, {
    String? name,
    String? emoji,
    int? color,
  }) =>
      _db.foldersDao.updateFolder(
        id,
        FoldersCompanion(
          name: name == null ? const Value.absent() : Value(name),
          emoji: Value(emoji),
          color: Value(color),
        ),
      );

  /// Spec: deletes folder, notes are NOT deleted — their folder_id is set to null.
  Future<int> deleteFolder(int id) => _db.foldersDao.deleteFolder(id);
}
