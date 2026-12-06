// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hisab';

  @override
  String get salary => 'Salary';

  @override
  String get totalSpent => 'Total spent';

  @override
  String get remaining => 'Remaining';

  @override
  String get editSalary => 'Edit salary';

  @override
  String get setSalary => 'Set salary';

  @override
  String get salaryNotSet => 'Set your salary to see your remaining balance.';

  @override
  String get salaryUpdated => 'Salary updated.';

  @override
  String get amount => 'Amount';

  @override
  String get note => 'Note';

  @override
  String get noteHint => 'What was this for?';

  @override
  String get date => 'Date';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get addExpense => 'Add expense';

  @override
  String get editExpense => 'Edit expense';

  @override
  String get expenseAdded => 'Expense added.';

  @override
  String get expenseUpdated => 'Expense updated.';

  @override
  String get expenseDeleted => 'Expense deleted.';

  @override
  String get noExpensesTitle => 'No expenses yet';

  @override
  String get noExpensesBody => 'Add the first expense for this month.';

  @override
  String get addFirstExpense => 'Add first expense';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get english => 'English';

  @override
  String get bengali => 'বাংলা';

  @override
  String get theme => 'Theme';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get close => 'Close';

  @override
  String get deleteExpenseTitle => 'Delete expense?';

  @override
  String get deleteExpenseMessage =>
      'This expense will be removed. You can undo it right after.';

  @override
  String get keep => 'Keep';

  @override
  String get errorAmountEmpty => 'Enter an amount.';

  @override
  String get errorAmountInvalid => 'Enter a valid amount.';

  @override
  String get errorAmountTooLarge => 'That amount is too large.';

  @override
  String get errorAmountNotPositive => 'Amount must be greater than zero.';

  @override
  String get errorNoteEmpty => 'Enter a note.';

  @override
  String get errorNoteTooLong => 'Note can be at most 200 characters.';

  @override
  String get somethingWentWrong => 'Something went wrong. Please try again.';

  @override
  String get couldNotLoad => 'Couldn\'t load this month.';

  @override
  String get retry => 'Retry';

  @override
  String get loadMoreFailed => 'Couldn\'t load more expenses.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get nextMonth => 'Next month';

  @override
  String get previousYear => 'Previous year';

  @override
  String get nextYear => 'Next year';

  @override
  String get selectMonth => 'Select month';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';
}
