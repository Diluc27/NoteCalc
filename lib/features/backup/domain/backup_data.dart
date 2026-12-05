import 'dart:convert';

/// Bumped whenever the backup JSON shape changes incompatibly.
const int kBackupSchemaVersion = 1;

/// A clear, user-facing failure while reading a backup file.
class BackupException implements Exception {
  const BackupException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// The complete NoteCalc database state in a portable JSON document.
///
/// Notes keep their soft-deleted (`deletedAt`) and locked state: a backup is a
/// byte-for-byte record of the user's data, including items in the trash.
class BackupData {
  const BackupData({
    required this.schemaVersion,
    required this.appVersion,
    required this.exportedAt,
    required this.notes,
    required this.folders,
    required this.tags,
    required this.noteTags,
    required this.customEmoji,
    required this.settings,
  });

  final int schemaVersion;
  final String appVersion;
  final DateTime exportedAt;
  final List<BackupNote> notes;
  final List<BackupFolder> folders;
  final List<BackupTag> tags;
  final List<BackupNoteTag> noteTags;
  final List<BackupCustomEmoji> customEmoji;
  final List<BackupSetting> settings;

  String encode() => const JsonEncoder.withIndent('  ').convert(toJson());

  Map<String, dynamic> toJson() => {
        'schemaVersion': schemaVersion,
        'appVersion': appVersion,
        'exportedAt': exportedAt.toIso8601String(),
        'notes': [for (final note in notes) note.toJson()],
        'folders': [for (final folder in folders) folder.toJson()],
        'tags': [for (final tag in tags) tag.toJson()],
        'noteTags': [for (final link in noteTags) link.toJson()],
        'customEmoji': [for (final emoji in customEmoji) emoji.toJson()],
        'settings': [for (final setting in settings) setting.toJson()],
      };

  static BackupData decode(String source) {
    Object? decoded;
    try {
      decoded = jsonDecode(source);
    } on FormatException catch (error) {
      throw BackupException(
        'This is not a valid NoteCalc backup file: ${error.message}',
      );
    }
    if (decoded is! Map) {
      throw const BackupException(
        'This is not a valid NoteCalc backup file.',
      );
    }
    return BackupData.fromJson(decoded.cast<String, dynamic>());
  }

  static BackupData fromJson(Map<String, dynamic> json) {
    final schema = _asInt(json['schemaVersion'], 'schemaVersion');
    if (schema > kBackupSchemaVersion) {
      throw BackupException(
        'This backup was created by a newer version of NoteCalc '
        '(schema $schema). Update the app before restoring it.',
      );
    }
    if (schema != kBackupSchemaVersion) {
      throw BackupException(
        'Unsupported backup schema version: $schema.',
      );
    }

    return BackupData(
      schemaVersion: schema,
      appVersion: _asString(json['appVersion'], 'appVersion'),
      exportedAt: _asDate(json['exportedAt'], 'exportedAt'),
      notes: _asList(json['notes'], 'notes')
          .map((item) => BackupNote.fromJson(_asMap(item, 'notes')))
          .toList(growable: false),
      folders: _asList(json['folders'], 'folders')
          .map((item) => BackupFolder.fromJson(_asMap(item, 'folders')))
          .toList(growable: false),
      tags: _asList(json['tags'], 'tags')
          .map((item) => BackupTag.fromJson(_asMap(item, 'tags')))
          .toList(growable: false),
      noteTags: _asList(json['noteTags'], 'noteTags')
          .map((item) => BackupNoteTag.fromJson(_asMap(item, 'noteTags')))
          .toList(growable: false),
      customEmoji: _asList(json['customEmoji'], 'customEmoji')
          .map((item) =>
              BackupCustomEmoji.fromJson(_asMap(item, 'customEmoji')))
          .toList(growable: false),
      settings: _asList(json['settings'], 'settings')
          .map((item) => BackupSetting.fromJson(_asMap(item, 'settings')))
          .toList(growable: false),
    );
  }
}

class BackupNote {
  const BackupNote({
    required this.id,
    required this.title,
    required this.content,
    required this.total,
    required this.isLocked,
    required this.isPinned,
    required this.createdAt,
    required this.updatedAt,
    required this.deletedAt,
    required this.folderId,
  });

  final int id;
  final String title;
  final String content;
  final double total;
  final bool isLocked;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final int? folderId;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'content': content,
        'total': total,
        'isLocked': isLocked,
        'isPinned': isPinned,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'deletedAt': deletedAt?.toIso8601String(),
        'folderId': folderId,
      };

