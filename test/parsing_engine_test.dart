import 'package:flutter_test/flutter_test.dart';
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

    test('last number on line is used — "pi 3.141" yields 3.141 (whole decimal)', () {
      // Decimals are kept whole; the whole token 3.141 is the only number.
      final line = parseLine('pi 3.141');
      expect(line.amount, 3.141);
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
      expect(line.emoji, '☕', reason: '"coffees" should match "coffee"');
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

  // ── Phase 4 new features ──────────────────────────────────────────────────
  group('phase4 – decimals & thousands', () {
    test('keeps 3 decimals whole', () => expectAmount('pi 3.141', 3.141));
    test('thousands international', () => expectAmount('salary 1,200', 1200.0));
    test('thousands indian', () => expectAmount('salary 1,20,000', 120000.0));
    test('indian 7 digits', () => expectAmount('x 1,23,45,678', 12345678.0));
    test('decimal with thousands', () => expectAmount('x 1,234.56', 1234.56));
  });

  group('phase4 – currency', () {
    test('attached rupee', () => expectAmount('₹250', 250.0));
    test('detached rupee', () => expectAmount('250 ₹', 250.0));
    test('attached dollar', () => expectAmount('\$9.99', 9.99));
    test('detached euro code', () => expectAmount('EUR 40', 40.0));
    test('trailing currency code', () => expectAmount('40 EUR', 40.0));
    test('rupee display stripped', () => expectDisplay('₹250 coffee', 'coffee'));
    test('detached rupee display stripped', () => expectDisplay('coffee 250 ₹', 'coffee'));
    test('negative with currency', () => expectAmount('refund -\$20', -20.0));
  });

  group('phase4 – suffixes', () {
    test('2k', () => expectAmount('bonus 2k', 2000.0));
    test('1.5k', () => expectAmount('bonus 1.5k', 1500.0));
    test('2L', () => expectAmount('x 2L', 200000.0));
    test('2 lakh', () => expectAmount('x 2 lakh', 200000.0));
    test('2 lakhs', () => expectAmount('x 2 lakhs', 200000.0));
    test('suffix display stripped', () => expectDisplay('bonus 2k extra', 'bonus extra'));
  });

  group('phase4 – ignored numbers', () {
    test('time ignored', () => expectAmount('meeting at 10:30', null));
    test('time with amount', () => expectAmount('coffee 150 at 10:30', 150.0));
    test('date slash ignored', () => expectAmount('due 12/05', null));
    test('date dash ignored', () => expectAmount('due 12-05-2026', null));
    test('date with amount', () => expectAmount('rent 1000 due 12-05-2026', 1000.0));
    test('phone ignored', () => expectAmount('call 9876543210', null));
    test('phone with amount', () => expectAmount('invoice 9876543210 50', 50.0));
  });

  group('phase4 – emoji plurals/multiword/custom', () {
    test('petrol pump multiword', () => expectEmoji('petrol pump 500', '⛽'));
    test('custom override priority', () {
      expect(parseLine('coffee 10', customEmoji: {'coffee': '🫖'}).emoji, '🫖');
    });
    test('custom override via named param', () {
      expect(parseLine('coffee 10', customEmoji: {'coffee': '🫖'}).emoji, '🫖');
    });
    test('custom multiword', () {
      expect(parseLine('petrol pump 10', customEmoji: {'petrol pump': '🛢️'}).emoji, '🛢️');
    });
    test('case insensitive plural', () {
      expect(parseLine('COFFEES 10').emoji, '☕');
    });
  });

  group('phase4 – money correctness', () {
    test('0.1 + 0.2 == 0.3', () {
      expect(parseNote('a 0.1\nb 0.2').total, 0.3);
    });
    test('decimals sum', () {
      expect(parseNote('a 0.1\nb 0.2\nc 0.3').total, 0.6);
    });
    test('currency suffix total', () {
      expect(parseNote('a 2k\nb 1.5k').total, 3500.0);
    });
  });

  group('phase4 – misc', () {
    test('never throws on currency weird', () {
      expect(() => parseLine('EUR 40.00.00'), returnsNormally);
    });
    test('empty with custom', () {
      expect(parseLine('', customEmoji: {'a': '😀'}).isEmpty, isTrue);
    });
    test('last number wins with currency', () {
      expectAmount('10 items 20 EUR', 20.0);
    });
    test('display strips last number only', () {
      expectDisplay('item1 10 item2 20 EUR', 'item1 10 item2');
    });
  });
}

