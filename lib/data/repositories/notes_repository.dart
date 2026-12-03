import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../models/settings_enums.dart';

class NotesRepository {
  const NotesRepository(this._db);
  final AppDatabase _db;

  Stream<List<Note>> watchAllNotes({
    SortBy sortBy = SortBy.updated,
    SortDirection sortDirection = SortDirection.desc,
  }) =>
      _db.notesDao.watchAllNotes(
        sortBy: sortBy,
        sortDirection: sortDirection,
      );

  Stream<List<Note>> watchNotesByFolder(
    int folderId, {
    SortBy sortBy = SortBy.updated,
    SortDirection sortDirection = SortDirection.desc,
  }) =>
      _db.notesDao.watchNotesByFolder(
        folderId,
        sortBy: sortBy,
        sortDirection: sortDirection,
      );

  Stream<List<Note>> watchUnfiledNotes({
    SortBy sortBy = SortBy.updated,
    SortDirection sortDirection = SortDirection.desc,
  }) =>
      _db.notesDao.watchUnfiledNotes(
        sortBy: sortBy,
        sortDirection: sortDirection,
      );

  Stream<List<Note>> watchNotesByTag(
    int tagId, {
    int? folderId,
    bool unfiledOnly = false,
    SortBy sortBy = SortBy.updated,
    SortDirection sortDirection = SortDirection.desc,
  }) =>
      _db.notesDao.watchNotesByTag(
        tagId,
        folderId: folderId,
        unfiledOnly: unfiledOnly,
        sortBy: sortBy,
        sortDirection: sortDirection,
      );

  Stream<List<Note>> watchTrashNotes() => _db.notesDao.watchTrashNotes();
  Stream<List<Note>> watchTrashedNotes() => _db.notesDao.watchTrashedNotes();

  Stream<List<Note>> searchNotes(String query) =>
      _db.notesDao.searchNotes(query);

  Future<Note?> getNoteById(int id) => _db.notesDao.getNoteById(id);

  Future<int> createNote({
    required String title,
    String content = '',
    int? folderId,
    bool isPinned = false,
    double total = 0.0,
  }) {
    final now = DateTime.now();
    return _db.notesDao.insertNote(
      NotesCompanion(
        title: Value(title),
        content: Value(content),
        folderId: Value(folderId),
        total: Value(total),
        isLocked: const Value(false),
        isPinned: Value(isPinned),
        createdAt: Value(now),
        updatedAt: Value(now),
      ),
    );
  }

  /// Performs a partial update — any null argument keeps the existing value.
  Future<bool> updateNote({
    required int id,
    String? title,
    String? content,
    double? total,
    bool? isLocked,
    bool? isPinned,
    Value<int?> folderId = const Value.absent(),
    Value<DateTime?> deletedAt = const Value.absent(),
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
        isPinned: Value(isPinned ?? existing.isPinned),
        deletedAt: deletedAt.present
            ? deletedAt
            : Value(existing.deletedAt),
        createdAt: Value(existing.createdAt),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Copies a note, its folder and its tags. Pinned state is deliberately not
  /// copied: a duplicate is an ordinary new note, not a second pinned item.
  Future<int> duplicateNote(int id) async {
    return _db.transaction(() async {
      final original = await _db.notesDao.getNoteById(id);
      if (original == null) {
        throw StateError('Note $id does not exist');
      }
      final baseTitle = original.title.trim().isEmpty
          ? 'Untitled'
          : original.title.trim();
      final newId = await createNote(
        title: '$baseTitle (copy)',
        content: original.content,
        folderId: original.folderId,
        total: original.total,
      );
      final tags = await _db.tagsDao.getTagsForNote(id);
      await _db.tagsDao.setTagsForNote(
        newId,
        tags.map((tag) => tag.id).toList(),
      );
      return newId;
    });
  }

  Future<void> moveNotesToFolder(List<int> ids, int? folderId) =>
      _db.notesDao.moveNotesToFolder(ids, folderId);

  Future<void> setPinnedForNotes(List<int> ids, bool pinned) =>
      _db.notesDao.setPinnedForNotes(ids, pinned);

  // ── Soft delete ────────────────────────────────────────────────────────────

  Future<void> deleteNote(int id) => _db.notesDao.deleteNote(id).then((_) {});
  Future<void> deleteNotes(List<int> ids) => _db.notesDao.deleteNotes(ids);
  Future<void> softDeleteNote(int id) => _db.notesDao.softDeleteNote(id);
  Future<void> softDeleteNotes(List<int> ids) =>
      _db.notesDao.softDeleteNotes(ids);
  Future<void> trashNote(int id) => _db.notesDao.trashNote(id);
  Future<void> trashNotes(List<int> ids) => _db.notesDao.trashNotes(ids);

  // ── Restore ────────────────────────────────────────────────────────────────

  Future<void> restoreNote(int id) =>
      _db.notesDao.restoreNote(id).then((_) {});
  Future<void> restoreNotes(List<int> ids) => _db.notesDao.restoreNotes(ids);

  // ── Delete forever ─────────────────────────────────────────────────────────

  Future<void> deleteNoteForever(int id) =>
      _db.notesDao.deleteNoteForever(id).then((_) {});
  Future<void> deleteForever(int id) =>
      _db.notesDao.deleteForever(id).then((_) {});
  Future<void> deleteNotesForever(List<int> ids) =>
      _db.notesDao.deleteNotesForever(ids);
  Future<void> permanentlyDeleteNote(int id) =>
      _db.notesDao.permanentlyDeleteNote(id);
  Future<void> permanentlyDeleteNotes(List<int> ids) =>
      _db.notesDao.permanentlyDeleteNotes(ids);

  // ── Empty trash ────────────────────────────────────────────────────────────

  Future<int> emptyTrash() => _db.notesDao.emptyTrash();
  Future<void> emptyTrashNotes() => _db.notesDao.emptyTrashNotes();

  // ── Purge ──────────────────────────────────────────────────────────────────

  Future<int> purgeOldTrash() => _db.notesDao.purgeOldTrash();
  Future<int> purgeExpiredTrash() => _db.notesDao.purgeExpiredTrash();
  Future<int> purgeTrash() => _db.notesDao.purgeTrash();
  Future<int> autoPurgeTrash() => _db.notesDao.autoPurgeTrash();
  Future<int> purgeTrashOlderThan30Days() =>
      _db.notesDao.purgeTrashOlderThan30Days();

  // ── Trash listing ──────────────────────────────────────────────────────────

  Future<List<Note>> getTrashNotes() => _db.notesDao.getTrashNotes();
  Future<List<Note>> getTrashedNotes() => _db.notesDao.getTrashedNotes();
}
