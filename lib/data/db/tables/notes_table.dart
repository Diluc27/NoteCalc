import 'package:drift/drift.dart';

import 'folders_table.dart';

class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text()();
  TextColumn get content => text()();
  // Nullable FK → folders.id; setting to null "unassigns" note from folder
  IntColumn get folderId =>
      integer().nullable().references(Folders, #id)();
  RealColumn get total => real().withDefault(const Constant(0.0))();
  BoolColumn get isLocked => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();
  // Soft delete: null means active; non-null means in trash.
  DateTimeColumn get deletedAt => dateTime().nullable()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
}
