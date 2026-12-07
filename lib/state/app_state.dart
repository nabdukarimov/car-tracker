import 'package:flutter/foundation.dart';

import '../data/app_database.dart';
import '../data/car_repository.dart';
import '../data/expense_repository.dart';
import '../data/settings_repository.dart';
import '../models/car.dart';
import '../models/expense.dart';
import '../utils/car_updates.dart';

/// Ilovaning umumiy holati: mashinalar, tanlangan mashina va uning
/// xarajatlari. Ekranlar shu yerdan o'qiydi va o'zgarishni shu orqali
/// qiladi; har o'zgarishdan keyin bog'langan ekranlar qayta chiziladi.
///
/// Qoida: avval bazaga yoziladi, muvaffaqiyatli bo'lsa xotiradagi
/// ro'yxat yangilanadi — ekran va baza hech qachon ajralib qolmaydi.
class AppState extends ChangeNotifier {
  AppState._(this._database)
    : _cars = CarRepository(_database.db),
      _expenses = ExpenseRepository(_database.db),
      _settings = SettingsRepository(_database.db);

  final AppDatabase _database;
  final CarRepository _cars;
  final ExpenseRepository _expenses;
  final SettingsRepository _settings;

  List<Car> _carList = const [];
  int? _selectedCarId;
  List<Expense> _expenseList = const [];

  /// Bazani o'qib, tayyor holatni qaytaradi. Ilova ishga tushganda
  /// bir marta chaqiriladi.
  static Future<AppState> load(AppDatabase database) async {
    final state = AppState._(database);
    state._carList = await state._cars.getAll();
    final saved = int.tryParse(
      await state._settings.get(SettingsRepository.selectedCarKey) ?? '',
    );
    // Saqlangan mashina o'chirilgan bo'lishi mumkin — unda birinchisi.
    state._selectedCarId = state._carList.any((c) => c.id == saved)
        ? saved
        : state._carList.firstOrNull?.id;
    await state._reloadExpenses();
    return state;
  }

  // ---- O'qish ----

  List<Car> get cars => List.unmodifiable(_carList);

  bool get hasCars => _carList.isNotEmpty;

  Car? get selectedCar =>
      _carList.where((c) => c.id == _selectedCarId).firstOrNull;

  /// Tanlangan mashina xarajatlari, yangidan eskiga.
  List<Expense> get expenses => List.unmodifiable(_expenseList);

  /// Mashinaning xarajatlari soni (tanlanmagan mashina uchun ham).
  Future<int> expenseCountFor(int carId) => _expenses.countForCar(carId);

  // ---- Mashinalar ----

  /// Yangi mashinani saqlaydi va uni tanlangan qiladi.
  Future<Car> addCar(Car car) async {
    final saved = await _cars.insert(car);
    _carList = [..._carList, saved];
    await _select(saved.id);
    notifyListeners();
    return saved;
  }

  Future<void> updateCar(Car car) async {
    await _cars.update(car);
    _carList = [for (final c in _carList) c.id == car.id ? car : c];
    notifyListeners();
  }

  /// Mashinani va uning barcha xarajatlarini o'chiradi.
  Future<void> deleteCar(int id) async {
    await _cars.delete(id);
    _carList = _carList.where((c) => c.id != id).toList();
    if (_selectedCarId == id) {
      await _select(_carList.firstOrNull?.id);
    }
    notifyListeners();
  }

  Future<void> selectCar(int id) async {
    if (id == _selectedCarId) return;
    await _select(id);
    notifyListeners();
  }

  Future<void> _select(int? id) async {
    _selectedCarId = id;
    await _settings.set(SettingsRepository.selectedCarKey, id?.toString());
    await _reloadExpenses();
  }

  // ---- Xarajatlar ----

  /// Xarajatni saqlaydi va mashina ma'lumotini unga qarab yangilaydi
  /// (probeg, moy, balon, sug'urta, texosmotr — `applyExpense`).
  /// Ikkalasi bitta tranzaksiyada: yo ikkalasi yoziladi, yo hech biri.
  Future<Expense> addExpense(Expense expense) =>
      _saveExpense(expense, (repo) => repo.insert(expense));

  Future<void> updateExpense(Expense expense) =>
      _saveExpense(expense, (repo) async {
        await repo.update(expense);
        return expense;
      });

  Future<Expense> _saveExpense(
    Expense expense,
    Future<Expense> Function(ExpenseRepository repo) write,
  ) async {
    final car = _carList.where((c) => c.id == expense.carId).firstOrNull;
    final updated = car == null ? null : applyExpense(car, expense);
    final carChanged = updated != null && !identical(updated, car);

    final saved = await _database.db.transaction((txn) async {
      final result = await write(ExpenseRepository(txn));
      if (carChanged) await CarRepository(txn).update(updated);
      return result;
    });

    if (carChanged) {
      _carList = [for (final c in _carList) c.id == updated.id ? updated : c];
    }
    await _reloadExpenses();
    notifyListeners();
    return saved;
  }

  Future<void> deleteExpense(int id) async {
    await _expenses.delete(id);
    await _reloadExpenses();
    notifyListeners();
  }

  Future<void> _reloadExpenses() async {
    final id = _selectedCarId;
    _expenseList = id == null ? const [] : await _expenses.forCar(id);
  }

  @override
  void dispose() {
    _database.close();
    super.dispose();
  }
}
