import 'line_parser.dart';

export 'line_parser.dart' show ParsedLine, parseLine;

/// The result of parsing an entire note's content string.
class ParsedNote {
  const ParsedNote({required this.lines, required this.total});

  /// One [ParsedLine] per newline-separated line in the content.
  final List<ParsedLine> lines;

  /// Sum of all [ParsedLine.amount] values.
  /// Negative amounts subtract (per spec addendum §4 — "leading - subtracts").
  final double total;
}

/// Parses a full note content string into a [ParsedNote].
///
/// Empty lines contribute 0 to the total (spec addendum §4).
ParsedNote parseNote(String content) {
  final rawLines = content.split('\n');
  final parsedLines = rawLines.map(parseLine).toList();
  final total = parsedLines.fold<double>(
    0.0,
    (sum, line) => sum + (line.amount ?? 0.0),
  );
  return ParsedNote(lines: parsedLines, total: total);
}
