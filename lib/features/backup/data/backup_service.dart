import 'package:drift/drift.dart';

import '../../../data/db/app_database.dart';
import '../domain/backup_data.dart';

enum RestoreMode { merge, replace }

class RestoreSummary {
  const RestoreSummary({
    required this.notes,
    required this.folders,
    required this.tags,
    required this.customEmoji,
  });

  final int notes;
  final int folders;
  final int tags;
  final int customEmoji;
}

/// Reads and writes the complete app dataset for Settings > Backup & restore.
class BackupService {
  const BackupService(this._db);

  final AppDatabase _db;

  Future<BackupData> createBackup({required String appVersion}) async {
    final notes = await (_db.select(_db.notes)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    final folders = await (_db.select(_db.folders)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    final tags = await (_db.select(_db.tags)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    final noteTags = await (_db.select(_db.noteTags)
          ..orderBy([
            (t) => OrderingTerm.asc(t.noteId),
            (t) => OrderingTerm.asc(t.tagId),
          ]))
        .get();
    final customEmoji = await (_db.select(_db.customEmoji)
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .get();
    final settings = await (_db.select(_db.appSettings)
          ..orderBy([(t) => OrderingTerm.asc(t.key)]))
        .get();

    return BackupData(
      schemaVersion: kBackupSchemaVersion,
      appVersion: appVersion,
      exportedAt: DateTime.now(),
      notes: [
        for (final note in notes)
          BackupNote(
            id: note.id,
            title: note.title,
            content: note.content,
            total: note.total,
            isLocked: note.isLocked,
            isPinned: note.isPinned,
            createdAt: note.createdAt,
            updatedAt: note.updatedAt,
            deletedAt: note.deletedAt,
            folderId: note.folderId,
          ),
      ],
      folders: [
        for (final folder in folders)
          BackupFolder(
            id: folder.id,
            name: folder.name,
            createdAt: folder.createdAt,
            emoji: folder.emoji,
            color: folder.color,
          ),
      ],
      tags: [
        for (final tag in tags) BackupTag(id: tag.id, name: tag.name),
      ],
      noteTags: [
        for (final link in noteTags)
          BackupNoteTag(noteId: link.noteId, tagId: link.tagId),
      ],
      customEmoji: [
        for (final emoji in customEmoji)
          BackupCustomEmoji(
            id: emoji.id,
            keyword: emoji.keyword,
            emoji: emoji.emoji,
            createdAt: emoji.createdAt,
          ),
      ],
      settings: [
        for (final setting in settings)
          BackupSetting(key: setting.key, value: setting.value),
      ],
    );
  }

  Future<RestoreSummary> restore(
    BackupData data, {
    required RestoreMode mode,
  }) async {
    await _db.transaction(() async {
      if (mode == RestoreMode.replace) {
        await _replace(data);
      } else {
        await _merge(data);
      }
    });

    return RestoreSummary(
      notes: data.notes.length,
      folders: data.folders.length,
      tags: data.tags.length,
      customEmoji: data.customEmoji.length,
    );
  }

  Future<void> _replace(BackupData data) async {
    // Delete children before parents so foreign-key constraints stay happy.
    await _db.delete(_db.noteTags).go();
    await _db.delete(_db.notes).go();
    await _db.delete(_db.tags).go();
    await _db.delete(_db.customEmoji).go();
    await _db.delete(_db.appSettings).go();
    await _db.delete(_db.folders).go();

    for (final folder in data.folders) {
      await _db.into(_db.folders).insert(
            FoldersCompanion(
              id: Value(folder.id),
              name: Value(folder.name),
              createdAt: Value(folder.createdAt),
              emoji: Value(folder.emoji),
              color: Value(folder.color),
            ),
          );
    }
    for (final tag in data.tags) {
      await _db.into(_db.tags).insert(
            TagsCompanion(id: Value(tag.id), name: Value(tag.name)),
          );
    }
    for (final note in data.notes) {
      await _db.into(_db.notes).insert(
            NotesCompanion(
              id: Value(note.id),
              title: Value(note.title),
              content: Value(note.content),
              folderId: Value(note.folderId),
              total: Value(note.total),
              isLocked: Value(note.isLocked),
              createdAt: Value(note.createdAt),
              updatedAt: Value(note.updatedAt),
              deletedAt: Value(note.deletedAt),
              isPinned: Value(note.isPinned),
            ),
          );
    }
    for (final link in data.noteTags) {
      await _db.into(_db.noteTags).insert(
            NoteTagsCompanion(
              noteId: Value(link.noteId),
              tagId: Value(link.tagId),
            ),
          );
    }
    for (final emoji in data.customEmoji) {
      await _db.into(_db.customEmoji).insert(
            CustomEmojiCompanion(
              id: Value(emoji.id),
              keyword: Value(emoji.keyword),
              emoji: Value(emoji.emoji),
              createdAt: Value(emoji.createdAt),
            ),
          );
    }
    for (final setting in data.settings) {
      await _db.into(_db.appSettings).insert(
            AppSettingsCompanion(
              key: Value(setting.key),
              value: Value(setting.value),
            ),
          );
    }
  }

  Future<void> _merge(BackupData data) async {
    final folderIds = <int, int>{};
    for (final folder in data.folders) {
      final existing = await (_db.select(_db.folders)
            ..where((t) => t.name.equals(folder.name)))
          .getSingleOrNull();
      if (existing != null) {
        folderIds[folder.id] = existing.id;
      } else {
        folderIds[folder.id] = await _db.into(_db.folders).insert(
              FoldersCompanion(
                name: Value(folder.name),
                createdAt: Value(folder.createdAt),
                emoji: Value(folder.emoji),
                color: Value(folder.color),
              ),
            );
      }
    }

    final tagIds = <int, int>{};
    for (final tag in data.tags) {
      final existing = await (_db.select(_db.tags)
            ..where((t) => t.name.equals(tag.name)))
          .getSingleOrNull();
      tagIds[tag.id] = existing?.id ??
          await _db.into(_db.tags).insert(
                TagsCompanion(name: Value(tag.name)),
              );
    }

    final noteIds = <int, int>{};
    for (final note in data.notes) {
      noteIds[note.id] = await _db.into(_db.notes).insert(
            NotesCompanion(
              title: Value(note.title),
              content: Value(note.content),
              folderId: Value(
                note.folderId == null ? null : folderIds[note.folderId],
              ),
              total: Value(note.total),
              isLocked: Value(note.isLocked),
              createdAt: Value(note.createdAt),
              updatedAt: Value(note.updatedAt),
              deletedAt: Value(note.deletedAt),
              isPinned: Value(note.isPinned),
            ),
          );
    }

    for (final link in data.noteTags) {
      final noteId = noteIds[link.noteId];
      final tagId = tagIds[link.tagId];
      if (noteId == null || tagId == null) continue;
      await _db.into(_db.noteTags).insertOnConflictUpdate(
            NoteTagsCompanion(
              noteId: Value(noteId),
              tagId: Value(tagId),
            ),
          );
    }

    for (final emoji in data.customEmoji) {
      final existing = await (_db.select(_db.customEmoji)
            ..where((t) => t.keyword.equals(emoji.keyword)))
          .getSingleOrNull();
      if (existing == null) {
        await _db.into(_db.customEmoji).insert(
              CustomEmojiCompanion(
                keyword: Value(emoji.keyword),
                emoji: Value(emoji.emoji),
                createdAt: Value(emoji.createdAt),
              ),
            );
      } else {
        await (_db.update(_db.customEmoji)
              ..where((t) => t.id.equals(existing.id)))
            .write(CustomEmojiCompanion(emoji: Value(emoji.emoji)));
      }
    }

    for (final setting in data.settings) {
      await _db.into(_db.appSettings).insertOnConflictUpdate(
            AppSettingsCompanion(
              key: Value(setting.key),
              value: Value(setting.value),
            ),
          );
    }
  }
}
