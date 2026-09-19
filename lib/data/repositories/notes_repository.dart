import 'package:drift/drift.dart';

import '../db/app_database.dart';

class NotesRepository {
  const NotesRepository(this._db);
  final AppDatabase _db;

  Stream<List<Note>> watchAllNotes() => _db.notesDao.watchAllNotes();

  Stream<List<Note>> watchNotesByFolder(int folderId) =>
      _db.notesDao.watchNotesByFolder(folderId);

  Stream<List<Note>> searchNotes(String query) =>
      _db.notesDao.searchNotes(query);

  Future<Note?> getNoteById(int id) => _db.notesDao.getNoteById(id);

  Future<int> createNote({
    required String title,
    String content = '',
    int? folderId,
  }) {
    final now = DateTime.now();
    return _db.notesDao.insertNote(
      NotesCompanion(
        title: Value(title),
        content: Value(content),
        folderId: Value(folderId),
        total: const Value(0.0),
        isLocked: const Value(false),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  /// Performs a partial update — any null argument keeps the existing value.
  /// Pass [folderId] as [Value(null)] to explicitly unassign from folder,
  /// or [Value.absent()] (the default) to leave it unchanged.
  Future<bool> updateNote({
    required int id,
    String? title,
    String? content,
    double? total,
    bool? isLocked,
    Value<int?> folderId = const Value.absent(),
  }) async {
    final existing = await _db.notesDao.getNoteById(id);
    if (existing == null) return false;

    return _db.notesDao.updateNote(
      NotesCompanion(
        id: Value(id),
        title: Value(title ?? existing.title),
        content: Value(content ?? existing.content),
        folderId:
            folderId.present ? folderId : Value(existing.folderId),
        total: Value(total ?? existing.total),
        isLocked: Value(isLocked ?? existing.isLocked),
        createdAt: Value(existing.createdAt),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  Future<int> deleteNote(int id) => _db.notesDao.deleteNote(id);

  Future<void> deleteNotes(List<int> ids) =>
      _db.notesDao.deleteNotesBatch(ids);
}