  static BackupNote fromJson(Map<String, dynamic> json) => BackupNote(
        id: _asInt(json['id'], 'note.id'),
        title: _asString(json['title'], 'note.title'),
        content: _asString(json['content'], 'note.content'),
        total: _asDouble(json['total'], 'note.total'),
        isLocked: _asBool(json['isLocked'], 'note.isLocked'),
        isPinned: _asBool(json['isPinned'], 'note.isPinned'),
        createdAt: _asDate(json['createdAt'], 'note.createdAt'),
        updatedAt: _asDate(json['updatedAt'], 'note.updatedAt'),
        deletedAt: _asNullableDate(json['deletedAt'], 'note.deletedAt'),
        folderId: _asNullableInt(json['folderId'], 'note.folderId'),
      );
}

class BackupFolder {
  const BackupFolder({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.emoji,
    required this.color,
  });

  final int id;
  final String name;
  final DateTime createdAt;
  final String? emoji;
  final int? color;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'createdAt': createdAt.toIso8601String(),
        'emoji': emoji,
        'color': color,
      };

  static BackupFolder fromJson(Map<String, dynamic> json) => BackupFolder(
        id: _asInt(json['id'], 'folder.id'),
        name: _asString(json['name'], 'folder.name'),
        createdAt: _asDate(json['createdAt'], 'folder.createdAt'),
        emoji: _asNullableString(json['emoji'], 'folder.emoji'),
        color: _asNullableInt(json['color'], 'folder.color'),
      );
}

class BackupTag {
  const BackupTag({required this.id, required this.name});

  final int id;
  final String name;

  Map<String, dynamic> toJson() => {'id': id, 'name': name};

  static BackupTag fromJson(Map<String, dynamic> json) => BackupTag(
        id: _asInt(json['id'], 'tag.id'),
        name: _asString(json['name'], 'tag.name'),
      );
}

class BackupNoteTag {
  const BackupNoteTag({required this.noteId, required this.tagId});

  final int noteId;
  final int tagId;

  Map<String, dynamic> toJson() => {'noteId': noteId, 'tagId': tagId};

  static BackupNoteTag fromJson(Map<String, dynamic> json) => BackupNoteTag(
        noteId: _asInt(json['noteId'], 'noteTag.noteId'),
        tagId: _asInt(json['tagId'], 'noteTag.tagId'),
      );
}

class BackupCustomEmoji {
  const BackupCustomEmoji({
    required this.id,
    required this.keyword,
    required this.emoji,
    required this.createdAt,
  });

  final int id;
  final String keyword;
  final String emoji;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'keyword': keyword,
        'emoji': emoji,
        'createdAt': createdAt.toIso8601String(),
      };

  static BackupCustomEmoji fromJson(Map<String, dynamic> json) =>
      BackupCustomEmoji(
        id: _asInt(json['id'], 'customEmoji.id'),
        keyword: _asString(json['keyword'], 'customEmoji.keyword'),
        emoji: _asString(json['emoji'], 'customEmoji.emoji'),
        createdAt: _asDate(json['createdAt'], 'customEmoji.createdAt'),
      );
}

class BackupSetting {
  const BackupSetting({required this.key, required this.value});

  final String key;
  final String value;

  Map<String, dynamic> toJson() => {'key': key, 'value': value};

  static BackupSetting fromJson(Map<String, dynamic> json) => BackupSetting(
        key: _asString(json['key'], 'setting.key'),
        value: _asString(json['value'], 'setting.value'),
      );
}

// ── Validating readers ────────────────────────────────────────────────────────

Map<String, dynamic> _asMap(Object? value, String field) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return value.cast<String, dynamic>();
  throw BackupException('Invalid backup: "$field" is missing or malformed.');
}

List<dynamic> _asList(Object? value, String field) {
  if (value is List) return value;
  throw BackupException('Invalid backup: "$field" is missing or malformed.');
}

String _asString(Object? value, String field) {
  if (value is String) return value;
  throw BackupException('Invalid backup: "$field" must be text.');
}

String? _asNullableString(Object? value, String field) {
  if (value == null) return null;
  return _asString(value, field);
}

int _asInt(Object? value, String field) {
  if (value is int) return value;
  if (value is num && value == value.roundToDouble()) return value.toInt();
  throw BackupException('Invalid backup: "$field" must be a whole number.');
}

int? _asNullableInt(Object? value, String field) {
  if (value == null) return null;
  return _asInt(value, field);
}

double _asDouble(Object? value, String field) {
  if (value is num) return value.toDouble();
  throw BackupException('Invalid backup: "$field" must be a number.');
}

bool _asBool(Object? value, String field) {
  if (value is bool) return value;
  throw BackupException('Invalid backup: "$field" must be true or false.');
}

DateTime _asDate(Object? value, String field) {
  final text = _asString(value, field);
  final parsed = DateTime.tryParse(text);
  if (parsed == null) {
    throw BackupException('Invalid backup: "$field" is not a valid date.');
  }
  return parsed;
}

DateTime? _asNullableDate(Object? value, String field) {
  if (value == null) return null;
  return _asDate(value, field);
}
