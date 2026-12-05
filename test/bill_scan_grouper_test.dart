import 'package:flutter_test/flutter_test.dart';
import 'package:notecalc/features/ocr/domain/bill_line_grouper.dart';
import 'package:notecalc/features/ocr/domain/bill_scan_result.dart';

void main() {
  group('BillLineGrouper', () {
    const grouper = BillLineGrouper();

    test('groups items into rows by vertical position and sorts left to right', () {
      final items = <OcrTextItem>[
        // Row 2 (lower on page) - intentionally out of order
        const OcrTextItem(text: '20.00', left: 200, top: 52, right: 260, bottom: 70),
        const OcrTextItem(text: 'Tea', left: 10, top: 50, right: 40, bottom: 68),
        // Row 1
        const OcrTextItem(text: 'Coffee', left: 10, top: 10, right: 60, bottom: 28),
        const OcrTextItem(text: '120.00', left: 200, top: 12, right: 260, bottom: 30),
        // Row 3
        const OcrTextItem(text: 'Water', left: 10, top: 90, right: 55, bottom: 108),
        const OcrTextItem(text: '15', left: 220, top: 92, right: 250, bottom: 110),
      ];

      final rows = grouper.groupIntoRows(items);

      expect(rows, hasLength(3));
      expect(rows[0].map((e) => e.text).toList(), ['Coffee', '120.00']);
      expect(rows[1].map((e) => e.text).toList(), ['Tea', '20.00']);
      expect(rows[2].map((e) => e.text).toList(), ['Water', '15']);
    });

    test('merges items on the same visual row even with slight vertical drift', () {
      final items = <OcrTextItem>[
        const OcrTextItem(text: 'Burger', left: 10, top: 100, right: 70, bottom: 120),
        const OcrTextItem(text: '150', left: 210, top: 103, right: 245, bottom: 121),
        const OcrTextItem(text: 'Fries', left: 10, top: 140, right: 60, bottom: 160),
        const OcrTextItem(text: '80', left: 220, top: 139, right: 245, bottom: 159),
      ];

      final rows = grouper.groupIntoRows(items);

      expect(rows, hasLength(2));
      expect(rows[0].map((e) => e.text).join(' '), 'Burger 150');
      expect(rows[1].map((e) => e.text).join(' '), 'Fries 80');
    });

    test('builds candidates with rightmost amount and normal lines suggested', () {
      final items = <OcrTextItem>[
        const OcrTextItem(text: 'Masala Dosa', left: 10, top: 10, right: 120, bottom: 30),
        const OcrTextItem(text: '₹180', left: 220, top: 10, right: 270, bottom: 30),
        const OcrTextItem(text: 'Coffee', left: 10, top: 50, right: 70, bottom: 70),
        const OcrTextItem(text: '60', left: 230, top: 50, right: 260, bottom: 70),
      ];

      final candidates = grouper.buildCandidates(items);

      expect(candidates, hasLength(2));
      expect(candidates[0].text, 'Masala Dosa ₹180');
      expect(candidates[0].amount, 180);
      expect(candidates[0].suggested, isTrue);
      expect(candidates[0].reason, BillLineSuggestionReason.normal);

      expect(candidates[1].text, 'Coffee 60');
      expect(candidates[1].amount, 60);
      expect(candidates[1].suggested, isTrue);
    });

    test('ignores likely subtotal, tax and total rows by default', () {
      final items = <OcrTextItem>[
        const OcrTextItem(text: 'Paneer', left: 10, top: 10, right: 70, bottom: 30),
        const OcrTextItem(text: '250', left: 220, top: 10, right: 260, bottom: 30),
        const OcrTextItem(text: 'Subtotal', left: 10, top: 50, right: 90, bottom: 70),
        const OcrTextItem(text: '250', left: 220, top: 50, right: 260, bottom: 70),
        const OcrTextItem(text: 'GST', left: 10, top: 90, right: 50, bottom: 110),
        const OcrTextItem(text: '12.50', left: 210, top: 90, right: 260, bottom: 110),
        const OcrTextItem(text: 'Grand Total', left: 10, top: 130, right: 120, bottom: 150),
        const OcrTextItem(text: '262.50', left: 200, top: 130, right: 260, bottom: 150),
      ];

      final candidates = grouper.buildCandidates(items);

      expect(candidates, hasLength(4));
      expect(candidates[0].suggested, isTrue);
      expect(candidates[0].reason, BillLineSuggestionReason.normal);

      expect(candidates[1].suggested, isFalse);
      expect(candidates[1].reason, BillLineSuggestionReason.likelySubtotal);

      expect(candidates[2].suggested, isFalse);
      expect(candidates[2].reason, BillLineSuggestionReason.likelyTax);

      expect(candidates[3].suggested, isFalse);
      expect(candidates[3].reason, BillLineSuggestionReason.likelyTotal);
    });

    test('marks rows without amounts as not suggested', () {
      final items = <OcrTextItem>[
        const OcrTextItem(text: 'HOTEL RECEIPT', left: 10, top: 10, right: 160, bottom: 30),
        const OcrTextItem(text: 'Date:', left: 10, top: 50, right: 60, bottom: 70),
        const OcrTextItem(text: '12/05/2026', left: 80, top: 50, right: 170, bottom: 70),
        const OcrTextItem(text: 'Sandwich', left: 10, top: 90, right: 90, bottom: 110),
        const OcrTextItem(text: '75', left: 230, top: 90, right: 260, bottom: 110),
      ];

      final candidates = grouper.buildCandidates(items);

      final header = candidates.firstWhere((c) => c.text.contains('HOTEL RECEIPT'));
      expect(header.suggested, isFalse);
      expect(header.reason, BillLineSuggestionReason.noAmount);

      final dateRow = candidates.firstWhere((c) => c.text.contains('Date'));
      // Date contains slashes but no valid amount (parser ignores dates) so no amount.
      expect(dateRow.amount, isNull);
      expect(dateRow.suggested, isFalse);

      final sandwich = candidates.firstWhere((c) => c.text.contains('Sandwich'));
      expect(sandwich.suggested, isTrue);
      expect(sandwich.amount, 75);
    });

    test('treats common total labels and charges as not suggested', () {
      final candidates = grouper.buildCandidates(const [
        OcrTextItem(text: 'Service charge 20', left: 10, top: 10, right: 200, bottom: 30),
        OcrTextItem(text: 'Discount -50', left: 10, top: 50, right: 200, bottom: 70),
        OcrTextItem(text: 'Amount due 500', left: 10, top: 90, right: 200, bottom: 110),
        OcrTextItem(text: 'Round off 0.50', left: 10, top: 130, right: 200, bottom: 150),
        OcrTextItem(text: 'Biryani 450', left: 10, top: 170, right: 200, bottom: 190),
      ]);

      expect(candidates[0].suggested, isFalse);
      expect(candidates[0].reason, BillLineSuggestionReason.likelyTax);
      expect(candidates[1].suggested, isFalse);
      expect(candidates[2].suggested, isFalse);
      expect(candidates[2].reason, BillLineSuggestionReason.likelyTotal);
      expect(candidates[3].suggested, isFalse);
      expect(candidates[4].suggested, isTrue);
    });
  });
}
