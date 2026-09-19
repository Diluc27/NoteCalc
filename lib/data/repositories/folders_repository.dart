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

  Future<int> createFolder(String name) => _db.foldersDao.insertFolder(
        FoldersCompanion(
          name: Value(name),
          createdAt: Value(DateTime.now()),
        ),
      );

  Future<void> renameFolder(int id, String name) =>
      _db.foldersDao.renameFolder(id, name);

  /// Spec: deletes folder, notes are NOT deleted — their folder_id is set to null.
  Future<int> deleteFolder(int id) => _db.foldersDao.deleteFolder(id);
}
