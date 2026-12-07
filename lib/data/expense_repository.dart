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
