import 'package:flutter/foundation.dart';

/// Time window for insights. [custom] uses [customFrom]/[customTo].
enum InsightsRangePreset { week, month, custom }

@immutable
class InsightsFilter {
  const InsightsFilter({
    this.preset = InsightsRangePreset.month,
    this.customFrom,
    this.customTo,
    this.includeNegatives = false,
  });

  final InsightsRangePreset preset;
  final DateTime? customFrom;
  final DateTime? customTo;

  /// When false (default), only positive line amounts count as spending.
  final bool includeNegatives;

  InsightsFilter copyWith({
    InsightsRangePreset? preset,
    DateTime? customFrom,
    DateTime? customTo,
    bool? includeNegatives,
  }) {
    return InsightsFilter(
      preset: preset ?? this.preset,
      customFrom: customFrom ?? this.customFrom,
      customTo: customTo ?? this.customTo,
      includeNegatives: includeNegatives ?? this.includeNegatives,
    );
  }
}

@immutable
class InsightLine {
  const InsightLine({
    required this.noteId,
    required this.noteTitle,
    required this.text,
    required this.emoji,
    required this.amount,
    required this.createdAt,
    required this.folderId,
  });

  final int noteId;
  final String noteTitle;
  final String text;
  final String emoji;
  final double amount;
  final DateTime createdAt;
  final int? folderId;
}

@immutable
class CategoryTotal {
  const CategoryTotal({
    required this.emoji,
    required this.label,
    required this.total,
    required this.lineCount,
    required this.lines,
  });

  final String emoji;
  final String label;
  final double total;
  final int lineCount;
  final List<InsightLine> lines;
}

@immutable
class TimeBucket {
  const TimeBucket({
    required this.start,
    required this.label,
    required this.total,
  });

  final DateTime start;
  final String label;
  final double total;
}

@immutable
class FolderTotal {
  const FolderTotal({
    required this.folderId,
    required this.name,
    required this.emoji,
    required this.total,
    required this.noteCount,
  });

  /// Null means "Unfiled".
  final int? folderId;
  final String name;
  final String? emoji;
  final double total;
  final int noteCount;
}

@immutable
class InsightsData {
  const InsightsData({
    required this.categories,
    required this.timeBuckets,
    required this.folderTotals,
    required this.grandTotal,
    required this.lineCount,
  });

  final List<CategoryTotal> categories;
  final List<TimeBucket> timeBuckets;
  final List<FolderTotal> folderTotals;
  final double grandTotal;
  final int lineCount;

  static const empty = InsightsData(
    categories: [],
    timeBuckets: [],
    folderTotals: [],
    grandTotal: 0,
    lineCount: 0,
  );
}
