const int maxAmountMinor = 99999999999; // ৳999,999,999.99
const String currencySymbol = '৳';

const String _bengaliDigits = '০১২৩৪৫৬৭৮৯';

enum AmountInputError { empty, invalid, tooLarge, notPositive }

class AmountParseResult {
  const AmountParseResult._(this.minor, this.error);

  const AmountParseResult.valid(int value) : this._(value, null);

  const AmountParseResult.invalid(AmountInputError value) : this._(null, value);

  final int? minor;
  final AmountInputError? error;

  bool get isValid => minor != null;
}

/// Parses a human-entered amount into integer minor units.
///
/// Accepts ASCII or Bengali digits, optional grouping commas, and up to two
/// decimal places. Never returns a partially parsed value.
AmountParseResult parseAmount(String input, {bool allowZero = false}) {
  var text = input.trim();
  if (text.isEmpty) {
    return const AmountParseResult.invalid(AmountInputError.empty);
  }

  for (var digit = 0; digit < 10; digit++) {
    text = text.replaceAll(_bengaliDigits[digit], '$digit');
  }

  text = text.replaceAll(RegExp(r'[\s,]'), '').replaceAll(currencySymbol, '');

  if (text.isEmpty) {
    return const AmountParseResult.invalid(AmountInputError.empty);
  }
  if (text.startsWith('-')) {
    return const AmountParseResult.invalid(AmountInputError.notPositive);
  }

  final match = RegExp(r'^(?:(\d+)(?:\.(\d{0,2}))?|\.(\d{1,2}))$')
      .firstMatch(text);
  if (match == null) {
    return const AmountParseResult.invalid(AmountInputError.invalid);
  }

  final majorText = match.group(1);
  final fractionText = majorText == null
      ? match.group(3)!
      : (match.group(2) ?? '');
  if (majorText != null && majorText.length > 12) {
    return const AmountParseResult.invalid(AmountInputError.tooLarge);
  }

  final major = int.tryParse(majorText ?? '0');
  final fraction = int.tryParse(fractionText.padRight(2, '0'));
  if (major == null || fraction == null) {
    return const AmountParseResult.invalid(AmountInputError.invalid);
  }

  final minor = major * 100 + fraction;
  if (minor > maxAmountMinor) {
    return const AmountParseResult.invalid(AmountInputError.tooLarge);
  }
  if (!allowZero && minor <= 0) {
    return const AmountParseResult.invalid(AmountInputError.notPositive);
  }
  return AmountParseResult.valid(minor);
}

/// Formats minor units for display, using Indian grouping (lakh/crore).
String formatMoney(int minor, {required bool bengali}) {
  final negative = minor < 0;
  final absolute = minor.abs();
  final major = _groupIndian(absolute ~/ 100);
  final paisa = absolute % 100;
  final decimals = paisa == 0 ? '' : '.${paisa.toString().padLeft(2, '0')}';
  final digits = localizeDigits('$major$decimals', bengali: bengali);
  final sign = negative ? '-' : '';
  return '$sign$currencySymbol$digits';
}

/// Plain value for an editable text field (no symbol or grouping).
String formatMinorPlain(int minor, {required bool bengali}) {
  final absolute = minor.abs();
  final major = absolute ~/ 100;
  final paisa = absolute % 100;
  final decimals = paisa == 0 ? '' : '.${paisa.toString().padLeft(2, '0')}';
  final value = localizeDigits('$major$decimals', bengali: bengali);
  return minor < 0 ? '-$value' : value;
}

String localizeDigits(String value, {required bool bengali}) {
  if (!bengali) return value;
  final buffer = StringBuffer();
  for (final rune in value.runes) {
    if (rune >= 0x30 && rune <= 0x39) {
      buffer.writeCharCode(0x09E6 + rune - 0x30);
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

String _groupIndian(int value) {
  final digits = value.toString();
  if (digits.length <= 3) return digits;

  final lastThree = digits.substring(digits.length - 3);
  var rest = digits.substring(0, digits.length - 3);
  final groups = <String>[];
  while (rest.length > 2) {
    groups.insert(0, rest.substring(rest.length - 2));
    rest = rest.substring(0, rest.length - 2);
  }
  if (rest.isNotEmpty) groups.insert(0, rest);
  return '${groups.join(',')},$lastThree';
}
