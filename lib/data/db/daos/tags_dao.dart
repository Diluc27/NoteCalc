import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/note_tags_table.dart';
import '../tables/tags_table.dart';

part 'tags_dao.g.dart';

@DriftAccessor(tables: [Tags, NoteTags])
class TagsDao extends DatabaseAccessor<AppDatabase> with _$TagsDaoMixin {
  TagsDao(super.db);

  Stream<List<Tag>> watchAllTags() =>
      (select(tags)..orderBy([(t) => OrderingTerm.asc(t.name.lower())])).watch();

  Future<List<Tag>> getAllTags() =>
      (select(tags)..orderBy([(t) => OrderingTerm.asc(t.name.lower())])).get();

  Future<int> insertTag(TagsCompanion tag) => into(tags).insert(tag);

  /// Finds a tag by name (case-insensitive) or creates it.
  Future<Tag> findOrCreateTag(String name) async {
    final trimmed = name.trim();
    final existing = await (select(tags)
          ..where((t) => t.name.lower().equals(trimmed.toLowerCase())))
        .getSingleOrNull();
    if (existing != null) return existing;

    final id = await insertTag(TagsCompanion(name: Value(trimmed)));
    return (select(tags)..where((t) => t.id.equals(id))).getSingle();
  }

  /// Replaces the full set of tags for a note atomically.
  Future<void> setTagsForNote(int noteId, List<int> tagIds) async {
    await (delete(noteTags)..where((t) => t.noteId.equals(noteId))).go();
    final unique = tagIds.toSet().toList();
    if (unique.isEmpty) return;
    await batch((b) {
      b.insertAll(
        noteTags,
        unique.map(
          (tagId) => NoteTagsCompanion(
            noteId: Value(noteId),
            tagId: Value(tagId),
          ),
        ),
      );
    });
  }

  Stream<List<Tag>> watchTagsForNote(int noteId) {
    final query = select(tags).join([
      innerJoin(noteTags, noteTags.tagId.equalsExp(tags.id)),
    ])
      ..where(noteTags.noteId.equals(noteId))
      ..orderBy([OrderingTerm.asc(tags.name.lower())]);
    return query
        .watch()
        .map((rows) => rows.map((r) => r.readTable(tags)).toList());
  }

  Future<List<Tag>> getTagsForNote(int noteId) {
    final query = select(tags).join([
      innerJoin(noteTags, noteTags.tagId.equalsExp(tags.id)),
    ])
      ..where(noteTags.noteId.equals(noteId))
      ..orderBy([OrderingTerm.asc(tags.name.lower())]);
    return query
        .get()
        .then((rows) => rows.map((r) => r.readTable(tags)).toList());
  }

  /// A live noteId → tags map used by the notes list to label every card
  /// without opening one stream per note.
  Stream<Map<int, List<Tag>>> watchNoteTagMap() {
    final query = select(tags).join([
      innerJoin(noteTags, noteTags.tagId.equalsExp(tags.id)),
    ])
      ..orderBy([OrderingTerm.asc(tags.name.lower())]);
    return query.watch().map((rows) {
      final map = <int, List<Tag>>{};
      for (final row in rows) {
        final noteId = row.readTable(noteTags).noteId;
        map.putIfAbsent(noteId, () => <Tag>[]).add(row.readTable(tags));
      }
      return map;
    });
  }

  Future<void> addTagToNote(int noteId, int tagId) async {
    await into(noteTags).insert(
      NoteTagsCompanion(noteId: Value(noteId), tagId: Value(tagId)),
      mode: InsertMode.insertOrIgnore,
    );
  }

  Future<void> removeTagFromNote(int noteId, int tagId) async {
    await (delete(noteTags)..where(
          (t) => t.noteId.equals(noteId) & t.tagId.equals(tagId),
        ))
        .go();
  }
}
