import 'package:drift/drift.dart';

class CustomEmoji extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get keyword => text().unique()();
  TextColumn get emoji => text()();
  DateTimeColumn get createdAt => dateTime()();
}
