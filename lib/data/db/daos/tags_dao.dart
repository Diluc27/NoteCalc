import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/note_tags_table.dart';
import '../tables/tags_table.dart';

part 'tags_dao.g.dart';

@DriftAccessor(tables: [Tags, NoteTags])
class TagsDao extends DatabaseAccessor<AppDatabase> with _$TagsDaoMixin {
  TagsDao(super.db);

  Stream<List<Tag>> watchAllTags() => select(tags).watch();

  Future<int> insertTag(TagsCompanion tag) => into(tags).insert(tag);

  /// Replaces the full set of tags for a note atomically.
  Future<void> setTagsForNote(int noteId, List<int> tagIds) async {
    await (delete(noteTags)..where((t) => t.noteId.equals(noteId))).go();
    await batch((b) {
      b.insertAll(
        noteTags,
        tagIds.map(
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
      ..where(noteTags.noteId.equals(noteId));
    return query
        .watch()
        .map((rows) => rows.map((r) => r.readTable(tags)).toList());
  }
}
