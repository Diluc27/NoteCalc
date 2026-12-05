/// Parses spoken English number words into digit forms while preserving
/// surrounding text.
///
/// Examples:
/// - "coffee two hundred and fifty" -> "coffee 250"
/// - "one lakh twenty thousand" -> "120000"
/// - "two point five" -> "2.5"
/// - "5k" / "5 k" -> "5000"
///
/// Supports English words up to lakhs and millions, "point" decimals, and "k".
String parseSpokenNumbers(String input) {
  if (input.trim().isEmpty) return input;

  // Handle digit+k forms like "5k", "2.5k" (case-insensitive) as a token-level
  // pass before word parsing.
  final tokens = _tokenize(input);
  final out = <String>[];
  var i = 0;

  while (i < tokens.length) {
    final token = tokens[i];
    if (!_isNumberToken(token)) {
      out.add(token);
      i++;
      continue;
    }

    // Consume a run of number-related tokens.
    final start = i;
    while (i < tokens.length && _isNumberRunToken(tokens, i, start)) {
      i++;
    }
    // Avoid consuming a trailing "and" that belongs to prose (e.g. "one and two"?)
    // but keep "and" that was inside the numeric structure. Our run logic only
    // consumes "and" when followed by a number token, so trailing "and" won't be consumed.

    final run = tokens.sublist(start, i);
    final converted = _convertRun(run);
    if (converted == null) {
      out.addAll(run);
    } else {
      out.add(converted);
    }
  }

  return out.join(' ');
}

final Map<String, int> _ones = {
  'zero': 0,
  'one': 1,
  'two': 2,
  'three': 3,
  'four': 4,
  'five': 5,
  'six': 6,
  'seven': 7,
  'eight': 8,
  'nine': 9,
  'ten': 10,
  'eleven': 11,
  'twelve': 12,
  'thirteen': 13,
  'fourteen': 14,
  'fifteen': 15,
  'sixteen': 16,
  'seventeen': 17,
  'eighteen': 18,
  'nineteen': 19,
};

final Map<String, int> _tens = {
  'twenty': 20,
  'thirty': 30,
  'forty': 40,
  'fifty': 50,
  'sixty': 60,
  'seventy': 70,
  'eighty': 80,
  'ninety': 90,
};

final Map<String, int> _scales = {
  'hundred': 100,
  'thousand': 1000,
  'lakh': 100000,
  'lakhs': 100000,
  'lac': 100000,
  'lacs': 100000,
  'million': 1000000,
  'millions': 1000000,
};

bool _isWordNumber(String lower) =>
    _ones.containsKey(lower) || _tens.containsKey(lower) || _scales.containsKey(lower);

bool _isPoint(String lower) => lower == 'point';

bool _isK(String lower) => lower == 'k';

bool _isDigitToken(String token) {
  return RegExp(r'^\d+(\.\d+)?$').hasMatch(token);
}

bool _isDigitKToken(String lower) {
  return RegExp(r'^\d+(\.\d+)?k$').hasMatch(lower);
}

bool _isNumberToken(String token) {
  final lower = token.toLowerCase();
  return _isWordNumber(lower) ||
      _isPoint(lower) ||
      _isDigitToken(token) ||
      _isDigitKToken(lower) ||
      _isK(lower);
}

bool _isNumberRunToken(List<String> tokens, int index, int runStart) {
  final lower = tokens[index].toLowerCase();
  if (_isWordNumber(lower) ||
      _isPoint(lower) ||
      _isDigitToken(tokens[index]) ||
      _isDigitKToken(lower)) {
    return true;
  }
  if (_isK(lower)) {
    // "k" is part of the run only when it follows a number.
    return index > runStart;
  }
  if (lower == 'and') {
    // "and" is part of the run only when followed by a number token (not 'and').
    if (index + 1 >= tokens.length) return false;
    final next = tokens[index + 1].toLowerCase();
    return _isWordNumber(next) || _isPoint(next) || _isDigitToken(tokens[index + 1]) || _isDigitKToken(next);
  }
  return false;
}

List<String> _tokenize(String input) {
  // Split on whitespace but keep punctuation attached? Better to split into
  // whitespace-separated tokens and also separate leading/trailing punctuation
  // isn't necessary for our use case (spoken text is usually plain). Simple split.
  return input.trim().split(RegExp(r'\s+'));
}

