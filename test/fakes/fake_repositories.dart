import 'package:hisab/core/dates.dart';
import 'package:hisab/data/expense_repository.dart';
import 'package:hisab/data/month_repository.dart';
import 'package:hisab/domain/entities/expense.dart';
import 'package:hisab/domain/entities/month_record.dart';
import 'package:hisab/domain/entities/month_summary.dart';

class FakeStore {
  int salaryMinor = 0;
  final List<Expense> expenses = [];
  int _nextExpenseId = 1;

  MonthSummary get summary {
    final spent = expenses.fold<int>(0, (sum, e) => sum + e.amountMinor);
    return MonthSummary(salaryMinor: salaryMinor, totalSpentMinor: spent);
  }

  int nextExpenseId() => _nextExpenseId++;
}

class FakeMonthRepository implements MonthRepository {
  FakeMonthRepository(this.store);

  final FakeStore store;

  @override
  Future<MonthRecord> getOrCreate(int year, int month) async =>
      MonthRecord(id: 1, year: year, month: month);

  @override
  Future<MonthSummary> readSummary(int monthId) async => store.summary;

  @override
  Future<void> setSalary(int monthId, int salaryMinor) async {
    store.salaryMinor = salaryMinor;
  }
}

class FakeExpenseRepository implements ExpenseRepository {
  FakeExpenseRepository(this.store);

  final FakeStore store;

  @override
  Future<List<Expense>> page(
    int monthId, {
    required int limit,
    Expense? before,
  }) async {
    final sorted = _sorted();
    final filtered = before == null
        ? sorted
        : sorted.where((expense) {
            if (expense.date.isBefore(before.date)) return true;
            return isSameDay(expense.date, before.date) &&
                expense.id < before.id;
          });
    return filtered.take(limit).toList(growable: false);
  }

  @override
  Future<Expense> create({
    required int monthId,
    required int amountMinor,
    required String note,
    required DateTime date,
  }) async {
    final expense = Expense(
      id: store.nextExpenseId(),
      monthId: monthId,
      amountMinor: amountMinor,
      note: note,
      date: dateOnly(date),
      createdAtMs: DateTime.now().millisecondsSinceEpoch,
    );
    store.expenses.add(expense);
    return expense;
  }

  @override
  Future<void> update(Expense expense) async {
    final index = store.expenses.indexWhere((item) => item.id == expense.id);
    if (index == -1) throw StateError('Expense not found');
    store.expenses[index] = expense;
  }

  @override
  Future<void> delete(int monthId, int expenseId) async {
    store.expenses.removeWhere((item) => item.id == expenseId);
  }

  @override
  Future<void> restore(Expense expense) async {
    if (store.expenses.any((item) => item.id == expense.id)) {
      throw StateError('Expense already exists');
    }
    store.expenses.add(expense);
  }

  List<Expense> _sorted() {
    return [...store.expenses]..sort((a, b) {
      final byDate = b.date.compareTo(a.date);
      return byDate != 0 ? byDate : b.id.compareTo(a.id);
    });
  }
}
