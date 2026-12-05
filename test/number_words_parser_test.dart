import 'package:flutter_test/flutter_test.dart';
import 'package:notecalc/core/parsing/number_words_parser.dart';

void main() {
  group('parseSpokenNumbers', () {
    test('converts simple numbers', () {
      expect(parseSpokenNumbers('zero'), '0');
      expect(parseSpokenNumbers('five'), '5');
      expect(parseSpokenNumbers('twelve'), '12');
      expect(parseSpokenNumbers('twenty'), '20');
      expect(parseSpokenNumbers('twenty five'), '25');
      expect(parseSpokenNumbers('ninety nine'), '99');
    });

    test('converts hundreds', () {
      expect(parseSpokenNumbers('one hundred'), '100');
      expect(parseSpokenNumbers('two hundred and fifty'), '250');
      expect(parseSpokenNumbers('three hundred forty five'), '345');
    });

    test('converts thousands', () {
      expect(parseSpokenNumbers('one thousand'), '1000');
      expect(parseSpokenNumbers('twelve thousand three hundred forty five'),
          '12345');
      expect(parseSpokenNumbers('two thousand'), '2000');
    });

    test('supports lakhs', () {
      expect(parseSpokenNumbers('one lakh'), '100000');
      expect(parseSpokenNumbers('two lakhs'), '200000');
      expect(parseSpokenNumbers('one lakh twenty thousand'), '120000');
      expect(parseSpokenNumbers('five lakh fifty thousand five hundred'), '550500');
    });

    test('supports millions', () {
      expect(parseSpokenNumbers('one million'), '1000000');
      expect(parseSpokenNumbers('two million five hundred thousand'), '2500000');
    });

    test('supports point decimals', () {
      expect(parseSpokenNumbers('two point five'), '2.5');
      expect(parseSpokenNumbers('point five'), '0.5');
      expect(parseSpokenNumbers('one hundred point two five'), '100.25');
    });

    test('supports k suffix', () {
      expect(parseSpokenNumbers('5k'), '5000');
      expect(parseSpokenNumbers('5 k'), '5000');
      expect(parseSpokenNumbers('twenty five k'), '25000');
      expect(parseSpokenNumbers('2.5k'), '2500');
    });

    test('preserves surrounding text', () {
      expect(parseSpokenNumbers('coffee two hundred and fifty'), 'coffee 250');
      expect(parseSpokenNumbers('paid two thousand for rent'), 'paid 2000 for rent');
      expect(parseSpokenNumbers('coffee 250'), 'coffee 250');
    });

    test('handles empty and no-number input', () {
      expect(parseSpokenNumbers(''), '');
      expect(parseSpokenNumbers('coffee'), 'coffee');
      expect(parseSpokenNumbers('hello world'), 'hello world');
    });

    test('handles "and" inside numbers but not outside', () {
      expect(parseSpokenNumbers('one hundred and one'), '101');
      expect(parseSpokenNumbers('apples and bananas'), 'apples and bananas');
    });
  });
}
