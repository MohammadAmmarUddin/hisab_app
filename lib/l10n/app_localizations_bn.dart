// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'হিসাব';

  @override
  String get salary => 'বেতন';

  @override
  String get totalSpent => 'মোট খরচ';

  @override
  String get remaining => 'অবশিষ্ট';

  @override
  String get editSalary => 'বেতন সম্পাদনা';

  @override
  String get setSalary => 'বেতন নির্ধারণ';

  @override
  String get salaryNotSet => 'অবশিষ্ট টাকা দেখতে আপনার বেতন নির্ধারণ করুন।';

  @override
  String get salaryUpdated => 'বেতন হালনাগাদ হয়েছে।';

  @override
  String get amount => 'টাকার পরিমাণ';

  @override
  String get note => 'বিবরণ';

  @override
  String get noteHint => 'কী জন্য খরচ?';

  @override
  String get date => 'তারিখ';

  @override
  String get save => 'সংরক্ষণ';

  @override
  String get cancel => 'বাতিল';

  @override
  String get delete => 'মুছুন';

  @override
  String get undo => 'ফিরিয়ে আনুন';

  @override
  String get addExpense => 'খরচ যোগ করুন';

  @override
  String get editExpense => 'খরচ সম্পাদনা';

  @override
  String get expenseAdded => 'খরচ যোগ হয়েছে।';

  @override
  String get expenseUpdated => 'খরচ হালনাগাদ হয়েছে।';

  @override
  String get expenseDeleted => 'খরচ মুছে ফেলা হয়েছে।';

  @override
  String get noExpensesTitle => 'এখনো কোনো খরচ নেই';

  @override
  String get noExpensesBody => 'এই মাসের প্রথম খরচ যোগ করুন।';

  @override
  String get addFirstExpense => 'প্রথম খরচ যোগ করুন';

  @override
  String get settings => 'সেটিংস';

  @override
  String get language => 'ভাষা';

  @override
  String get english => 'English';

  @override
  String get bengali => 'বাংলা';

  @override
  String get theme => 'থিম';

  @override
  String get themeSystem => 'সিস্টেম';

  @override
  String get themeLight => 'হালকা';

  @override
  String get themeDark => 'গাঢ়';

  @override
  String get close => 'বন্ধ করুন';

  @override
  String get deleteExpenseTitle => 'খরচ মুছবেন?';

  @override
  String get deleteExpenseMessage =>
      'খরচটি মুছে ফেলা হবে। সাথে সাথেই ফিরিয়ে আনতে পারবেন।';

  @override
  String get keep => 'রাখুন';

  @override
  String get errorAmountEmpty => 'পরিমাণ লিখুন।';

  @override
  String get errorAmountInvalid => 'সঠিক পরিমাণ লিখুন।';

  @override
  String get errorAmountTooLarge => 'পরিমাণ খুব বেশি।';

  @override
  String get errorAmountNotPositive => 'পরিমাণ শূন্যের বেশি হতে হবে।';

  @override
  String get errorNoteEmpty => 'বিবরণ লিখুন।';

  @override
  String get errorNoteTooLong => 'বিবরণ সর্বোচ্চ ২০০ অক্ষরের হতে পারে।';

  @override
  String get somethingWentWrong => 'কিছু ভুল হয়েছে। আবার চেষ্টা করুন।';

  @override
  String get couldNotLoad => 'এই মাসের তথ্য লোড করা যায়নি।';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get loadMoreFailed => 'আরও খরচ লোড করা যায়নি।';

  @override
  String get previousMonth => 'আগের মাস';

  @override
  String get nextMonth => 'পরের মাস';

  @override
  String get previousYear => 'আগের বছর';

  @override
  String get nextYear => 'পরের বছর';

  @override
  String get selectMonth => 'মাস নির্বাচন করুন';

  @override
  String get today => 'আজ';

  @override
  String get yesterday => 'গতকাল';
}
