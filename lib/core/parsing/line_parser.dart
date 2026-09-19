import 'emoji_dictionary.dart';

/// The result of parsing a single raw text line.
class ParsedLine {
  const ParsedLine({
    required this.rawText,
    required this.displayText,
    this.emoji,
    this.amount,
  });

  /// The original un-modified line as typed by the user.
  final String rawText;

  /// The line with the numeric token removed and trimmed.
  /// This is what gets rendered as the text portion of the row.
  final String displayText;

  /// Matched emoji from the dictionary, or null if no keyword matched.
  final String? emoji;

  /// The parsed numeric value (supports negatives per spec), or null if none.
  final double? amount;

  bool get hasAmount => amount != null;
  bool get isEmpty => rawText.trim().isEmpty;
}

/// Parses a single line of note content.
///
/// Steps (matching spec §5):
/// 1. Extract the **last** numeric token via regex.
/// 2. Remove that token from the display text.
/// 3. Match keywords (whole-word, case-insensitive) against the dictionary;
///    first match wins.
ParsedLine parseLine(String rawText) {
  if (rawText.trim().isEmpty) {
    return ParsedLine(rawText: rawText, displayText: '');
  }

  // Step 1 & 2 — find last number, strip from display text
  // Pattern: optional leading minus, integer digits, optional up-to-2 decimals
  final numberPattern = RegExp(r'-?\d+(?:\.\d{1,2})?');
  final matches = numberPattern.allMatches(rawText);

  double? amount;
  String displayText = rawText;

  if (matches.isNotEmpty) {
    final lastMatch = matches.last;
    final numStr = lastMatch.group(0)!;
    final parsed = double.tryParse(numStr);
    if (parsed != null) {
      amount = parsed;
      // Remove the number and normalise any resulting double-spaces
      displayText =
          '${rawText.substring(0, lastMatch.start)}${rawText.substring(lastMatch.end)}'
              .replaceAll(RegExp(r'  +'), ' ')
              .trim();
    }
  }

  // Step 3 — keyword → emoji (whole-word, case-insensitive, first match wins)
  String? emoji;
  for (final entry in keywordToEmoji.entries) {
    final pattern = RegExp(
      '\\b${RegExp.escape(entry.key)}\\b',
      caseSensitive: false,
    );
    if (pattern.hasMatch(rawText)) {
      emoji = entry.value;
      break;
    }
  }

  return ParsedLine(
    rawText: rawText,
    displayText: displayText,
    emoji: emoji,
    amount: amount,
  );
}
