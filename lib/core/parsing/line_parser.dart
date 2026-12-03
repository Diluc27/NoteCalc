import 'emoji_dictionary.dart';
import 'line_emoji.dart';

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

  /// The line with the numeric token (and any currency symbol) removed and
  /// trimmed.
  /// This is what gets rendered as the text portion of the row.
  final String displayText;

  /// Matched emoji from the dictionary, or null if no keyword matched.
  final String? emoji;

  /// The parsed numeric value (supports negatives and suffixes per spec), or
  /// null if none.
  final double? amount;

  bool get hasAmount => amount != null;
  bool get isEmpty => rawText.trim().isEmpty;
}

// ── Currency symbols / codes recognised when attached to or near a number ─────
const _currencyPattern =
    r'(?:₹|\$|€|£|¥|Rs\.?|INR|USD|EUR|GBP|JPY)';

// ── Helpers ───────────────────────────────────────────────────────────────────

/// Whether a core numeric match at [start]..[end] inside [raw] should be ignored
/// (times, dates, 10-digit phone numbers).
bool _isIgnoredNumber(String raw, int start, int end, String numStr) {
  final digits = numStr.replaceAll(RegExp(r'[^0-9]'), '');
  // 10-digit phone numbers (and similar long identifiers).
  if (digits.length == 10) return true;

  final prev = start > 0 ? raw[start - 1] : '';
  final next = end < raw.length ? raw[end] : '';

  // Times like 10:30
  if (prev == ':' || next == ':') return true;

  // Dates like 12/05 or 12-05-2026
  if ((prev == '/' || prev == '-') &&
      start >= 2 &&
      RegExp(r'\d').hasMatch(raw[start - 2])) {
    return true;
  }
  if ((next == '/' || next == '-') &&
      end + 1 < raw.length &&
      RegExp(r'\d').hasMatch(raw[end + 1])) {
    return true;
  }
  return false;
}

/// Expands a core number span to include an adjacent currency symbol/code and
/// an attached suffix (k, L, lakh, ...). Returns the full span to remove from
/// the display text.
(int, int) _expandSpan(String raw, int coreStart, int coreEnd) {
  int start = coreStart;
  int end = coreEnd;

  // Currency before the number.
  final before = raw.substring(0, coreStart);
  final curBefore = RegExp(
    '(?:$_currencyPattern)\\s*\$',
    caseSensitive: false,
  ).firstMatch(before);
  if (curBefore != null) {
    start = curBefore.start;
  }

  // Suffix after the number: k / L / lakh (attached or one-space for lakh).
  final after1 = raw.substring(end);
  final suf = RegExp(
    r'^\s*(?:k|K|L|lakh|lakhs)(?![A-Za-z])',
    caseSensitive: false,
  ).firstMatch(after1);
  if (suf != null) {
    end = end + suf.end;
  }

  // Currency after the number (and after any suffix).
  final after2 = raw.substring(end);
  final curAfter = RegExp(
    '^\\s*(?:$_currencyPattern)(?![A-Za-z])',
    caseSensitive: false,
  ).firstMatch(after2);
  if (curAfter != null) {
    end = end + curAfter.end;
  }

  return (start, end);
}

/// Normalises a raw numeric token (with commas) into a plain double string and
/// applies a suffix multiplier. Returns the parsed [double] and the suffix that
/// was consumed (for documentation/debugging).
double _parseNumberValue(String numStr, String suffix) {
  final cleaned = numStr.replaceAll(',', '');
  var value = double.tryParse(cleaned) ?? 0.0;
  final s = suffix.trim().toLowerCase();
  if (s == 'k') {
    value = value * 1000.0;
  } else if (s == 'l' || s == 'lakh' || s == 'lakhs') {
    value = value * 100000.0;
  }
  return value;
}

/// Detects the suffix immediately following a core number span.
String _detectSuffix(String raw, int coreEnd) {
  final after = raw.substring(coreEnd);
  final m = RegExp(
    r'^\s*(k|K|L|lakh|lakhs)(?![A-Za-z])',
    caseSensitive: false,
  ).firstMatch(after);
  if (m == null) return '';
  return m.group(1)!;
}

