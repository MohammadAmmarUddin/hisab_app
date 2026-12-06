import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const _fileName = 'hisab.sqlite';

  static Future<AppDatabase> open() async {
    final path = p.join(await getDatabasesPath(), _fileName);
    final database = await openDatabase(
      path,
      version: 1,
      singleInstance: true,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createSchema,
    );
    return AppDatabase._(database);
  }

  static Future<void> _createSchema(Database db, int version) async {
    final batch = db.batch()
      ..execute('''
        CREATE TABLE months (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          year INTEGER NOT NULL,
          month INTEGER NOT NULL,
          salary_minor INTEGER NOT NULL DEFAULT 0
            CHECK (salary_minor >= 0),
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          UNIQUE (year, month)
        )
      ''')
      ..execute('''
        CREATE TABLE expenses (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          month_id INTEGER NOT NULL
            REFERENCES months (id) ON DELETE CASCADE,
          amount_minor INTEGER NOT NULL
            CHECK (amount_minor > 0),
          note TEXT NOT NULL,
          date TEXT NOT NULL
            CHECK (date GLOB '[0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]'),
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL
        )
      ''')
      ..execute('''
        CREATE INDEX idx_expenses_month_date
          ON expenses (month_id, date DESC, id DESC)
      ''')
      ..execute('''
        CREATE TABLE settings (
          key TEXT PRIMARY KEY,
          value TEXT NOT NULL
        )
      ''');

    await batch.commit(noResult: true);
  }
}
