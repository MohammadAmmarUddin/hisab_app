import 'package:flutter_test/flutter_test.dart';
import 'package:hisab/core/money.dart';

void main() {
  group('parseAmount', () {
    test('parses decimals and grouping into minor units', () {
      expect(parseAmount('1,234.56').minor, 123456);
      expect(parseAmount('100').minor, 10000);
      expect(parseAmount('0.01').minor, 1);
      expect(parseAmount('.5').minor, 50);
    });

    test('accepts Bengali digits', () {
      expect(parseAmount('১২৩৪.৫০').minor, 123450);
    });

    test('allows zero only when requested', () {
      expect(parseAmount('0').error, AmountInputError.notPositive);
      expect(parseAmount('0', allowZero: true).minor, 0);
    });

    test('rejects empty, negative, malformed, and oversized values', () {
      expect(parseAmount('  ').error, AmountInputError.empty);
      expect(parseAmount('-10').error, AmountInputError.notPositive);
      expect(parseAmount('10.999').error, AmountInputError.invalid);
      expect(parseAmount('abc').error, AmountInputError.invalid);
      expect(parseAmount('1000000000').error, AmountInputError.tooLarge);
    });

    test('accepts the largest supported amount', () {
      expect(parseAmount('999999999.99').minor, maxAmountMinor);
    });
  });

  group('formatMoney', () {
    test('uses Indian grouping and drops zero paisa', () {
      expect(formatMoney(123456789, bengali: false), '৳12,34,567.89');
      expect(formatMoney(500000, bengali: false), '৳5,000');
      expect(formatMoney(-5000, bengali: false), '-৳50');
    });

    test('uses Bengali numerals when requested', () {
      expect(formatMoney(123456789, bengali: true), '৳১২,৩৪,৫৬৭.৮৯');
      expect(formatMoney(0, bengali: true), '৳০');
    });

    test('formats a plain editable value', () {
      expect(formatMinorPlain(123450, bengali: false), '1234.50');
      expect(formatMinorPlain(123450, bengali: true), '১২৩৪.৫০');
      expect(formatMinorPlain(0, bengali: false), '0');
    });
  });
}
