import 'package:drift/drift.dart';

import '../db/app_database.dart';

class TagsRepository {
  const TagsRepository(this._db);
  final AppDatabase _db;

  Stream<List<Tag>> watchAllTags() => _db.tagsDao.watchAllTags();

  Stream<Map<int, List<Tag>>> watchNoteTagMap() =>
      _db.tagsDao.watchNoteTagMap();

  Future<int> createTag(String name) =>
      _db.tagsDao.insertTag(TagsCompanion(name: Value(name)));

  Future<Tag> findOrCreateTag(String name) =>
      _db.tagsDao.findOrCreateTag(name);

  Future<void> setTagsForNote(int noteId, List<int> tagIds) =>
      _db.tagsDao.setTagsForNote(noteId, tagIds);

  Future<void> addTagToNote(int noteId, int tagId) =>
      _db.tagsDao.addTagToNote(noteId, tagId);

  Future<void> removeTagFromNote(int noteId, int tagId) =>
      _db.tagsDao.removeTagFromNote(noteId, tagId);

  Stream<List<Tag>> watchTagsForNote(int noteId) =>
      _db.tagsDao.watchTagsForNote(noteId);

  Future<List<Tag>> getTagsForNote(int noteId) =>
      _db.tagsDao.getTagsForNote(noteId);
}
