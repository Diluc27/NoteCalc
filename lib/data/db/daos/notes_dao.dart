import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/notes_table.dart';

part 'notes_dao.g.dart';

@DriftAccessor(tables: [Notes])
class NotesDao extends DatabaseAccessor<AppDatabase> with _$NotesDaoMixin {
  NotesDao(super.db);

  static const _escape = '\\';

  String _escapeLike(String input) {
    return input
        .replaceAll(_escape, '$_escape$_escape')
        .replaceAll('%', '$_escape%')
        .replaceAll('_', '${_escape}_');
  }

  // ── Active notes ────────────────────────────────────────────────────────────

  /// Watch all non-trashed notes, most-recently-updated first.
  Stream<List<Note>> watchAllNotes() => (select(notes)
        ..where((t) => t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();

  /// Watch notes belonging to a single folder (excludes trashed).
  Stream<List<Note>> watchNotesByFolder(int folderId) => (select(notes)
        ..where((t) =>
            t.folderId.equals(folderId) & t.deletedAt.isNull())
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();

  /// Watch trashed notes.
  Stream<List<Note>> watchTrashNotes() => (select(notes)
        ..where((t) => t.deletedAt.isNotNull())
        ..orderBy([(t) => OrderingTerm.desc(t.deletedAt)]))
      .watch();

  Stream<List<Note>> watchTrashedNotes() => watchTrashNotes();

  // ── Search ──────────────────────────────────────────────────────────────────

  /// Live search across title and content (SQL LIKE), excluding trashed notes.
  /// Locked notes match on title only. Escapes %, _ and the escape char.
  Stream<List<Note>> searchNotes(String query) {
    final escaped = _escapeLike(query.trim());
    final pattern = '%$escaped%';
    return (select(notes)
          ..where((t) =>
              t.deletedAt.isNull() &
              (t.title.like(pattern, escapeChar: _escape) |
                  (t.isLocked.equals(false) &
                      t.content.like(pattern, escapeChar: _escape))))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  // ── Single note ─────────────────────────────────────────────────────────────

  Future<Note?> getNoteById(int id) =>
      (select(notes)..where((t) => t.id.equals(id))).getSingleOrNull();

  // ── Insert / update ─────────────────────────────────────────────────────────

  Future<int> insertNote(NotesCompanion note) => into(notes).insert(note);

  Future<bool> updateNote(NotesCompanion note) => update(notes).replace(note);

  // ── Soft delete (trash) ─────────────────────────────────────────────────────

  Future<int> deleteNote(int id) async {
    return (update(notes)..where((t) => t.id.equals(id))).write(
          NotesCompanion(deletedAt: Value(DateTime.now())),
        );
  }

  Future<void> deleteNotes(List<int> ids) async {
    if (ids.isEmpty) return;
    await (update(notes)..where((t) => t.id.isIn(ids))).write(
          NotesCompanion(deletedAt: Value(DateTime.now())),
        );
  }

  Future<void> softDeleteNote(int id) => deleteNote(id).then((_) {});
  Future<void> softDeleteNotes(List<int> ids) => deleteNotes(ids);

  Future<void> trashNote(int id) => softDeleteNote(id);
  Future<void> trashNotes(List<int> ids) => softDeleteNotes(ids);

  // ── Restore ─────────────────────────────────────────────────────────────────

  Future<int> restoreNote(int id) async {
    return (update(notes)..where((t) => t.id.equals(id))).write(
          const NotesCompanion(deletedAt: Value(null)),
        );
  }

  Future<void> restoreNotes(List<int> ids) async {
    if (ids.isEmpty) return;
    await (update(notes)..where((t) => t.id.isIn(ids))).write(
          const NotesCompanion(deletedAt: Value(null)),
        );
  }

  // ── Delete forever ──────────────────────────────────────────────────────────

  Future<int> deleteNoteForever(int id) =>
      (delete(notes)..where((t) => t.id.equals(id))).go();

  Future<int> deleteForever(int id) => deleteNoteForever(id);

  Future<void> deleteNotesForever(List<int> ids) async {
    if (ids.isEmpty) return;
    await (delete(notes)..where((t) => t.id.isIn(ids))).go();
  }

  Future<void> permanentlyDeleteNote(int id) => deleteNoteForever(id).then((_) {});
  Future<void> permanentlyDeleteNotes(List<int> ids) => deleteNotesForever(ids);

  // ── Empty trash ─────────────────────────────────────────────────────────────

  Future<int> emptyTrash() =>
      (delete(notes)..where((t) => t.deletedAt.isNotNull())).go();

  Future<void> emptyTrashNotes() async {
    await emptyTrash();
  }

  // ── Purge older than 30 days ────────────────────────────────────────────────

  Future<int> purgeOldTrash() {
    final cutoff = DateTime.now().subtract(const Duration(days: 30));
    return (delete(notes)
          ..where((t) =>
              t.deletedAt.isNotNull() & t.deletedAt.isSmallerThanValue(cutoff)))
        .go();
  }

  Future<int> purgeExpiredTrash() => purgeOldTrash();
  Future<int> purgeTrash() => purgeOldTrash();
  Future<int> autoPurgeTrash() => purgeOldTrash();
  Future<int> purgeTrashOlderThan30Days() => purgeOldTrash();

  // ── Trash listing helpers ───────────────────────────────────────────────────

  Future<List<Note>> getTrashNotes() =>
      (select(notes)..where((t) => t.deletedAt.isNotNull())).get();

  Future<List<Note>> getTrashedNotes() => getTrashNotes();
}