// ── Public API ────────────────────────────────────────────────────────────────

/// Parses a single line of note content.
///
/// Steps:
/// 1. Find the **last** valid numeric token (ignoring times, dates and
///    10-digit phone numbers), including optional currency symbols and
///    suffixes (k, L, lakh).
/// 2. Remove that whole amount expression from the display text.
/// 3. Match keywords (whole-word, case-insensitive, first match wins) against
///    the built-in dictionary overridden by [customEmoji] entries. Simple
///    plurals (trailing "s"/"es") are matched.
ParsedLine parseLine(
  String rawText, {
  Map<String, String>? customEmoji,
  Map<String, String>? customEmojis,
  Map<String, String>? emojiOverrides,
  Map<String, String>? overrides,
  Map<String, String>? custom,
  Map<String, String>? customEmojiOverrides,
}) {
  if (rawText.trim().isEmpty) {
    return ParsedLine(rawText: rawText, displayText: '');
  }

  final resolvedCustom = customEmoji ??
      customEmojis ??
      emojiOverrides ??
      overrides ??
      custom ??
      customEmojiOverrides;

  // A leading emoji is an explicit per-line override (Phase 8). It is kept in
  // the line text, so there is no schema/state to migrate, and it takes
  // priority over both custom and built-in keyword matches.
  final (leadingOverride, body) = splitLeadingEmoji(rawText);

  // Step 1 — find all core numeric matches (unsigned), filter ignored ones,
  // pick last. The optional leading minus is handled separately so that date
  // separators such as the hyphen in 12-05-2026 are not mistaken for negatives.
  final coreRegex = RegExp(r'\d[\d,]*(?:\.\d+)?');
  final coreMatches = coreRegex.allMatches(body).toList();

  int? chosenStart;
  int? chosenEnd;
  String? chosenNum;
  for (final m in coreMatches) {
    final numStr = m.group(0)!;
    if (_isIgnoredNumber(body, m.start, m.end, numStr)) continue;
    chosenStart = m.start;
    chosenEnd = m.end;
    chosenNum = numStr;
  }

  double? amount;
  String displayText = body;

  if (chosenStart != null && chosenEnd != null && chosenNum != null) {
    final suffix = _detectSuffix(body, chosenEnd);
    var value = _parseNumberValue(chosenNum, suffix);

    final (expandedStart0, expandedEnd) =
        _expandSpan(body, chosenStart, chosenEnd);

    // Negative sign: a '-' immediately before the (expanded) amount expression,
    // not itself part of another minus (handles '--100' as positive).
    int expandedStart = expandedStart0;
    if (expandedStart > 0 && body[expandedStart - 1] == '-') {
      final prev2 = expandedStart >= 2 ? body[expandedStart - 2] : '';
      if (prev2 != '-' && !RegExp(r'\d').hasMatch(prev2)) {
        value = -value;
        expandedStart = expandedStart - 1;
      }
    }

    amount = value;
    displayText = '${body.substring(0, expandedStart)}${body.substring(expandedEnd)}'
        .replaceAll(RegExp(r' {2,}'), ' ')
        .trim();
  }

  // Step 2 — keyword → emoji (custom overrides take priority).
  String? emoji = leadingOverride;
  final entries = <MapEntry<String, String>>[];
  if (resolvedCustom != null) {
    for (final e in resolvedCustom.entries) {
      entries.add(e);
    }
  }
  for (final e in keywordToEmoji.entries) {
    if (resolvedCustom != null && resolvedCustom.containsKey(e.key)) continue;
    entries.add(e);
  }

  if (emoji == null) {
    for (final entry in entries) {
      final key = entry.key.trim();
      if (key.isEmpty) continue;
      final base = RegExp.escape(key);
      final patternStr =
          key.endsWith('s') || key.endsWith('S') ? base : '$base(?:es|s)?';
      final pattern = RegExp('\\b$patternStr\\b', caseSensitive: false);
      if (pattern.hasMatch(body)) {
        emoji = entry.value;
        break;
      }
    }
  }

  return ParsedLine(
    rawText: rawText,
    displayText: displayText,
    emoji: emoji,
    amount: amount,
  );
}