String? _convertRun(List<String> run) {
  if (run.isEmpty) return null;

  // Single token fast paths.
  if (run.length == 1) {
    final lower = run[0].toLowerCase();
    if (_isDigitKToken(lower)) {
      final n = double.parse(lower.substring(0, lower.length - 1));
      return _formatNumber(n * 1000);
    }
    if (_isDigitToken(run[0])) return run[0];
    if (_ones.containsKey(lower)) return _ones[lower].toString();
    if (_tens.containsKey(lower)) return _tens[lower].toString();
    // "hundred/thousand/lakh/million" alone is ambiguous; leave as-is.
    if (_scales.containsKey(lower) || _isPoint(lower) || _isK(lower)) return null;
  }

  // Handle "digit ... k" or "number-words k" (multiplier).
  // Also handle digitKToken anywhere (e.g. "2.5k").
  if (run.length == 1 && _isDigitKToken(run[0].toLowerCase())) {
    final lower = run[0].toLowerCase();
    final n = double.parse(lower.substring(0, lower.length - 1));
    return _formatNumber(n * 1000);
  }

  // If the run is a pure numeric token followed by k: "5 k" / "2.5 k"
  final lastLower = run.last.toLowerCase();
  final hasTrailingK = _isK(lastLower) && run.length > 1;
  final core = hasTrailingK ? run.sublist(0, run.length - 1) : run;

  // If core is a single digit token and trailing k.
  if (hasTrailingK && core.length == 1 && _isDigitToken(core[0])) {
    return _formatNumber(double.parse(core[0]) * 1000);
  }

  // If the whole core is a single digitKToken (shouldn't happen due to split) ignore.

  // Check for decimal "point" mode.
  final pointIndex = core.indexWhere((t) => _isPoint(t.toLowerCase()));
  if (pointIndex != -1) {
    final intPart = pointIndex == 0
        ? 0.0
        : _wordsToNumber(core.sublist(0, pointIndex));
    if (intPart == null && pointIndex != 0) return null;
    final decimalTokens = core.sublist(pointIndex + 1);
    if (decimalTokens.isEmpty) return null;
    final decimalStr = _wordsToDecimalDigits(decimalTokens);
    if (decimalStr == null) return null;
    final value = (intPart ?? 0.0) + double.parse('0.$decimalStr');
    final result = _formatNumber(value, decimalDigits: decimalStr.length);
    if (hasTrailingK) {
      final parsed = double.parse(result);
      return _formatNumber(parsed * 1000);
    }
    return result;
  }

  // No point: parse as integer-scale number words (or digit tokens mixed in).
  final number = _wordsToNumber(core);
  if (number == null) {
    // Maybe it's a plain digit token that wasn't caught (e.g. "250").
    if (core.length == 1 && _isDigitToken(core[0])) {
      final v = double.parse(core[0]);
      return hasTrailingK ? _formatNumber(v * 1000) : core[0];
    }
    return null;
  }
  final result = hasTrailingK ? number * 1000 : number;
  if (hasTrailingK) return _formatNumber(result);
  // Return integer form when it's a whole number.
  if (result == result.roundToDouble()) return result.toInt().toString();
  return _formatNumber(result);
}

double? _wordsToNumber(List<String> tokens) {
  if (tokens.isEmpty) return null;
  double total = 0;
  double current = 0;
  bool sawAny = false;

  for (final token in tokens) {
    final lower = token.toLowerCase();
    if (lower == 'and') {
      // connector inside number; ignore
      continue;
    }
    if (_isDigitToken(token)) {
      current += double.parse(token);
      sawAny = true;
      continue;
    }
    if (_isDigitKToken(lower)) {
      final n = double.parse(lower.substring(0, lower.length - 1));
      current += n * 1000;
      sawAny = true;
      continue;
    }
    final one = _ones[lower];
    if (one != null) {
      current += one;
      sawAny = true;
      continue;
    }
    final ten = _tens[lower];
    if (ten != null) {
      current += ten;
      sawAny = true;
      continue;
    }
    final scale = _scales[lower];
    if (scale != null) {
      if (scale == 100) {
        if (current == 0) current = 1;
        current *= 100;
        sawAny = true;
      } else {
        // thousand/lakh/million: flush current block.
        if (current == 0) current = 1;
        total += current * scale;
        current = 0;
        sawAny = true;
      }
      continue;
    }
    // Unknown token in a number run.
    return null;
  }

  if (!sawAny) return null;
  return total + current;
}

String? _wordsToDecimalDigits(List<String> tokens) {
  final buf = StringBuffer();
  for (final token in tokens) {
    final lower = token.toLowerCase();
    if (_isDigitToken(token)) {
      // For a digit token in decimal position, append its digits directly.
      buf.write(token.replaceAll('.', ''));
      continue;
    }
    final one = _ones[lower];
    if (one != null) {
      buf.write(one.toString());
      continue;
    }
    // Also allow tens like "twenty five"? "point twenty five" is uncommon but
    // "point two five" is the expected form. We'll support tens as two digits.
    final ten = _tens[lower];
    if (ten != null) {
      buf.write(ten.toString());
      continue;
    }
    return null;
  }
  return buf.isEmpty ? null : buf.toString();
}

String _formatNumber(double value, {int? decimalDigits}) {
  if (decimalDigits != null) {
    // Preserve the number of decimal digits spoken.
    final fixed = value.toStringAsFixed(decimalDigits);
    // Trim unnecessary trailing zeros? No - "point two five" should give .25.
    // But toStringAsFixed(decimalDigits) is exact.
    // Avoid scientific notation for normal ranges.
    if (fixed.contains('.')) {
      // Remove trailing zeros only if they exceed what was spoken? No.
      return fixed;
    }
    return fixed;
  }
  if (value == value.roundToDouble() && value.abs() < 1e15) {
    return value.toInt().toString();
  }
  // Fallback: trim trailing zeros.
  var s = value.toString();
  if (s.contains('e') || s.contains('E')) {
    // Large number; format as integer when whole.
    if (value == value.roundToDouble()) return value.toStringAsFixed(0);
    return s;
  }
  // remove trailing zeros
  if (s.contains('.')) {
    s = s.replaceAll(RegExp(r'0+$'), '');
    s = s.replaceAll(RegExp(r'\.$'), '');
  }
  return s;
}
