import 'package:flutter_test/flutter_test.dart';
import 'package:notecalc/data/db/daos/notes_dao.dart';
import 'package:notecalc/features/insights/data/insights_aggregator.dart';
import 'package:notecalc/features/insights/data/insights_models.dart';
import 'package:notecalc/features/insights/data/insights_repository.dart';

void main() {
  group('InsightsAggregator', () {
    const aggregator = InsightsAggregator();
    final rangeStart = DateTime(2026, 4, 1);
    final rangeEnd = DateTime(2026, 5, 1); // exclusive

    InsightNoteRow row({
      int id = 1,
      String title = 'Note',
      required String content,
      DateTime? createdAt,
      int? folderId,
    }) {
      return InsightNoteRow(
        id: id,
        title: title,
        content: content,
        createdAt: createdAt ?? DateTime(2026, 4, 10),
        folderId: folderId,
      );
    }

    test('groups positive spending by emoji category by default', () {
      final data = aggregator.aggregate(
        rows: [
          row(content: 'coffee 100\ntea 50'),
          row(id: 2, content: 'coffee 200\nrefund -30'),
        ],
        includeNegatives: false,
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
        folderMeta: const {null: FolderMeta(name: 'Unfiled')},
      );

      // coffee has a built-in emoji in the dictionary; we assert by total.
      final coffee = data.categories.firstWhere((c) => c.total == 300);
      expect(coffee.lineCount, 2);
      expect(coffee.emoji, isNotEmpty);

      // Negative was excluded by default.
      expect(data.grandTotal, 350);
      expect(data.lineCount, 3);
    });

    test('includes negative amounts when toggle is on', () {
      final data = aggregator.aggregate(
        rows: [
          row(content: 'coffee 100\nrefund -30'),
        ],
        includeNegatives: true,
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
        folderMeta: const {null: FolderMeta(name: 'Unfiled')},
      );

      expect(data.grandTotal, 70);
      expect(data.lineCount, 2);
    });

    test('uses Other category for lines with no emoji match', () {
      final data = aggregator.aggregate(
        rows: [
          row(content: 'zzzzzz 120'),
        ],
        includeNegatives: false,
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
        folderMeta: const {null: FolderMeta(name: 'Unfiled')},
      );

      expect(data.categories, hasLength(1));
      expect(data.categories.single.emoji, InsightsAggregator.otherEmoji);
      expect(data.categories.single.label, InsightsAggregator.otherLabel);
      expect(data.categories.single.total, 120);
    });

    test('respects custom emoji mappings', () {
      final data = aggregator.aggregate(
        rows: [
          row(content: 'mystery 75'),
        ],
        includeNegatives: false,
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
        folderMeta: const {null: FolderMeta(name: 'Unfiled')},
        customEmoji: const {'mystery': '🧩'},
      );

      expect(data.categories.single.emoji, '🧩');
      expect(data.categories.single.total, 75);
    });

    test('builds daily time buckets and sums by note creation day', () {
      final data = aggregator.aggregate(
        rows: [
          row(content: 'coffee 100', createdAt: DateTime(2026, 4, 1)),
          row(id: 2, content: 'coffee 50', createdAt: DateTime(2026, 4, 1)),
          row(id: 3, content: 'tea 30', createdAt: DateTime(2026, 4, 3)),
        ],
        includeNegatives: false,
        rangeStart: rangeStart,
        rangeEnd: DateTime(2026, 4, 4),
        folderMeta: const {null: FolderMeta(name: 'Unfiled')},
      );

      expect(data.timeBuckets, hasLength(3));
      expect(data.timeBuckets[0].total, 150);
      expect(data.timeBuckets[1].total, 0);
      expect(data.timeBuckets[2].total, 30);
    });

    test('excludes notes outside the selected range', () {
      final data = aggregator.aggregate(
        rows: [
          row(content: 'coffee 100', createdAt: DateTime(2026, 3, 31)),
          row(id: 2, content: 'coffee 200', createdAt: DateTime(2026, 4, 1)),
          row(id: 3, content: 'coffee 300', createdAt: DateTime(2026, 5, 1)),
        ],
        includeNegatives: false,
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
        folderMeta: const {null: FolderMeta(name: 'Unfiled')},
      );

      expect(data.grandTotal, 200);
      expect(data.lineCount, 1);
    });

    test('compares folders and keeps unfiled separate', () {
      final data = aggregator.aggregate(
        rows: [
          row(content: 'coffee 100', folderId: 1),
          row(id: 2, content: 'tea 40', folderId: 1),
          row(id: 3, content: 'taxi 60', folderId: null),
        ],
        includeNegatives: false,
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
        folderMeta: const {
          1: FolderMeta(name: 'Work', emoji: '💼'),
          null: FolderMeta(name: 'Unfiled'),
        },
      );

      expect(data.folderTotals, hasLength(2));
      expect(data.folderTotals.first.name, 'Work');
      expect(data.folderTotals.first.total, 140);
      expect(data.folderTotals.first.noteCount, 2);
      final unfiled =
          data.folderTotals.firstWhere((f) => f.folderId == null);
      expect(unfiled.total, 60);
      expect(unfiled.noteCount, 1);
    });

    test('ignores lines without amounts and zero amounts', () {
      final data = aggregator.aggregate(
        rows: [
          row(content: 'just text\ncoffee 0\ncoffee 25'),
        ],
        includeNegatives: false,
        rangeStart: rangeStart,
        rangeEnd: rangeEnd,
        folderMeta: const {null: FolderMeta(name: 'Unfiled')},
      );

      expect(data.lineCount, 1);
      expect(data.grandTotal, 25);
    });
  });

  group('InsightsRepository.rangeFor', () {
    test('week range is last 7 days including today', () {
      final range = InsightsRepository.rangeFor(
        const InsightsFilter(preset: InsightsRangePreset.week),
        DateTime(2026, 4, 10, 15, 30),
      );

      expect(range.start, DateTime(2026, 4, 4));
      expect(range.end, DateTime(2026, 4, 11));
    });

    test('month range covers the calendar month', () {
      final range = InsightsRepository.rangeFor(
        const InsightsFilter(preset: InsightsRangePreset.month),
        DateTime(2026, 4, 10),
      );

      expect(range.start, DateTime(2026, 4, 1));
      expect(range.end, DateTime(2026, 5, 1));
    });

    test('custom range is inclusive of end day via exclusive upper bound', () {
      final range = InsightsRepository.rangeFor(
        InsightsFilter(
          preset: InsightsRangePreset.custom,
          customFrom: DateTime(2026, 3, 20),
          customTo: DateTime(2026, 3, 22),
        ),
        DateTime(2026, 4, 10),
      );

      expect(range.start, DateTime(2026, 3, 20));
      expect(range.end, DateTime(2026, 3, 23));
    });
  });
}
