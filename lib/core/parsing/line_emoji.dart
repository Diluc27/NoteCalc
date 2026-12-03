// Helpers for the editor's optional per-line emoji override.
//
// An override is stored directly at the start of the line text as
// `"<emoji> rest of line"`. Keeping it in the line text means there is no
// schema change and the parser can stay a pure function. The parser strips the
// leading emoji from the display text and uses it instead of a dictionary
// match; a line without a leading emoji behaves exactly as before.

/// Whether [rune] can begin an emoji cluster.
bool _isEmojiBase(int rune) =>
    (rune >= 0x1F000 && rune <= 0x1FAFF) || // pictographs, symbols, flags
    (rune >= 0x2600 && rune <= 0x27BF) || // misc symbols and dingbats
    (rune >= 0x2B00 && rune <= 0x2BFF) ||
    (rune >= 0x2190 && rune <= 0x21FF) ||
    (rune >= 0x2300 && rune <= 0x23FF) ||
    (rune >= 0x25A0 && rune <= 0x25FF) ||
    (rune >= 0x2900 && rune <= 0x297F) ||
    rune == 0x00A9 ||
    rune == 0x00AE ||
    rune == 0x203C ||
    rune == 0x2049 ||
    rune == 0x2122 ||
    rune == 0x2139 ||
    rune == 0x3030 ||
    rune == 0x303D ||
    rune == 0x3297 ||
    rune == 0x3299;

bool _isEmojiModifier(int rune) =>
    rune == 0xFE0F || // variation selector-16
    rune == 0x20E3 || // combining enclosing keycap
    (rune >= 0x1F3FB && rune <= 0x1F3FF); // skin tones

/// Returns the leading emoji cluster of [text], or null when the text does not
/// start with an emoji followed by whitespace (or nothing).
String? leadingEmoji(String text) {
  if (text.isEmpty) return null;

  final runes = text.runes.toList();
  if (!_isEmojiBase(runes.first)) return null;

  var end = 1;

  // Flags are a pair of regional indicators; a single indicator is unusual.
  if (runes.first >= 0x1F1E6 &&
      runes.first <= 0x1F1FF &&
      end < runes.length &&
      runes[end] >= 0x1F1E6 &&
      runes[end] <= 0x1F1FF) {
    end++;
  }

  if (end < runes.length && _isEmojiModifier(runes[end])) end++;

  // Zero-width-joiner sequences such as 👨‍⚕️.
  while (end < runes.length && runes[end] == 0x200D) {
    end++;
    if (end < runes.length) end++;
    if (end < runes.length && _isEmojiModifier(runes[end])) end++;
  }

  final emoji = String.fromCharCodes(runes.sublist(0, end));
  final rest = text.substring(emoji.length);
  if (rest.isEmpty) return emoji;
  if (!rest.startsWith(RegExp(r'\s'))) return null;
  return emoji;
}

/// Splits [text] into `(leading emoji or null, text without it)`.
(String?, String) splitLeadingEmoji(String text) {
  final emoji = leadingEmoji(text);
  if (emoji == null) return (null, text);
  return (emoji, text.substring(emoji.length).trimLeft());
}
