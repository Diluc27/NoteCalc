import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../core/format/amount_formatter.dart';
import '../domain/export_document.dart';

const String _interRegular = 'assets/fonts/Inter-Regular.ttf';
const String _interSemiBold = 'assets/fonts/Inter-SemiBold.ttf';
const String _notoEmoji = 'assets/fonts/NotoEmoji-Regular.ttf';

/// Builds a one-note PDF with the app's Inter font and a monochrome emoji font.
///
/// The `pdf` package cannot embed colour emoji fonts, so [NotoEmoji] provides
/// single-colour glyphs. If the font has no glyph for an emoji sequence, the
/// cell falls back to the first word of the line instead of drawing tofu.
Future<Uint8List> buildNotePdf(
  ExportDocument document, {
  String currencySymbol = r'$',
  NumberGrouping numberGrouping = NumberGrouping.international,
}) async {
  final regularData = await rootBundle.load(_interRegular);
  final semiboldData = await rootBundle.load(_interSemiBold);
  final emojiData = await rootBundle.load(_notoEmoji);

  final regular = pw.Font.ttf(regularData);
  final semibold = pw.Font.ttf(semiboldData);
  final emojiFont = pw.Font.ttf(emojiData);
  final emojiGlyphs = TtfParser(emojiData).charToGlyphIndexMap;

  final pdf = pw.Document(
    title: document.title,
    author: 'NoteCalc',
    creator: 'NoteCalc',
  );

  final rows = <List<dynamic>>[
    for (final line in document.lines)
      [
        line.number.toString(),
        _emojiCell(line, emojiFont, emojiGlyphs),
        line.text,
        line.amount == null
            ? ''
            : formatAmount(
                line.amount!,
                currencySymbol: currencySymbol,
                numberGrouping: numberGrouping,
              ),
      ],
  ];

  pdf.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.fromLTRB(36, 36, 36, 44),
      theme: pw.ThemeData.withFont(
        base: regular,
        bold: semibold,
        italic: regular,
        boldItalic: semibold,
      ),
      footer: (context) => pw.Align(
        alignment: pw.Alignment.centerRight,
        child: pw.Text(
          'NoteCalc  ·  page ${context.pageNumber} of ${context.pagesCount}',
          style: pw.TextStyle(
            font: regular,
            fontSize: 8,
            color: PdfColors.grey600,
          ),
        ),
      ),
      build: (context) => [
        pw.Text(
          document.title,
          style: pw.TextStyle(font: semibold, fontSize: 22),
        ),
        pw.SizedBox(height: 4),
        pw.Text(
          formatExportDate(document.date),
          style: pw.TextStyle(
            font: regular,
            fontSize: 10,
            color: PdfColors.grey700,
          ),
        ),
        pw.SizedBox(height: 18),
        pw.TableHelper.fromTextArray(
          headers: const ['#', 'Emoji', 'Text', 'Amount'],
          data: rows,
          headerStyle: pw.TextStyle(
            font: semibold,
            fontSize: 9,
            color: PdfColors.white,
          ),
          headerDecoration: const pw.BoxDecoration(color: PdfColors.grey800),
          cellStyle: pw.TextStyle(font: regular, fontSize: 9),
          cellAlignment: pw.Alignment.centerLeft,
          cellAlignments: const {
            0: pw.Alignment.center,
            3: pw.Alignment.centerRight,
          },
          headerAlignments: const {
            0: pw.Alignment.center,
            3: pw.Alignment.centerRight,
          },
          columnWidths: const {
            0: pw.FixedColumnWidth(26),
            1: pw.FixedColumnWidth(42),
            2: pw.FlexColumnWidth(),
            3: pw.FixedColumnWidth(88),
          },
          border: pw.TableBorder(
            horizontalInside: const pw.BorderSide(
              color: PdfColors.grey300,
              width: 0.4,
            ),
            bottom: const pw.BorderSide(
              color: PdfColors.grey400,
              width: 0.4,
            ),
          ),
          oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey50),
          cellPadding: const pw.EdgeInsets.symmetric(
            horizontal: 6,
            vertical: 5,
          ),
        ),
        pw.SizedBox(height: 14),
        pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Total: ${formatAmount(
              document.total,
              currencySymbol: currencySymbol,
              numberGrouping: numberGrouping,
            )}',
            style: pw.TextStyle(font: semibold, fontSize: 14),
          ),
        ),
      ],
    ),
  );

  return pdf.save();
}

pw.Widget _emojiCell(
  ExportLine line,
  pw.Font emojiFont,
  Map<int, int> emojiGlyphs,
) {
  final emoji = line.emoji;
  if (emoji != null && _hasEveryGlyph(emoji, emojiGlyphs)) {
    return pw.Text(
      emoji,
      style: pw.TextStyle(font: emojiFont, fontSize: 10),
    );
  }

  // The monochrome font is intentionally limited. Rather than rendering a
  // tofu box, show the first word of the line (the user's keyword).
  final keyword = line.text.trim().split(RegExp(r'\s+')).first;
  return pw.Text(
    keyword,
    style: pw.TextStyle(fontSize: 7, color: PdfColors.grey600),
  );
}

bool _hasEveryGlyph(String text, Map<int, int> glyphs) {
  for (final rune in text.runes) {
    // Formatting code points are not glyphs of their own.
    if (rune == 0xFE0F || rune == 0x200D || rune == 0x20E3) continue;
    if (!glyphs.containsKey(rune)) return false;
  }
  return true;
}
