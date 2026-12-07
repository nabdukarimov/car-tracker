import 'dart:io';

import 'package:car_tracker/models/car.dart';
import 'package:car_tracker/models/expense.dart';
import 'package:car_tracker/models/expense_category.dart';
import 'package:car_tracker/models/fuel_type.dart';
import 'package:car_tracker/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  setUpAll(initTestDatabase);

  group('Mashinalar', () {
    late AppState state;

    setUp(() async => state = await AppState.load(await openMemoryDatabase()));
    tearDown(() => state.dispose());

    test('bo\'sh bazada mashina ham, tanlangan mashina ham yo\'q', () {
      expect(state.hasCars, isFalse);
      expect(state.selectedCar, isNull);
      expect(state.expenses, isEmpty);
    });

    test('qo\'shilgan mashina id oladi va tanlangan bo\'ladi', () async {
      final a = await state.addCar(sampleCar());
      final b = await state.addCar(sampleCar(brand: 'BYD', model: 'Song'));

      expect(a.id, isNotNull);
      expect(state.cars, hasLength(2));
      expect(state.selectedCar?.id, b.id);
    });

    test('barcha maydonlar bazadan aynan qaytadi', () async {
      final full = Car(
        brand: 'Kia',
        model: 'K5',
        year: 2023,
        plateNumber: '10B777AA',
        color: 'Oq',
        engineVolume: 2.0,
        vin: 'KNAGT41BBP5123456',
        fuelType: FuelType.hybrid,
        mileage: 32000,
        oilChangeMileage: 30000,
        oilChangeDate: DateTime(2026, 10, 1),
        oilChangeInterval: 10000,
        tiresInstalledDate: DateTime(2025, 11, 15),
        insuranceUntil: DateTime(2027, 3, 1),
        inspectionUntil: DateTime(2027, 6, 30),
      );
      await state.addCar(full);

      final c = state.selectedCar!;
      expect(c.title, 'Kia K5');
      expect(c.color, 'Oq');
      expect(c.engineVolume, 2.0);
      expect(c.vin, 'KNAGT41BBP5123456');
      expect(c.fuelType, FuelType.hybrid);
      expect(c.oilChangeMileage, 30000);
      expect(c.oilChangeDate, DateTime(2026, 10, 1));
      expect(c.oilChangeInterval, 10000);
      expect(c.tiresInstalledDate, DateTime(2025, 11, 15));
      expect(c.insuranceUntil, DateTime(2027, 3, 1));
      expect(c.inspectionUntil, DateTime(2027, 6, 30));
    });

    test('tahrirlangan mashina ro\'yxatda yangilanadi', () async {
      final car = await state.addCar(sampleCar());
      await state.updateCar(car.copyWith(mileage: 90000));
      expect(state.selectedCar?.mileage, 90000);
    });

    test(
      'mashina o\'chirilsa xarajatlari ham o\'chadi va boshqasi tanlanadi',
      () async {
        final a = await state.addCar(sampleCar());
        final b = await state.addCar(sampleCar(brand: 'BYD'));
        await state.addExpense(
          Expense(
            carId: b.id!,
            category: ExpenseCategory.wash,
            amount: 50000,
            date: DateTime(2026, 12, 1),
          ),
        );
        expect(state.expenses, hasLength(1));

        await state.deleteCar(b.id!);

        expect(state.cars.map((c) => c.id), [a.id]);
        expect(state.selectedCar?.id, a.id);
        expect(state.expenses, isEmpty);
      },
    );
  });

  group('Xarajatlar', () {
    late AppState state;
    late Car car;

    setUp(() async {
      state = await AppState.load(await openMemoryDatabase());
      car = await state.addCar(sampleCar());
    });
    tearDown(() => state.dispose());

    Expense expense(DateTime date, {int amount = 100000}) => Expense(
      carId: car.id!,
      category: ExpenseCategory.fuel,
      amount: amount,
      date: date,
    );

    test('yangidan eskiga tartibda qaytadi', () async {
      await state.addExpense(expense(DateTime(2026, 11, 5)));
      await state.addExpense(expense(DateTime(2026, 12, 3)));
      await state.addExpense(expense(DateTime(2026, 10, 20)));

      expect(state.expenses.map((e) => e.date.month), [12, 11, 10]);
    });

    test('kategoriyaga xos maydonlar (details) saqlanadi', () async {
      await state.addExpense(
        Expense(
          carId: car.id!,
          category: ExpenseCategory.fuel,
          amount: 500000,
          date: DateTime(2026, 12, 1),
          mileage: 85400,
          note: 'Toshkent',
          details: const {'quantity': 40.0, 'unitPrice': 12500},
        ),
      );

      final e = state.expenses.single;
      expect(e.mileage, 85400);
      expect(e.note, 'Toshkent');
      expect(e.details['quantity'], 40.0);
      expect(e.details['unitPrice'], 12500);
    });

    test('xarajat tahrirlanadi va o\'chiriladi', () async {
      final saved = await state.addExpense(expense(DateTime(2026, 12, 1)));
      await state.updateExpense(
        Expense(
          id: saved.id,
          carId: car.id!,
          category: ExpenseCategory.repair,
          amount: 750000,
          date: DateTime(2026, 12, 2),
        ),
      );
      expect(state.expenses.single.category, ExpenseCategory.repair);
      expect(state.expenses.single.amount, 750000);

      await state.deleteExpense(saved.id!);
      expect(state.expenses, isEmpty);
    });

    test('moy xarajati mashina holatini ham yangilaydi va saqlaydi', () async {
      await state.addExpense(
        Expense(
          carId: car.id!,
          category: ExpenseCategory.oil,
          amount: 350000,
          date: DateTime(2026, 12, 5),
          mileage: 90000,
        ),
      );

      expect(state.selectedCar?.mileage, 90000);
      expect(state.selectedCar?.oilChangeMileage, 90000);
      expect(state.selectedCar?.oilChangeDate, DateTime(2026, 12, 5));
    });

    test('har mashina faqat o\'z xarajatlarini ko\'radi', () async {
      await state.addExpense(expense(DateTime(2026, 12, 1)));
      final other = await state.addCar(sampleCar(brand: 'BYD'));
      expect(state.selectedCar?.id, other.id);
      expect(state.expenses, isEmpty);

      await state.selectCar(car.id!);
      expect(state.expenses, hasLength(1));
    });
  });

  test('ilova yopib qayta ochilganda ma\'lumot va tanlov saqlanadi', () async {
    final dir = await Directory.systemTemp.createTemp('car_tracker_test');
    final path = '${dir.path}/app.db';
    addTearDown(() => dir.delete(recursive: true));

    // 1-ochilish: ikki mashina, ikkinchisiga xarajat, birinchisi tanlanadi.
    var state = await AppState.load(await openFileDatabase(path));
    final a = await state.addCar(sampleCar());
    final b = await state.addCar(sampleCar(brand: 'BYD', model: 'Song'));
    await state.addExpense(
      Expense(
        carId: b.id!,
        category: ExpenseCategory.oil,
        amount: 350000,
        date: DateTime(2026, 12, 5),
        mileage: 85000,
      ),
    );
    await state.selectCar(a.id!);
    state.dispose();
    await Future<void>.delayed(Duration.zero); // baza yopilishini kutish

    // 2-ochilish: hammasi joyida.
    state = await AppState.load(await openFileDatabase(path));
    addTearDown(state.dispose);
    expect(state.cars.map((c) => c.title), ['Chevrolet Cobalt', 'BYD Song']);
    expect(state.selectedCar?.id, a.id);

    await state.selectCar(b.id!);
    expect(state.expenses.single.amount, 350000);
    // Moy xarajati mashinaga yozgan o'zgarish ham bazada saqlangan.
    expect(state.selectedCar?.oilChangeDate, DateTime(2026, 12, 5));
  });

  test('tahrirlangan va o\'chirilgan xarajat qayta ochilganda ham shunday '
      '(US-1.6)', () async {
    final dir = await Directory.systemTemp.createTemp('car_tracker_test');
    final path = '${dir.path}/app.db';
    addTearDown(() => dir.delete(recursive: true));

    var state = await AppState.load(await openFileDatabase(path));
    final car = await state.addCar(sampleCar());
    Expense make(ExpenseCategory c, int sum) => Expense(
      carId: car.id!,
      category: c,
      amount: sum,
      date: DateTime(2026, 12, 1),
      details: c == ExpenseCategory.repair ? {'work': 'Tormoz'} : const {},
    );
    final repair = await state.addExpense(make(ExpenseCategory.repair, 500000));
    final wash = await state.addExpense(make(ExpenseCategory.wash, 50000));

    await state.updateExpense(
      Expense(
        id: repair.id,
        carId: car.id!,
        category: ExpenseCategory.repair,
        amount: 650000,
        date: DateTime(2026, 12, 2),
        note: 'Kolodka',
        details: {'work': 'Tormoz kolodkasi'},
      ),
    );
    await state.deleteExpense(wash.id!);
    state.dispose();
    await Future<void>.delayed(Duration.zero);

    state = await AppState.load(await openFileDatabase(path));
    addTearDown(state.dispose);
    final e = state.expenses.single;
    expect(e.id, repair.id);
    expect(e.amount, 650000);
    expect(e.date, DateTime(2026, 12, 2));
    expect(e.note, 'Kolodka');
    expect(e.details['work'], 'Tormoz kolodkasi');
  });
}
