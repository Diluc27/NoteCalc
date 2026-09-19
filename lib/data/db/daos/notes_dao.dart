import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/notes_table.dart';

part 'notes_dao.g.dart';

@DriftAccessor(tables: [Notes])
class NotesDao extends DatabaseAccessor<AppDatabase> with _$NotesDaoMixin {
  NotesDao(super.db);

  /// Watch all notes, most-recently-updated first.
  Stream<List<Note>> watchAllNotes() =>
      (select(notes)..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
          .watch();

  /// Watch notes belonging to a single folder.
  Stream<List<Note>> watchNotesByFolder(int folderId) => (select(notes)
        ..where((t) => t.folderId.equals(folderId))
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();

  /// Live search across title and content (SQL LIKE).
  Stream<List<Note>> searchNotes(String query) => (select(notes)
        ..where((t) => t.title.like('%$query%') | t.content.like('%$query%'))
        ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
      .watch();

  Future<Note?> getNoteById(int id) =>
      (select(notes)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> insertNote(NotesCompanion note) => into(notes).insert(note);

  Future<bool> updateNote(NotesCompanion note) => update(notes).replace(note);

  Future<int> deleteNote(int id) =>
      (delete(notes)..where((t) => t.id.equals(id))).go();

  Future<void> deleteNotesBatch(List<int> ids) =>
      (delete(notes)..where((t) => t.id.isIn(ids))).go();
}
