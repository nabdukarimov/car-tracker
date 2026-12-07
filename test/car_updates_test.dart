import 'package:car_tracker/models/car.dart';
import 'package:car_tracker/models/expense.dart';
import 'package:car_tracker/models/expense_category.dart';
import 'package:car_tracker/models/expense_fields.dart';
import 'package:car_tracker/models/fuel_type.dart';
import 'package:car_tracker/utils/car_updates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final car = Car(
    id: 1,
    brand: 'Chevrolet',
    model: 'Cobalt',
    year: 2021,
    plateNumber: '01A123BC',
    fuelType: FuelType.petrol,
    mileage: 85000,
    oilChangeMileage: 80000,
    oilChangeDate: DateTime(2026, 9, 1),
    insuranceUntil: DateTime(2027, 1, 10),
  );

  Expense expense(
    ExpenseCategory c, {
    int? mileage,
    DateTime? date,
    Map<String, Object?> details = const {},
  }) => Expense(
    carId: 1,
    category: c,
    amount: 100000,
    date: date ?? DateTime(2026, 12, 7),
    mileage: mileage,
    details: details,
  );

  test('o\'zgarish bo\'lmasa aynan o\'sha obyekt qaytadi', () {
    expect(
      identical(applyExpense(car, expense(ExpenseCategory.wash)), car),
      isTrue,
    );
    // Kichikroq probeg mashinani orqaga qaytarmaydi.
    final older = expense(ExpenseCategory.fuel, mileage: 84000);
    expect(identical(applyExpense(car, older), car), isTrue);
  });

  test('kattaroq probeg mashina probegini yangilaydi', () {
    final after = applyExpense(
      car,
      expense(ExpenseCategory.fuel, mileage: 86200),
    );
    expect(after.mileage, 86200);
    expect(describeCarChanges(car, after), ['probeg']);
  });

  test('moy xarajati moy probegi va sanasini yangilaydi', () {
    final after = applyExpense(
      car,
      expense(ExpenseCategory.oil, mileage: 88000),
    );
    expect(after.oilChangeMileage, 88000);
    expect(after.oilChangeDate, DateTime(2026, 12, 7));
    expect(after.mileage, 88000);
    expect(describeCarChanges(car, after), ['probeg', 'moy ma\'lumoti']);
  });

  test('eskiroq moy yozuvi oxirgi moy ma\'lumotini buzmaydi', () {
    final after = applyExpense(
      car,
      expense(ExpenseCategory.oil, mileage: 70000),
    );
    expect(after.oilChangeMileage, 80000);
    expect(after.oilChangeDate, DateTime(2026, 9, 1));
  });

  test('elektr mashinada moy holati yangilanmaydi', () {
    final ev = Car(
      id: 2,
      brand: 'BYD',
      model: 'Song',
      year: 2024,
      plateNumber: '01E555EV',
      fuelType: FuelType.electric,
      mileage: 1000,
    );
    final after = applyExpense(ev, expense(ExpenseCategory.oil, mileage: 1000));
    expect(after.oilChangeMileage, isNull);
  });

  test('balon sanasi faqat «yangi balon» belgisi bilan yangilanadi', () {
    final without = applyExpense(car, expense(ExpenseCategory.tires));
    expect(without.tiresInstalledDate, isNull);

    final with_ = applyExpense(
      car,
      expense(ExpenseCategory.tires, details: {DetailKeys.newTires: true}),
    );
    expect(with_.tiresInstalledDate, DateTime(2026, 12, 7));
  });

  test('sug\'urta va texosmotr muddati faqat oldinga suriladi', () {
    final later = applyExpense(
      car,
      expense(
        ExpenseCategory.insurance,
        details: {DetailKeys.insuranceUntil: '2027-12-07'},
      ),
    );
    expect(later.insuranceUntil, DateTime(2027, 12, 7));

    final earlier = applyExpense(
      car,
      expense(
        ExpenseCategory.insurance,
        details: {DetailKeys.insuranceUntil: '2026-01-01'},
      ),
    );
    expect(earlier.insuranceUntil, DateTime(2027, 1, 10));

    final inspection = applyExpense(
      car,
      expense(
        ExpenseCategory.inspection,
        details: {DetailKeys.inspectionNext: '2027-06-01'},
      ),
    );
    expect(inspection.inspectionUntil, DateTime(2027, 6, 1));
    expect(describeCarChanges(car, inspection), ['texosmotr muddati']);
  });

  test('har kategoriyaning o\'z maydonlari bor, kalitlar takrorlanmaydi', () {
    for (final c in ExpenseCategory.values) {
      final keys = c.fields(FuelType.petrol).map((f) => f.key).toList();
      expect(keys.toSet(), hasLength(keys.length), reason: c.name);
    }
    // Yoqilg'i birligi mashina turiga bog'liq.
    final ev = ExpenseCategory.fuel.fields(FuelType.electric).first;
    expect(ev.suffix, 'kVt·soat');
  });
}
