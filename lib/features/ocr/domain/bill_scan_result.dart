import 'dart:ui';

/// A single OCR-recognized text fragment with its bounding box.
/// This is a small DTO so row-grouping logic can be tested without ML Kit.
class OcrTextItem {
  const OcrTextItem({
    required this.text,
    required this.left,
    required this.top,
    required this.right,
    required this.bottom,
  });

  factory OcrTextItem.fromRect(String text, Rect rect) {
    return OcrTextItem(
      text: text,
      left: rect.left,
      top: rect.top,
      right: rect.right,
      bottom: rect.bottom,
    );
  }

  final String text;
  final double left;
  final double top;
  final double right;
  final double bottom;

  double get height => (bottom - top).clamp(0, double.infinity);
  double get verticalCenter => (top + bottom) / 2;
}

/// A candidate note line produced from scanned bill text.
class BillCandidateLine {
  BillCandidateLine({
    required this.text,
    required this.amount,
    required this.suggested,
    required this.reason,
  });

  /// Editable line text (kept as the note-line content).
  String text;

  /// Parsed amount, if any.
  final double? amount;

  /// Whether this line should be included by default.
  bool suggested;

  /// Why the line was/wasn't suggested (for UI hint).
  final BillLineSuggestionReason reason;
}

enum BillLineSuggestionReason {
  normal,
  likelyTotal,
  likelySubtotal,
  likelyTax,
  noAmount,
  empty,
}
