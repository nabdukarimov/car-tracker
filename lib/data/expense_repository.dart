import 'package:sqflite/sqflite.dart';

import '../models/expense.dart';

/// Xarajatlarni bazada saqlash va o'qish.
class ExpenseRepository {
  ExpenseRepository(this._db);

  final DatabaseExecutor _db;

  /// Mashinaning barcha xarajatlari: yangidan eskiga.
  /// Bir kundagi xarajatlar ichida oxirgi qo'shilgani tepada.
  Future<List<Expense>> forCar(int carId) async {
    final rows = await _db.query(
      'expenses',
      where: 'car_id = ?',
      whereArgs: [carId],
      orderBy: 'date DESC, id DESC',
    );
    return rows.map(Expense.fromMap).toList();
  }

  /// Mashina xarajatlari soni (o'chirishdan oldin ogohlantirish uchun).
  Future<int> countForCar(int carId) async {
    final rows = await _db.rawQuery(
      'SELECT COUNT(*) AS n FROM expenses WHERE car_id = ?',
      [carId],
    );
    return rows.first['n'] as int;
  }

  Future<Expense> insert(Expense e) async {
    final id = await _db.insert('expenses', e.toMap()..remove('id'));
    return e.copyWith(id: id);
  }

  Future<void> update(Expense e) async {
    await _db.update('expenses', e.toMap(), where: 'id = ?', whereArgs: [e.id]);
  }

  Future<void> delete(int id) async {
    await _db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }
}
