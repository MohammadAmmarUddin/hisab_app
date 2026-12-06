import 'package:sqflite/sqflite.dart';

abstract interface class SettingsRepository {
  Future<Map<String, String>> readAll();

  Future<void> write(String key, String value);
}

class SqliteSettingsRepository implements SettingsRepository {
  SqliteSettingsRepository(this._db);

  final Database _db;

  @override
  Future<Map<String, String>> readAll() async {
    final rows = await _db.query('settings', columns: ['key', 'value']);
    return {
      for (final row in rows) row['key'] as String: row['value'] as String,
    };
  }

  @override
  Future<void> write(String key, String value) async {
    await _db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
