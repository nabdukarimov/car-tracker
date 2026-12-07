import 'package:sqflite/sqflite.dart';

import '../models/car.dart';

/// Mashinalarni bazada saqlash va o'qish.
class CarRepository {
  CarRepository(this._db);

  final DatabaseExecutor _db;

  /// Barcha mashinalar, qo'shilish tartibida.
  Future<List<Car>> getAll() async {
    final rows = await _db.query('cars', orderBy: 'id');
    return rows.map(Car.fromMap).toList();
  }

  Future<Car?> getById(int id) async {
    final rows = await _db.query('cars', where: 'id = ?', whereArgs: [id]);
    return rows.isEmpty ? null : Car.fromMap(rows.first);
  }

  /// Yangi mashinani saqlaydi va `id` bilan qaytaradi.
  Future<Car> insert(Car car) async {
    final id = await _db.insert('cars', car.toMap()..remove('id'));
    return car.copyWith(id: id);
  }

  Future<void> update(Car car) async {
    await _db.update('cars', car.toMap(), where: 'id = ?', whereArgs: [car.id]);
  }

  /// Mashinani o'chiradi; xarajatlari baza tomonidan (CASCADE) o'chadi.
  Future<void> delete(int id) async {
    await _db.delete('cars', where: 'id = ?', whereArgs: [id]);
  }
}
