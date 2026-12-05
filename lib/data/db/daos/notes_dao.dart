import 'package:drift/drift.dart';

import '../../models/settings_enums.dart';
import '../app_database.dart';
import '../tables/note_tags_table.dart';
import '../tables/notes_table.dart';
import '../tables/tags_table.dart';

part 'notes_dao.g.dart';

@DriftAccessor(tables: [Notes, NoteTags, Tags])
class NotesDao extends DatabaseAccessor<AppDatabase> with _$NotesDaoMixin {
  NotesDao(super.db);

  static const _escape = '\\';

  String _escapeLike(String input) {
    return input
        .replaceAll(_escape, '$_escape$_escape')
        .replaceAll('%', '$_escape%')
        .replaceAll('_', '${_escape}_');
  }

  // ── Ordering ────────────────────────────────────────────────────────────────

  /// Builds the `ORDER BY` terms for the configured sort options.
  ///
  /// Pinned notes always come first, then the configured sort applies.
  /// Title sorting is case-insensitive (SQLite `LOWER`), and every mode gets a
  /// stable secondary term so notes with equal keys never jump around.
  List<OrderingTerm Function($NotesTable)> _orderTerms(
    SortBy sortBy,
    SortDirection direction,
  ) {
    final mode =
        direction == SortDirection.asc ? OrderingMode.asc : OrderingMode.desc;
    final OrderingTerm Function($NotesTable) primary = switch (sortBy) {
      SortBy.updated => (t) => OrderingTerm(expression: t.updatedAt, mode: mode),
      SortBy.created => (t) => OrderingTerm(expression: t.createdAt, mode: mode),
      SortBy.title => (t) => OrderingTerm(expression: t.title.lower(), mode: mode),
    };
    return [
      (t) => OrderingTerm(expression: t.isPinned, mode: OrderingMode.desc),
      primary,
      (t) => OrderingTerm(expression: t.updatedAt, mode: OrderingMode.desc),
    ];
  }

  // ── Active notes ────────────────────────────────────────────────────────────

  /// Watch all non-trashed notes using the given sort options.
  Stream<List<Note>> watchAllNotes({
    SortBy sortBy = SortBy.updated,
    SortDirection sortDirection = SortDirection.desc,
  }) =>
      (select(notes)
            ..where((t) => t.deletedAt.isNull())
            ..orderBy(_orderTerms(sortBy, sortDirection)))
          .watch();

  /// Watch notes belonging to a single folder (excludes trashed), sorted.
  Stream<List<Note>> watchNotesByFolder(
    int folderId, {
    SortBy sortBy = SortBy.updated,
    SortDirection sortDirection = SortDirection.desc,
  }) =>
      (select(notes)
            ..where((t) => t.folderId.equals(folderId) & t.deletedAt.isNull())
            ..orderBy(_orderTerms(sortBy, sortDirection)))
          .watch();

  /// Watch notes that are not in any folder (the permanent "Unfiled" view).
  Stream<List<Note>> watchUnfiledNotes({
    SortBy sortBy = SortBy.updated,
    SortDirection sortDirection = SortDirection.desc,
  }) =>
      (select(notes)
            ..where((t) => t.folderId.isNull() & t.deletedAt.isNull())
            ..orderBy(_orderTerms(sortBy, sortDirection)))
          .watch();

  /// Watch active notes carrying [tagId], optionally narrowed to a folder or
  /// to unfiled notes.
  Stream<List<Note>> watchNotesByTag(
    int tagId, {
    int? folderId,
    bool unfiledOnly = false,
    SortBy sortBy = SortBy.updated,
    SortDirection sortDirection = SortDirection.desc,
  }) {
    final query = select(notes).join([
      innerJoin(noteTags, noteTags.noteId.equalsExp(notes.id)),
    ])
      ..where(noteTags.tagId.equals(tagId) & notes.deletedAt.isNull());
    if (unfiledOnly) {
      query.where(notes.folderId.isNull());
    } else if (folderId != null) {
      query.where(notes.folderId.equals(folderId));
    }
    query.orderBy(
      _orderTerms(sortBy, sortDirection).map((term) => term(notes)).toList(),
    );
    return query
        .watch()
        .map((rows) => rows.map((r) => r.readTable(notes)).toList());
  }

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
    // Tag names participate in search. A correlated EXISTS keeps notes unique
    // (a note with several matching tags still appears once) and avoids a
    // join that would break the table ordering below.
    final tagged = select(tags).join([
      innerJoin(noteTags, noteTags.tagId.equalsExp(tags.id)),
    ])
      ..where(
        noteTags.noteId.equalsExp(notes.id) &
            tags.name.like(pattern, escapeChar: _escape),
      );
    return (select(notes)
          ..where((t) =>
              t.deletedAt.isNull() &
              (t.title.like(pattern, escapeChar: _escape) |
                  (t.isLocked.equals(false) &
                      (t.content.like(pattern, escapeChar: _escape) |
                          existsQuery(tagged)))))
          ..orderBy([(t) => OrderingTerm.desc(t.updatedAt)]))
        .watch();
  }

  // ── Single note ─────────────────────────────────────────────────────────────

  Future<Note?> getNoteById(int id) =>
      (select(notes)..where((t) => t.id.equals(id))).getSingleOrNull();

  // ── Insert / update ─────────────────────────────────────────────────────────

  Future<int> insertNote(NotesCompanion note) => into(notes).insert(note);

  Future<bool> updateNote(NotesCompanion note) => update(notes).replace(note);

  Future<void> moveNotesToFolder(List<int> ids, int? folderId) async {
    if (ids.isEmpty) return;
    await (update(notes)..where((t) => t.id.isIn(ids))).write(
      NotesCompanion(folderId: Value<int?>(folderId)),
    );
  }

  Future<void> setPinnedForNotes(List<int> ids, bool pinned) async {
    if (ids.isEmpty) return;
    await (update(notes)..where((t) => t.id.isIn(ids))).write(
      NotesCompanion(isPinned: Value(pinned)),
    );
  }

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

  // ── Insights ───────────────────────────────────────────────────────────────────

  /// Lightweight rows for insights aggregation. Selects only the columns needed
  /// for line parsing and time/folder grouping, filtered in SQL (no trashed
  /// notes, optional createdAt range).
  Future<List<InsightNoteRow>> getInsightNoteRows({
    DateTime? from,
    DateTime? to,
  }) async {
    final query = selectOnly(notes)
      ..addColumns([
        notes.id,
        notes.title,
        notes.content,
        notes.createdAt,
        notes.folderId,
      ])
      ..where(notes.deletedAt.isNull());
    if (from != null) {
      query.where(notes.createdAt.isBiggerOrEqualValue(from));
    }
    if (to != null) {
      query.where(notes.createdAt.isSmallerThanValue(to));
    }
    final rows = await query.get();
    return rows
        .map(
          (row) => InsightNoteRow(
            id: row.read(notes.id)!,
            title: row.read(notes.title) ?? '',
            content: row.read(notes.content) ?? '',
            createdAt: row.read(notes.createdAt)!,
            folderId: row.read(notes.folderId),
          ),
        )
        .toList();
  }
}

/// Minimal note projection used by insights aggregation.
class InsightNoteRow {
  const InsightNoteRow({
    required this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    required this.folderId,
  });

  final int id;
  final String title;
  final String content;
  final DateTime createdAt;
  final int? folderId;
}
