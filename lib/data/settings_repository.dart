import 'package:sqflite/sqflite.dart';

/// Kichik kalit-qiymat sozlamalari (masalan, tanlangan mashina).
class SettingsRepository {
  SettingsRepository(this._db);

  final DatabaseExecutor _db;

  static const selectedCarKey = 'selected_car_id';

  Future<String?> get(String key) async {
    final rows = await _db.query(
      'settings',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [key],
    );
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> set(String key, String? value) async {
    if (value == null) {
      await _db.delete('settings', where: 'key = ?', whereArgs: [key]);
      return;
    }
    await _db.insert('settings', {
      'key': key,
      'value': value,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
