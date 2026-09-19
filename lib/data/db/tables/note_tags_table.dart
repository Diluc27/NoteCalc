import 'package:drift/drift.dart';

import 'notes_table.dart';
import 'tags_table.dart';

class NoteTags extends Table {
  IntColumn get noteId => integer().references(Notes, #id)();
  IntColumn get tagId => integer().references(Tags, #id)();

  @override
  Set<Column> get primaryKey => {noteId, tagId};
}
