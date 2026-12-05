import 'package:intl/intl.dart';

import '../../../core/parsing/line_parser.dart';
import '../../../data/db/daos/notes_dao.dart';
import 'insights_models.dart';

/// Pure aggregation logic for the Insights screen.
///
/// Kept free of DB/Flutter dependencies so it can be unit tested directly.
class InsightsAggregator {
  const InsightsAggregator();

  static const String otherEmoji = '📄';
  static const String otherLabel = 'Other';

  InsightsData aggregate({
    required List<InsightNoteRow> rows,
    required bool includeNegatives,
    required DateTime rangeStart,
    required DateTime rangeEnd,
    required Map<int?, FolderMeta> folderMeta,
    Map<String, String>? customEmoji,
  }) {
    final byCategory = <String, _CategoryAcc>{};
    final byDay = <DateTime, double>{};
    final byFolder = <int?, _FolderAcc>{};

    for (final row in rows) {
      final created = row.createdAt;
      if (created.isBefore(rangeStart) || !created.isBefore(rangeEnd)) {
        continue;
      }

      final lines = row.content.split('\n');
      var noteIncluded = 0;
      for (final raw in lines) {
        final parsed = parseLine(raw, customEmoji: customEmoji);
        final amount = parsed.amount;
        if (amount == null) continue;
        if (!includeNegatives && amount <= 0) continue;
        if (includeNegatives && amount == 0) continue;

        final emoji = (parsed.emoji == null || parsed.emoji!.isEmpty)
            ? otherEmoji
            : parsed.emoji!;
        final text = parsed.displayText.trim().isEmpty
            ? (raw.trim().isEmpty ? '(empty line)' : raw.trim())
            : parsed.displayText.trim();

        final line = InsightLine(
          noteId: row.id,
          noteTitle: row.title.trim().isEmpty ? 'Untitled' : row.title.trim(),
          text: text,
          emoji: emoji,
          amount: amount,
          createdAt: created,
          folderId: row.folderId,
        );

        final cat = byCategory.putIfAbsent(
          emoji,
          () => _CategoryAcc(emoji: emoji),
        );
        cat.total += amount;
        cat.lines.add(line);

        final day = DateTime(created.year, created.month, created.day);
        byDay[day] = (byDay[day] ?? 0) + amount;

        final folderKey = row.folderId;
        final folder = byFolder.putIfAbsent(
          folderKey,
          () => _FolderAcc(
            folderId: folderKey,
            name: folderMeta[folderKey]?.name ?? 'Unfiled',
            emoji: folderMeta[folderKey]?.emoji,
          ),
        );
        folder.total += amount;
        noteIncluded++;
      }

      if (noteIncluded > 0) {
        final folderKey = row.folderId;
        final folder = byFolder.putIfAbsent(
          folderKey,
          () => _FolderAcc(
            folderId: folderKey,
            name: folderMeta[folderKey]?.name ?? 'Unfiled',
            emoji: folderMeta[folderKey]?.emoji,
          ),
        );
        folder.noteIds.add(row.id);
      }
    }

    final categories = byCategory.values
        .map(
          (c) => CategoryTotal(
            emoji: c.emoji,
            label: c.emoji == otherEmoji ? otherLabel : c.emoji,
            total: c.total,
            lineCount: c.lines.length,
            lines: List.unmodifiable(
              c.lines..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
            ),
          ),
        )
        .toList()
      ..sort((a, b) => b.total.abs().compareTo(a.total.abs()));

    final timeBuckets = _buildBuckets(byDay, rangeStart, rangeEnd);

    final folderTotals = byFolder.values
        .map(
          (f) => FolderTotal(
            folderId: f.folderId,
            name: f.name,
            emoji: f.emoji,
            total: f.total,
            noteCount: f.noteIds.length,
          ),
        )
        .toList()
      ..sort((a, b) => b.total.abs().compareTo(a.total.abs()));

    final grandTotal = categories.fold<double>(0, (s, c) => s + c.total);
    final lineCount = categories.fold<int>(0, (s, c) => s + c.lineCount);

    return InsightsData(
      categories: List.unmodifiable(categories),
      timeBuckets: List.unmodifiable(timeBuckets),
      folderTotals: List.unmodifiable(folderTotals),
      grandTotal: grandTotal,
      lineCount: lineCount,
    );
  }

  List<TimeBucket> _buildBuckets(
    Map<DateTime, double> byDay,
    DateTime rangeStart,
    DateTime rangeEnd,
  ) {
    final startDay = DateTime(rangeStart.year, rangeStart.month, rangeStart.day);
    // rangeEnd is exclusive; the last included day is the day before rangeEnd
    // unless rangeEnd is exactly midnight.
    final lastMoment = rangeEnd.subtract(const Duration(microseconds: 1));
    final endDay = DateTime(lastMoment.year, lastMoment.month, lastMoment.day);
    final dayCount = endDay.difference(startDay).inDays + 1;
    if (dayCount <= 0) return const [];

    // Month buckets for long custom ranges (> 90 days), otherwise day buckets.
    if (dayCount > 90) {
      final buckets = <TimeBucket>[];
      var cursor = DateTime(startDay.year, startDay.month);
      final endMonth = DateTime(endDay.year, endDay.month);
      while (!cursor.isAfter(endMonth)) {
        final next = DateTime(cursor.year, cursor.month + 1);
        var total = 0.0;
        for (final entry in byDay.entries) {
          final d = entry.key;
          if (!d.isBefore(cursor) && d.isBefore(next)) {
            total += entry.value;
          }
        }
        buckets.add(
          TimeBucket(
            start: cursor,
            label: DateFormat('MMM yy').format(cursor),
            total: total,
          ),
        );
        cursor = next;
      }
      return buckets;
    }

    final buckets = <TimeBucket>[];
    for (var i = 0; i < dayCount; i++) {
      final day = DateTime(startDay.year, startDay.month, startDay.day + i);
      final label = dayCount > 31
          ? DateFormat('d MMM').format(day)
          : DateFormat('d').format(day);
      buckets.add(
        TimeBucket(start: day, label: label, total: byDay[day] ?? 0),
      );
    }
    return buckets;
  }
}

class FolderMeta {
  const FolderMeta({required this.name, this.emoji});
  final String name;
  final String? emoji;
}

class _CategoryAcc {
  _CategoryAcc({required this.emoji});
  final String emoji;
  double total = 0;
  final List<InsightLine> lines = [];
}

class _FolderAcc {
  _FolderAcc({required this.folderId, required this.name, this.emoji});
  final int? folderId;
  final String name;
  final String? emoji;
  double total = 0;
  final Set<int> noteIds = <int>{};
}
