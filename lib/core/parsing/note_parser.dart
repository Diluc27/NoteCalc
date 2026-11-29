import 'line_parser.dart';

export 'line_parser.dart' show ParsedLine, parseLine;

/// The result of parsing an entire note's content string.
class ParsedNote {
  const ParsedNote({required this.lines, required this.total});

  /// One [ParsedLine] per newline-separated line in the content.
  final List<ParsedLine> lines;

  /// Sum of all [ParsedLine.amount] values.
  ///
  /// Money correctness: amounts are never summed as doubles. Each amount is
  /// converted to an exact decimal string and summed using integer scaled
  /// arithmetic, so 0.1 + 0.2 totals exactly 0.30.
  final double total;
}

/// Parses a full note content string into a [ParsedNote].
///
/// Empty lines contribute 0 to the total (spec addendum §4).
ParsedNote parseNote(
  String content, {
  Map<String, String>? customEmoji,
  Map<String, String>? customEmojis,
  Map<String, String>? emojiOverrides,
  Map<String, String>? overrides,
  Map<String, String>? custom,
  Map<String, String>? customEmojiOverrides,
}) {
  final rawLines = content.split('\n');
  final parsedLines = rawLines
      .map((l) => parseLine(
            l,
            customEmoji: customEmoji,
            customEmojis: customEmojis,
            emojiOverrides: emojiOverrides,
            overrides: overrides,
            custom: custom,
            customEmojiOverrides: customEmojiOverrides,
          ))
      .toList();

  // Money-correct summation via exact decimal arithmetic.
  final total = _sumDecimals(
    parsedLines.map((line) => line.amount).whereType<double>(),
  );
  return ParsedNote(lines: parsedLines, total: total);
}

/// Sums [values] exactly using integer scaled (BigInt) arithmetic.
double _sumDecimals(Iterable<double> values) {
  BigInt totalScaled = BigInt.zero;
  int maxScale = 0;
  final entries = <(BigInt, int)>[];

  for (final v in values) {
    if (v.isNaN || v.isInfinite) continue;
    final s = v.toString();
    final neg = s.startsWith('-');
    var body = neg ? s.substring(1) : s;
    if (body.startsWith('+')) body = body.substring(1);

    int exponent = 0;
    if (body.contains('e') || body.contains('E')) {
      final parts = body.split(RegExp(r'[eE]'));
      body = parts[0];
      exponent = int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0;
    }

    String intPart = body;
    String fracPart = '';
    if (body.contains('.')) {
      final dot = body.split('.');
      intPart = dot[0].isEmpty ? '0' : dot[0];
      fracPart = dot.length > 1 ? dot[1] : '';
    }
    if (intPart.isEmpty) intPart = '0';

    BigInt mantissa;
    try {
      mantissa = BigInt.parse(intPart + fracPart);
    } catch (_) {
      continue;
    }
    int scale = fracPart.length - exponent;
    if (scale < 0) {
      mantissa = mantissa * BigInt.from(10).pow(-scale);
      scale = 0;
    }
    if (neg) mantissa = -mantissa;

    entries.add((mantissa, scale));
    if (scale > maxScale) maxScale = scale;
  }

  for (final (m, sc) in entries) {
    final factor = maxScale - sc;
    if (factor > 0) {
      totalScaled += m * BigInt.from(10).pow(factor);
    } else {
      totalScaled += m;
    }
  }

  // Convert back to double via a decimal string to preserve exactness.
  final neg = totalScaled.isNegative;
  BigInt absScaled = totalScaled.abs();
  String out = absScaled.toString();
  if (maxScale > 0) {
    if (out.length <= maxScale) {
      out = out.padLeft(maxScale + 1, '0');
    }
    final idx = out.length - maxScale;
    out = '${out.substring(0, idx)}.${out.substring(idx)}';
  }
  if (neg) out = '-$out';
  return double.tryParse(out) ?? 0.0;
}
