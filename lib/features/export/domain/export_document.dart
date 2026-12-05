import 'package:intl/intl.dart';

import '../../../core/format/amount_formatter.dart';
import '../../../core/parsing/note_parser.dart';
import '../../../data/db/app_database.dart';

/// Divider used in the shared plain-text export.
const String kExportDivider = '--------------------';

/// A note flattened into the rows every export format renders.
///
/// Building this once keeps the text, CSV, PDF and image exports consistent:
/// the same parsed lines, the same total and the same display order.
class ExportDocument {
  const ExportDocument({
    required this.title,
    required this.date,
    required this.lines,
    required this.total,
  });

  final String title;
  final DateTime date;
  final List<ExportLine> lines;
  final double total;
}

class ExportLine {
  const ExportLine({
    required this.number,
    required this.text,
    this.emoji,
    this.amount,
  });

  /// 1-based line number in the note's original content.
  final int number;
  final String? emoji;
  final String text;
  final double? amount;
}

/// Parses [note] into an [ExportDocument].
///
/// Empty lines are omitted from exports; [ExportLine.number] still points at
/// the original line so CSV consumers can map rows back to the note.
ExportDocument buildExportDocument(
  Note note, {
  Map<String, String> customEmoji = const {},
}) {
  final parsed = parseNote(note.content, customEmoji: customEmoji);
  final lines = <ExportLine>[];

  for (var i = 0; i < parsed.lines.length; i++) {
    final line = parsed.lines[i];
    if (line.isEmpty) continue;
    lines.add(
      ExportLine(
        number: i + 1,
        emoji: line.emoji,
        text: line.displayText,
        amount: line.amount,
      ),
    );
  }

  final title = note.title.trim();
  return ExportDocument(
    title: title.isEmpty ? 'Untitled' : title,
    date: note.updatedAt,
    lines: lines,
    total: parsed.total,
  );
}

/// `emoji text  amount` per line, a divider, then the total.
///
/// Amounts use the user's currency symbol and number grouping so a shared
/// note reads exactly like the editor.
String buildShareText(
  ExportDocument document, {
  String currencySymbol = r'$',
  NumberGrouping numberGrouping = NumberGrouping.international,
}) {
  final buffer = StringBuffer()
    ..writeln(document.title)
    ..writeln(formatExportDate(document.date))
    ..writeln();

  for (final line in document.lines) {
    final label = [
      if (line.emoji != null) line.emoji!,
      line.text,
    ].where((part) => part.isNotEmpty).join(' ');
    final amount = line.amount == null
        ? ''
        : formatAmount(
            line.amount!,
            currencySymbol: currencySymbol,
            numberGrouping: numberGrouping,
          );
    buffer.writeln(amount.isEmpty ? label : '$label  $amount');
  }

  buffer
    ..writeln(kExportDivider)
    ..write(
      'Total: ${formatAmount(
        document.total,
        currencySymbol: currencySymbol,
        numberGrouping: numberGrouping,
      )}',
    );
  return buffer.toString();
}

/// CSV with the columns `line_number,emoji,text,amount` plus a total row.
///
/// The amount column is plain decimal text (no symbol or grouping) so the file
/// stays machine-readable; the display-formatted amounts are what the text,
/// PDF and image exports use.
String buildCsv(ExportDocument document) {
  final rows = <List<String>>[
    const ['line_number', 'emoji', 'text', 'amount'],
    for (final line in document.lines)
      [
        line.number.toString(),
        line.emoji ?? '',
        line.text,
        line.amount == null ? '' : line.amount!.toStringAsFixed(2),
      ],
    ['total', '', '', document.total.toStringAsFixed(2)],
  ];
  return rows
      .map((row) => row.map(_escapeCsvField).join(','))
      .join('\r\n');
}

String _escapeCsvField(String value) {
  if (value.contains(',') ||
      value.contains('"') ||
      value.contains('\n') ||
      value.contains('\r')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}

/// A human-readable date used by every export.
String formatExportDate(DateTime date) => DateFormat('d MMM yyyy').format(date);

/// A filesystem-safe base name for an exported note.
String exportFileBaseName(String title) {
  final cleaned = title
      .trim()
      .replaceAll(RegExp(r'[<>:"/\\|?*\x00-\x1F]'), '')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
  if (cleaned.isEmpty) return 'notecalc-note';
  return cleaned.length > 60 ? cleaned.substring(0, 60).trim() : cleaned;
}
