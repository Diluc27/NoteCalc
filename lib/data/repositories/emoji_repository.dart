import 'package:drift/drift.dart';

import '../db/app_database.dart';

/// CRUD for the user's custom keyword → emoji mappings. Built-in entries live
/// in code (`emoji_dictionary.dart`); only overrides are stored in the
/// `custom_emoji` table.
class EmojiRepository {
  const EmojiRepository(this._db);
  final AppDatabase _db;

  Stream<List<CustomEmojiData>> watchCustomEmoji() =>
      (_db.select(_db.customEmoji)
            ..orderBy([(t) => OrderingTerm.asc(t.keyword)]))
          .watch();

  Future<List<CustomEmojiData>> getCustomEmoji() =>
      (_db.select(_db.customEmoji)
            ..orderBy([(t) => OrderingTerm.asc(t.keyword)]))
          .get();

  Future<Map<String, String>> getCustomEmojiMap() async {
    final rows = await getCustomEmoji();
    return {for (final row in rows) row.keyword: row.emoji};
  }

  Future<bool> keywordExists(String keyword, {int? excludingId}) async {
    final normalized = keyword.trim().toLowerCase();
    final query = _db.select(_db.customEmoji)
      ..where((t) => t.keyword.equals(normalized));
    if (excludingId != null) {
      query.where((t) => t.id.equals(excludingId).not());
    }
    return (await query.getSingleOrNull()) != null;
  }

  Future<int> addCustomEmoji(String keyword, String emoji) {
    final normalized = keyword.trim().toLowerCase();
    return _db.into(_db.customEmoji).insert(
          CustomEmojiCompanion(
            keyword: Value(normalized),
            emoji: Value(emoji.trim()),
            createdAt: Value(DateTime.now()),
          ),
        );
  }

  Future<void> updateCustomEmoji(
    int id, {
    required String keyword,
    required String emoji,
  }) async {
    await (_db.update(_db.customEmoji)..where((t) => t.id.equals(id))).write(
      CustomEmojiCompanion(
        keyword: Value(keyword.trim().toLowerCase()),
        emoji: Value(emoji.trim()),
      ),
    );
  }

  Future<void> deleteCustomEmoji(int id) async {
    await (_db.delete(_db.customEmoji)..where((t) => t.id.equals(id))).go();
  }

  Future<void> clearCustomEmoji() async {
    await _db.delete(_db.customEmoji).go();
  }
}
