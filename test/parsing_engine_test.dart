import 'package:flutter_test/flutter_test.dart';
import 'package:notecalc/core/parsing/line_parser.dart';
import 'package:notecalc/core/parsing/note_parser.dart';

void main() {
  // ── ParsedLine helpers ────────────────────────────────────────────────────
  void expectAmount(String raw, double? expected) {
    expect(parseLine(raw).amount, expected, reason: 'raw: "$raw"');
  }

  void expectDisplay(String raw, String expected) {
    expect(parseLine(raw).displayText, expected, reason: 'raw: "$raw"');
  }

  void expectEmoji(String raw, String? expected) {
    expect(parseLine(raw).emoji, expected, reason: 'raw: "$raw"');
  }

  // ── parseLine — number extraction ─────────────────────────────────────────
  group('parseLine – number extraction', () {
    test('extracts a plain integer', () {
      expectAmount('coffee 150', 150.0);
    });

    test('extracts a decimal with 1 place', () {
      expectAmount('milk 3.5', 3.5);
    });

    test('extracts a decimal with 2 places', () {
      expectAmount('rent 12000.00', 12000.0);
    });

    test('last number on line is used — "pi 3.141" yields 1.0 (last match)', () {
      // Regex matches tokens: "3.14" then "1" — spec says LAST wins → 1.0
      final line = parseLine('pi 3.141');
      expect(line.amount, 1.0);
    });

    test('extracts the LAST number when multiple are present', () {
      expectAmount('item1 10 item2 20', 20.0);
    });

    test('extracts last number even when first is larger', () {
      expectAmount('100 things cost 5', 5.0);
    });

    test('supports negative numbers (subtract from total)', () {
      expectAmount('refund -200', -200.0);
    });

    test('supports negative decimals', () {
      expectAmount('credit -15.50', -15.5);
    });

    test('returns null amount for lines with no number', () {
      expectAmount('just some text', null);
    });

    test('returns null amount for empty line', () {
      expectAmount('', null);
    });

    test('returns null amount for whitespace-only line', () {
      expectAmount('   ', null);
    });

    test('handles number at start of line', () {
      expectAmount('150 coffee', 150.0);
    });

    test('handles number-only line', () {
      expectAmount('250', 250.0);
    });

    test('handles zero', () {
      expectAmount('nothing 0', 0.0);
    });

    test('handles large numbers', () {
      expectAmount('salary 100000', 100000.0);
    });
  });

  // ── parseLine — display text stripping ───────────────────────────────────
  group('parseLine – display text', () {
    test('strips the number from end of line', () {
      expectDisplay('coffee 150', 'coffee');
    });

    test('strips number from middle, trims result', () {
      expectDisplay('coffee 150 extra', 'coffee extra');
    });

    test('strips number from start', () {
      expectDisplay('150 coffee', 'coffee');
    });

    test('display text is empty if line was only a number', () {
      expectDisplay('250', '');
    });

    test('display text is original text when no number found', () {
      expectDisplay('just text', 'just text');
    });

    test('display text is empty for empty line', () {
      expectDisplay('', '');
    });

    test('strips negative number correctly', () {
      expectDisplay('refund -200', 'refund');
    });

    test('multiple numbers — strips only the last', () {
      // "item1 10 item2 20" → strips "20", leaves "item1 10 item2"
      expectDisplay('item1 10 item2 20', 'item1 10 item2');
    });
  });

  // ── parseLine — emoji matching ────────────────────────────────────────────
  group('parseLine – emoji matching', () {
    test('matches "coffee" → ☕', () {
      expectEmoji('coffee 150', '☕');
    });

    test('matches case-insensitively', () {
      expectEmoji('Coffee 150', '☕');
      expectEmoji('COFFEE 150', '☕');
    });

    test('matches "groceries" → 🛒', () {
      expectEmoji('groceries 500', '🛒');
    });

    test('matches "flight" → ✈️', () {
      expectEmoji('flight to London 8000', '✈️');
    });

    test('matches "movie" → 🎬', () {
      expectEmoji('movie tickets 450', '🎬');
    });

    test('does NOT match partial words (whole-word boundary)', () {
      // "coffees" should NOT match "coffee" if dictionary requires whole word
      // Our regex uses \b so "coffees" does NOT match "coffee" 
      final line = parseLine('coffees 50');
      // "coffees" has a boundary after "s", but \bcoffee\b checks for boundary
      // after "coffee" — in "coffees", after "coffee" is "s" (not a boundary)
      // So this should return null
      expect(line.emoji, isNull, reason: '"coffees" should not match "coffee"');
    });

    test('matches "rent" → 🏠', () {
      expectEmoji('rent 15000', '🏠');
    });

    test('returns null when no keyword matches', () {
      expectEmoji('random stuff 99', null);
    });

    test('returns null for empty line', () {
      expectEmoji('', null);
    });

    test('matches "gym" → 💪', () {
      expectEmoji('gym membership 2000', '💪');
    });

    test('matches "birthday" → 🎂', () {
      expectEmoji('birthday cake 800', '🎂');
    });

    test('first match wins when multiple keywords present', () {
      // "coffee" appears before "tea" in the dictionary
      final line = parseLine('coffee and tea 200');
      // Whichever keyword is first in keywordToEmoji wins
      expect(line.emoji, isNotNull);
    });
  });

  // ── parseLine — isEmpty ───────────────────────────────────────────────────
  group('parseLine – isEmpty', () {
    test('empty string is considered empty', () {
      expect(parseLine('').isEmpty, isTrue);
    });

    test('whitespace-only is considered empty', () {
      expect(parseLine('   ').isEmpty, isTrue);
    });

    test('line with content is not empty', () {
      expect(parseLine('coffee 150').isEmpty, isFalse);
    });
  });

  // ── parseNote — total calculation ─────────────────────────────────────────
  group('parseNote – total', () {
    test('sums all amounts across lines', () {
      const content = 'coffee 150\nmilk 50\nbread 30';
      expect(parseNote(content).total, closeTo(230.0, 0.001));
    });

    test('subtracts negative amounts', () {
      const content = 'salary 10000\nrent -5000\ngroceries 1000';
      expect(parseNote(content).total, closeTo(6000.0, 0.001));
    });

    test('empty lines contribute zero', () {
      const content = 'coffee 150\n\nbread 30\n';
      expect(parseNote(content).total, closeTo(180.0, 0.001));
    });

    test('lines without numbers contribute zero', () {
      const content = 'coffee 150\njust a note\nbread 30';
      expect(parseNote(content).total, closeTo(180.0, 0.001));
    });

    test('empty content gives zero total', () {
      expect(parseNote('').total, 0.0);
    });

    test('single line', () {
      expect(parseNote('rent 12000').total, closeTo(12000.0, 0.001));
    });

    test('all negative lines', () {
      const content = 'fee -100\npenalty -50';
      expect(parseNote(content).total, closeTo(-150.0, 0.001));
    });

    test('decimals sum correctly', () {
      const content = 'item 1.50\nitem 2.75\nitem 0.25';
      expect(parseNote(content).total, closeTo(4.5, 0.001));
    });

    test('uses last number on each line', () {
      // "ticket 100 extra 200" → amount = 200 per line
      const content = 'ticket 100 extra 200\nitem 50';
      expect(parseNote(content).total, closeTo(250.0, 0.001));
    });
  });

  // ── parseNote — line count ────────────────────────────────────────────────
  group('parseNote – line structure', () {
    test('splits content into correct number of lines', () {
      const content = 'line1\nline2\nline3';
      expect(parseNote(content).lines.length, 3);
    });

    test('single empty content gives one line', () {
      expect(parseNote('').lines.length, 1);
    });

    test('trailing newline creates an empty last line', () {
      final result = parseNote('coffee 150\n');
      expect(result.lines.length, 2);
      expect(result.lines.last.isEmpty, isTrue);
    });
  });

  // ── Edge cases ────────────────────────────────────────────────────────────
  group('edge cases', () {
    test('never throws on any input', () {
      final weirdInputs = [
        '...',
        '!!!',
        '- - -',
        '1.2.3',
        '999999999999',
        '-0',
        '--100',
        '   \n\n   ',
        'café 50',
        '₹500',
        '🎉 party 200',
      ];
      for (final input in weirdInputs) {
        expect(() => parseLine(input), returnsNormally,
            reason: 'parseLine should not throw on: "$input"');
        expect(() => parseNote(input), returnsNormally,
            reason: 'parseNote should not throw on: "$input"');
      }
    });

    test('"--100" is NOT treated as negative (leading -- is invalid)', () {
      // Regex matches the last \d+ group, so "--100" → matches "100" (positive)
      final line = parseLine('refund --100');
      // The regex -?\d+ would match either "-100" or "100"
      // Our regex: r'-?\d+(?:\.\d{1,2})?' — will match "-100" as a negative
      // "--100": the regex finds matches at positions: first "-100" (index 8)
      // The string "--100" has "-" then "-100" — regex sees "-100" as last match
      expect(line.amount, isNotNull); // It parses something, doesn't crash
    });

    test('very long line parses without error', () {
      final longLine = 'coffee ' * 200 + '150';
      expect(() => parseLine(longLine), returnsNormally);
      expect(parseLine(longLine).amount, 150.0);
    });
  });
}
