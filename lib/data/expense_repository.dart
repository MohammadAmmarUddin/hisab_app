import 'package:sqflite/sqflite.dart';

import '../core/dates.dart';
import '../domain/entities/expense.dart';

abstract interface class ExpenseRepository {
  Future<List<Expense>> page(
    int monthId, {
    required int limit,
    Expense? before,
  });

  Future<Expense> create({
    required int monthId,
    required int amountMinor,
    required String note,
    required DateTime date,
  });

  Future<void> update(Expense expense);

  Future<void> delete(int monthId, int expenseId);

  Future<void> restore(Expense expense);
}

class SqliteExpenseRepository implements ExpenseRepository {
  SqliteExpenseRepository(this._db);

  final Database _db;

  static const _columns = [
    'id',
    'month_id',
    'amount_minor',
    'note',
    'date',
    'created_at',
  ];

  @override
  Future<List<Expense>> page(
    int monthId, {
    required int limit,
    Expense? before,
  }) async {
    final where = StringBuffer('month_id = ?');
    final args = <Object?>[monthId];

    if (before != null) {
      final date = toIsoDate(before.date);
      where.write(' AND (date < ? OR (date = ? AND id < ?))');
      args.addAll([date, date, before.id]);
    }

    final rows = await _db.query(
      'expenses',
      columns: _columns,
      where: where.toString(),
      whereArgs: args,
      orderBy: 'date DESC, id DESC',
      limit: limit,
    );
    return rows.map(_mapRow).toList(growable: false);
  }

  @override
  Future<Expense> create({
    required int monthId,
    required int amountMinor,
    required String note,
    required DateTime date,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = await _db.insert('expenses', {
      'month_id': monthId,
      'amount_minor': amountMinor,
      'note': note,
      'date': toIsoDate(date),
      'created_at': now,
      'updated_at': now,
    });
    return Expense(
      id: id,
      monthId: monthId,
      amountMinor: amountMinor,
      note: note,
      date: dateOnly(date),
      createdAtMs: now,
    );
  }

  @override
  Future<void> update(Expense expense) async {
    final updated = await _db.update(
      'expenses',
      {
        'amount_minor': expense.amountMinor,
        'note': expense.note,
        'date': toIsoDate(expense.date),
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ? AND month_id = ?',
      whereArgs: [expense.id, expense.monthId],
    );
    if (updated == 0) {
      throw StateError('Expense not found');
    }
  }

  @override
  Future<void> delete(int monthId, int expenseId) async {
    await _db.delete(
      'expenses',
      where: 'id = ? AND month_id = ?',
      whereArgs: [expenseId, monthId],
    );
  }

  @override
  Future<void> restore(Expense expense) async {
    await _db.insert('expenses', {
      'id': expense.id,
      'month_id': expense.monthId,
      'amount_minor': expense.amountMinor,
      'note': expense.note,
      'date': toIsoDate(expense.date),
      'created_at': expense.createdAtMs,
      'updated_at': DateTime.now().millisecondsSinceEpoch,
    }, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  Expense _mapRow(Map<String, Object?> row) {
    return Expense(
      id: row['id'] as int,
      monthId: row['month_id'] as int,
      amountMinor: row['amount_minor'] as int,
      note: row['note'] as String,
      date: parseIsoDate(row['date'] as String)!,
      createdAtMs: row['created_at'] as int,
    );
  }
}
