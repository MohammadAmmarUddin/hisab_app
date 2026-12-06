import 'package:intl/intl.dart';

import 'dates.dart';
import 'money.dart';

String monthLabel(DateTime month, String languageCode) =>
    DateFormat.yMMMM(languageCode).format(month);

String dateFieldLabel(DateTime date, String languageCode) =>
    DateFormat.yMMMd(languageCode).format(date);

String monthName(int year, int month, String languageCode) =>
    DateFormat.MMMM(languageCode).format(DateTime(year, month));

String dayHeaderLabel(
  DateTime date, {
  required DateTime today,
  required String languageCode,
  required String todayLabel,
  required String yesterdayLabel,
}) {
  if (isSameDay(date, today)) return todayLabel;
  if (isSameDay(date, today.subtract(const Duration(days: 1)))) {
    return yesterdayLabel;
  }
  return DateFormat('EEEE, d MMMM', languageCode).format(date);
}

String yearLabel(int year, {required bool bengali}) =>
    localizeDigits(year.toString(), bengali: bengali);
