import '../../../core/parsing/line_parser.dart';
import 'bill_scan_result.dart';

/// Groups OCR text items into visual rows by vertical position and turns each
/// row into a candidate note line.
class BillLineGrouper {
  const BillLineGrouper();

  /// Groups [items] into rows (top-to-bottom). Items whose vertical centers
  /// fall within the same horizontal band are considered the same row.
  List<List<OcrTextItem>> groupIntoRows(List<OcrTextItem> items) {
    if (items.isEmpty) return const [];

    final sorted = List<OcrTextItem>.from(items)
      ..sort((a, b) {
        final byTop = a.verticalCenter.compareTo(b.verticalCenter);
        if (byTop != 0) return byTop;
        return a.left.compareTo(b.left);
      });

    final rows = <List<OcrTextItem>>[];
    var current = <OcrTextItem>[sorted.first];
    var currentTop = sorted.first.top;
    var currentBottom = sorted.first.bottom;

    for (var i = 1; i < sorted.length; i++) {
      final item = sorted[i];
      final rowHeight = (currentBottom - currentTop).abs();
      final tolerance = rowHeight > 0 ? rowHeight * 0.55 : 12.0;
      final overlaps = item.top <= currentBottom - tolerance ||
          (item.verticalCenter >= currentTop &&
              item.verticalCenter <= currentBottom);
      final closeByCenter = (item.verticalCenter - ((currentTop + currentBottom) / 2)).abs() <=
          (tolerance.clamp(8.0, 40.0));

      if (overlaps || closeByCenter) {
        current.add(item);
        if (item.top < currentTop) currentTop = item.top;
        if (item.bottom > currentBottom) currentBottom = item.bottom;
      } else {
        rows.add(_sortRow(current));
        current = <OcrTextItem>[item];
        currentTop = item.top;
        currentBottom = item.bottom;
      }
    }
    rows.add(_sortRow(current));
    return rows;
  }

  List<OcrTextItem> _sortRow(List<OcrTextItem> row) {
    final sorted = List<OcrTextItem>.from(row)
      ..sort((a, b) => a.left.compareTo(b.left));
    return sorted;
  }

  /// Builds candidate lines from grouped rows.
  ///
  /// Each row becomes one candidate. The row text is joined left-to-right.
  /// The amount is the rightmost amount parsed from that row (Phase 4 parser).
  /// Rows that look like subtotal/tax/total are marked not suggested by default.
  List<BillCandidateLine> buildCandidates(List<OcrTextItem> items) {
    final rows = groupIntoRows(items);
    final candidates = <BillCandidateLine>[];

    for (final row in rows) {
      final joined = row
          .map((e) => e.text.trim())
          .where((t) => t.isNotEmpty)
          .join(' ')
          .trim();
      if (joined.isEmpty) continue;

      final parsed = parseLine(joined);
      final reason = _classify(joined, parsed.amount);
      final suggested = reason == BillLineSuggestionReason.normal;

      // Normalize the candidate text: keep a readable name + amount.
      // If parser found an amount, keep the original joined text (it is
      // editable) but ensure it contains the amount; otherwise keep as-is.
      final text = joined;

      candidates.add(
        BillCandidateLine(
          text: text,
          amount: parsed.amount,
          suggested: suggested,
          reason: reason,
        ),
      );
    }

    return candidates;
  }

  BillLineSuggestionReason _classify(String text, double? amount) {
    final lower = text.toLowerCase();
    final normalized = lower.replaceAll(RegExp(r'[^a-z0-9\s]'), ' ').trim();

    if (amount == null) {
      // No amount: usually noise/heading; don't suggest.
      return BillLineSuggestionReason.noAmount;
    }

    // Total-like rows (ignore by default).
    final isGrandTotal = _containsKeyword(normalized, const [
      'grand total',
      'net total',
      'amount due',
      'balance due',
      'total due',
      'to pay',
      'amount payable',
      'payable',
    ]) || _isStandaloneTotal(normalized);

    if (isGrandTotal) return BillLineSuggestionReason.likelyTotal;

    final isSubtotal = _containsKeyword(normalized, const [
      'subtotal',
      'sub total',
      'sub-total',
    ]);
    if (isSubtotal) return BillLineSuggestionReason.likelySubtotal;

    final isTax = _containsKeyword(normalized, const [
      'tax',
      'gst',
      'vat',
      'cgst',
      'sgst',
      'igst',
      'service charge',
      'surcharge',
      'discount',
      'round off',
      'rounding',
      'change',
      'cash',
      'card',
      'upi',
    ]);
    if (isTax) return BillLineSuggestionReason.likelyTax;

    return BillLineSuggestionReason.normal;
  }

  bool _isStandaloneTotal(String normalized) {
    // "total 123" / "total: 123" / "total amount 123" but not "total items 3"
    // which may not have amount anyway. We treat a row whose main label is
    // total as a total row.
    final words = normalized.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return false;
    if (words.first == 'total') return true;
    if (words.last == 'total') return true;
    // "bill total", "invoice total"
    if (words.length <= 3 && words.contains('total')) {
      // avoid "total items" / "total qty" style labels
      const nonMoney = {'items', 'item', 'qty', 'quantity', 'count', 'units', 'unit'};
      if (words.any(nonMoney.contains)) return false;
      return true;
    }
    return false;
  }

  bool _containsKeyword(String normalized, List<String> keywords) {
    for (final keyword in keywords) {
      final k = keyword.replaceAll(RegExp(r'[^a-z0-9\s]'), ' ').trim();
      if (k.isEmpty) continue;
      // word-boundary-ish match
      final pattern = RegExp('(^|\\s)${RegExp.escape(k)}(\\s|\$)');
      if (pattern.hasMatch(normalized)) return true;
      // also handle cases where keyword appears as whole normalized string
      if (normalized == k) return true;
    }
    return false;
  }
}
