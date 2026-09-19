import 'package:drift/drift.dart';

import '../db/app_database.dart';

class TagsRepository {
  const TagsRepository(this._db);
  final AppDatabase _db;

  Stream<List<Tag>> watchAllTags() => _db.tagsDao.watchAllTags();

  Future<int> createTag(String name) =>
      _db.tagsDao.insertTag(TagsCompanion(name: Value(name)));

  Future<void> setTagsForNote(int noteId, List<int> tagIds) =>
      _db.tagsDao.setTagsForNote(noteId, tagIds);

  Stream<List<Tag>> watchTagsForNote(int noteId) =>
      _db.tagsDao.watchTagsForNote(noteId);
}
