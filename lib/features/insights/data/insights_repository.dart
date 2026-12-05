import '../../../data/db/app_database.dart';
import '../../../data/repositories/emoji_repository.dart';
import 'insights_aggregator.dart';
import 'insights_models.dart';

class InsightsRepository {
  const InsightsRepository(this._db);

  final AppDatabase _db;
  static const InsightsAggregator _aggregator = InsightsAggregator();

  /// Loads aggregated insights for [filter]. Aggregation happens here (not in
  /// the UI) over a minimal-column SQL query.
  Future<InsightsData> load({
    required InsightsFilter filter,
    DateTime? now,
  }) async {
    final anchor = now ?? DateTime.now();
    final range = _rangeFor(filter, anchor);

    final rows = await _db.notesDao.getInsightNoteRows(
      from: range.start,
      to: range.end,
    );

    final folders = await _db.foldersDao.getAllFolders();
    final folderMeta = <int?, FolderMeta>{
      null: const FolderMeta(name: 'Unfiled'),
      for (final f in folders)
        f.id: FolderMeta(name: f.name, emoji: f.emoji),
    };

    final customEmoji = await EmojiRepository(_db).getCustomEmojiMap();

    return _aggregator.aggregate(
      rows: rows,
      includeNegatives: filter.includeNegatives,
      rangeStart: range.start,
      rangeEnd: range.end,
      folderMeta: folderMeta,
      customEmoji: customEmoji.isEmpty ? null : customEmoji,
    );
  }

  /// Pure range calculation exposed for tests.
  static ({DateTime start, DateTime end}) rangeFor(
    InsightsFilter filter,
    DateTime now,
  ) => _rangeFor(filter, now);

  static ({DateTime start, DateTime end}) _rangeFor(
    InsightsFilter filter,
    DateTime now,
  ) {
    final today = DateTime(now.year, now.month, now.day);
    switch (filter.preset) {
      case InsightsRangePreset.week:
        // Last 7 days including today.
        final start = today.subtract(const Duration(days: 6));
        final end = today.add(const Duration(days: 1));
        return (start: start, end: end);
      case InsightsRangePreset.month:
        final start = DateTime(today.year, today.month, 1);
        final end = DateTime(today.year, today.month + 1, 1);
        return (start: start, end: end);
      case InsightsRangePreset.custom:
        final from = filter.customFrom ?? today.subtract(const Duration(days: 29));
        final to = filter.customTo ?? today;
        final start = DateTime(from.year, from.month, from.day);
        final end = DateTime(to.year, to.month, to.day).add(const Duration(days: 1));
        // Guard against inverted ranges.
        if (!end.isAfter(start)) {
          return (start: start, end: start.add(const Duration(days: 1)));
        }
        return (start: start, end: end);
    }
  }
}
