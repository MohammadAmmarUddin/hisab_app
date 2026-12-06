import 'package:flutter_test/flutter_test.dart';
import 'package:hisab/domain/entities/expense.dart';
import 'package:hisab/presentation/month/month_controller.dart';

import 'fakes/fake_repositories.dart';

void main() {
  late FakeStore store;
  late FakeMonthRepository monthRepository;
  late FakeExpenseRepository expenseRepository;
  late MonthController controller;

  MonthController createController({int pageSize = 60}) {
    return MonthController(
      year: 2026,
      month: 12,
      monthRepository: monthRepository,
      expenseRepository: expenseRepository,
      pageSize: pageSize,
    );
  }

  Expense expense(
    int id,
    int amountMinor,
    DateTime date, {
    String note = 'Snack',
  }) {
    return Expense(
      id: id,
      monthId: 1,
      amountMinor: amountMinor,
      note: note,
      date: date,
      createdAtMs: id,
    );
  }

  setUp(() {
    store = FakeStore();
    monthRepository = FakeMonthRepository(store);
    expenseRepository = FakeExpenseRepository(store);
    controller = createController();
  });

  tearDown(() {
    controller.dispose();
  });

  test('loads salary, spending, and remaining balance', () async {
    store.salaryMinor = 500000;
    store.expenses.addAll([
      expense(1, 120000, DateTime(2026, 12, 5)),
      expense(2, 50050, DateTime(2026, 12, 6)),
    ]);

    await controller.load();

    expect(controller.isReady, isTrue);
    expect(controller.summary.salaryMinor, 500000);
    expect(controller.summary.totalSpentMinor, 170050);
    expect(controller.summary.remainingMinor, 329950);
    expect(controller.expenses.length, 2);
    expect(controller.expenses.first.id, 2);
  });

  test('editing salary recalculates the remaining balance', () async {
    store.salaryMinor = 500000;
    store.expenses.add(expense(1, 25000, DateTime(2026, 12, 1)));
    await controller.load();

    await controller.setSalary(650000);

    expect(controller.summary.salaryMinor, 650000);
    expect(controller.summary.remainingMinor, 625000);
  });

  test('adding and updating an expense updates totals', () async {
    store.salaryMinor = 100000;
    await controller.load();

    await controller.addExpense(
      ExpenseDraft(
        amountMinor: 15000,
        note: 'Lunch',
        date: DateTime(2026, 12, 6),
      ),
    );

    expect(controller.summary.totalSpentMinor, 15000);
    expect(controller.summary.remainingMinor, 85000);
    expect(controller.expenses.single.note, 'Lunch');

    final original = controller.expenses.single;
    await controller.updateExpense(
      Expense(
        id: original.id,
        monthId: original.monthId,
        amountMinor: 20000,
        note: 'Lunch with tea',
        date: original.date,
        createdAtMs: original.createdAtMs,
      ),
    );

    expect(controller.summary.totalSpentMinor, 20000);
    expect(controller.summary.remainingMinor, 80000);
    expect(controller.expenses.single.note, 'Lunch with tea');
  });

  test('deleting removes the expense and undo restores it', () async {
    store.salaryMinor = 100000;
    store.expenses.add(expense(1, 25000, DateTime(2026, 12, 4)));
    await controller.load();
    final deleted = controller.expenses.single;

    await controller.deleteExpense(deleted);

    expect(controller.expenses, isEmpty);
    expect(controller.summary.totalSpentMinor, 0);
    expect(controller.summary.remainingMinor, 100000);

    await controller.restoreExpense(deleted);

    expect(controller.expenses.single.id, deleted.id);
    expect(controller.summary.totalSpentMinor, 25000);
    expect(controller.summary.remainingMinor, 75000);
  });

  test('loads additional pages without duplicates', () async {
    controller.dispose();
    controller = createController(pageSize: 2);
    store.salaryMinor = 100000;
    store.expenses.addAll([
      expense(1, 1000, DateTime(2026, 12, 4)),
      expense(2, 2000, DateTime(2026, 12, 5)),
      expense(3, 3000, DateTime(2026, 12, 6)),
    ]);

    await controller.load();

    expect(controller.expenses.map((e) => e.id), [3, 2]);
    expect(controller.hasMore, isTrue);

    await controller.loadMore();

    expect(controller.expenses.map((e) => e.id), [3, 2, 1]);
    expect(controller.hasMore, isFalse);
  });

  test('moving an expense to another day keeps the list sorted', () async {
    store.salaryMinor = 100000;
    store.expenses.addAll([
      expense(1, 1000, DateTime(2026, 12, 4)),
      expense(2, 2000, DateTime(2026, 12, 6)),
    ]);
    await controller.load();
    final older = controller.expenses.last;

    await controller.updateExpense(
      Expense(
        id: older.id,
        monthId: older.monthId,
        amountMinor: older.amountMinor,
        note: older.note,
        date: DateTime(2026, 12, 7),
        createdAtMs: older.createdAtMs,
      ),
    );

    expect(controller.expenses.first.id, older.id);
    expect(controller.summary.totalSpentMinor, 3000);
  });
}
