import 'package:sqflite/sqflite.dart';

import '../domain/entities/month_record.dart';
import '../domain/entities/month_summary.dart';

abstract interface class MonthRepository {
  Future<MonthRecord> getOrCreate(int year, int month);

  Future<MonthSummary> readSummary(int monthId);

  Future<void> setSalary(int monthId, int salaryMinor);
}

class SqliteMonthRepository implements MonthRepository {
  SqliteMonthRepository(this._db);

  final Database _db;

  @override
  Future<MonthRecord> getOrCreate(int year, int month) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.insert('months', {
      'year': year,
      'month': month,
      'salary_minor': 0,
      'created_at': now,
      'updated_at': now,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);

    final rows = await _db.query(
      'months',
      columns: ['id', 'year', 'month'],
      where: 'year = ? AND month = ?',
      whereArgs: [year, month],
      limit: 1,
    );
    final row = rows.first;
    return MonthRecord(
      id: row['id'] as int,
      year: row['year'] as int,
      month: row['month'] as int,
    );
  }

  @override
  Future<MonthSummary> readSummary(int monthId) async {
    // One indexed scan of the month; totals are never calculated in Dart.
    final rows = await _db.rawQuery(
      '''
      SELECT m.salary_minor AS salary_minor,
             COALESCE(SUM(e.amount_minor), 0) AS total_spent
      FROM months m
      LEFT JOIN expenses e ON e.month_id = m.id
      WHERE m.id = ?
      GROUP BY m.id
      ''',
      [monthId],
    );
    if (rows.isEmpty) {
      throw StateError('Month not found');
    }

    final row = rows.first;
    return MonthSummary(
      salaryMinor: (row['salary_minor'] as num).toInt(),
      totalSpentMinor: (row['total_spent'] as num).toInt(),
    );
  }

  @override
  Future<void> setSalary(int monthId, int salaryMinor) async {
    if (salaryMinor < 0) {
      throw ArgumentError.value(salaryMinor, 'salaryMinor');
    }
    final updated = await _db.update(
      'months',
      {
        'salary_minor': salaryMinor,
        'updated_at': DateTime.now().millisecondsSinceEpoch,
      },
      where: 'id = ?',
      whereArgs: [monthId],
    );
    if (updated == 0) {
      throw StateError('Month not found');
    }
  }
}
