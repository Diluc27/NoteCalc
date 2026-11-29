import 'dart:io';

import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

import 'package:notecalc/data/db/app_database.dart';

void main() {
  test('v1 database migrates to v2 without losing data', () async {
    final dir = Directory.systemTemp.createTempSync('nc_mig_');
    final file = File(p.join(dir.path, 'test.sqlite'));
    if (file.existsSync()) file.deleteSync();

    // Build a v1 database manually.
    final raw = sqlite3.sqlite3.open(file.path);
    raw.execute('''
      CREATE TABLE folders (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, created_at INTEGER NOT NULL);
      CREATE TABLE notes (id INTEGER PRIMARY KEY AUTOINCREMENT, title TEXT NOT NULL, content TEXT NOT NULL, folder_id INTEGER REFERENCES folders(id), total REAL NOT NULL DEFAULT 0, is_locked INTEGER NOT NULL DEFAULT 0, created_at INTEGER NOT NULL, updated_at INTEGER NOT NULL);
      CREATE TABLE tags (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL UNIQUE);
      CREATE TABLE note_tags (note_id INTEGER NOT NULL REFERENCES notes(id), tag_id INTEGER NOT NULL REFERENCES tags(id), PRIMARY KEY(note_id, tag_id));
    ''');
    raw.execute("INSERT INTO folders (name, created_at) VALUES ('F1', 1000)");
    raw.execute(
        "INSERT INTO notes (title, content, folder_id, total, is_locked, created_at, updated_at) VALUES ('T1','C1',1,5.0,0,1000,1000)");
    raw.execute("INSERT INTO tags (name) VALUES ('tag1')");
    raw.execute("INSERT INTO note_tags (note_id, tag_id) VALUES (1,1)");
    raw.execute('PRAGMA user_version = 1');
    raw.close();

    final db = AppDatabase(NativeDatabase.createInBackground(file));
    // Trigger migration.
    final notes = await db.select(db.notes).get();
    final folders = await db.select(db.folders).get();
    final tags = await db.select(db.tags).get();
    final noteTags = await db.select(db.noteTags).get();

    expect(notes.length, 1);
    expect(notes.first.title, 'T1');
    expect(notes.first.deletedAt, null);
    expect(notes.first.isPinned, isFalse);
    expect(folders.length, 1);
    expect(folders.first.emoji, null);
    expect(folders.first.color, null);
    expect(tags.length, 1);
    expect(noteTags.length, 1);

    // New tables exist.
    await db.select(db.appSettings).get();
    await db.select(db.customEmoji).get();

    await db.close();
    try {
      dir.deleteSync(recursive: true);
    } catch (_) {}
  });
}
