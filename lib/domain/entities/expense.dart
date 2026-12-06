class Expense {
  const Expense({
    required this.id,
    required this.monthId,
    required this.amountMinor,
    required this.note,
    required this.date,
    required this.createdAtMs,
  });

  final int id;
  final int monthId;
  final int amountMinor;
  final String note;
  final DateTime date;
  final int createdAtMs;
}

class ExpenseDraft {
  const ExpenseDraft({
    required this.amountMinor,
    required this.note,
    required this.date,
  });

  final int amountMinor;
  final String note;
  final DateTime date;
}
