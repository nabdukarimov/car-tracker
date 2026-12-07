import 'package:car_tracker/models/car.dart';
import 'package:car_tracker/models/expense.dart';
import 'package:car_tracker/models/expense_category.dart';
import 'package:car_tracker/models/fuel_type.dart';
import 'package:car_tracker/theme/status_colors.dart';
import 'package:car_tracker/utils/calculations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Car car({
    int mileage = 85000,
    int? oilAt = 80000,
    int interval = 8000,
    FuelType fuel = FuelType.petrol,
  }) => Car(
    brand: 'Chevrolet',
    model: 'Cobalt',
    year: 2021,
    plateNumber: '01A123BC',
    fuelType: fuel,
    mileage: mileage,
    oilChangeMileage: oilAt,
    oilChangeInterval: interval,
  );

  group('Moygacha qolgan km', () {
    test('formula: oxirgi + oraliq − hozirgi', () {
      // 80 000 + 8 000 − 85 000 = 3 000
      expect(oilKmLeft(car()), 3000);
      expect(oilLevel(3000), StatusLevel.good);
    });

    test('1 000 km va undan kam — yaqinlashmoqda', () {
      expect(oilKmLeft(car(mileage: 87000)), 1000);
      expect(oilLevel(1000), StatusLevel.warning);
      expect(oilLevel(1001), StatusLevel.good);
    });

    test('500 km dan kam — ogohlantirish (US-1.5)', () {
      expect(needsOilAlert(499), isTrue);
      expect(needsOilAlert(500), isFalse);
      expect(needsOilAlert(null), isFalse);
    });

    test('o\'tib ketgan — manfiy va muddati o\'tgan', () {
      expect(oilKmLeft(car(mileage: 88500)), -500);
      expect(oilLevel(-500), StatusLevel.overdue);
      expect(oilLevel(0), StatusLevel.overdue);
      expect(needsOilAlert(-500), isTrue);
    });

    test('elektr mashina yoki kiritilmagan ma\'lumot — null', () {
      expect(oilKmLeft(car(fuel: FuelType.electric)), isNull);
      expect(oilKmLeft(car(oilAt: null)), isNull);
      expect(oilLevel(null), StatusLevel.unknown);
    });
  });

  group('Hujjatgacha qolgan kun', () {
    final today = DateTime(2026, 12, 7);

    test('kunlar soni va darajasi', () {
      expect(daysLeft(DateTime(2027, 1, 6), today), 30);
      expect(documentLevel(30), StatusLevel.warning);
      expect(daysLeft(DateTime(2027, 1, 7), today), 31);
      expect(documentLevel(31), StatusLevel.good);
      expect(daysLeft(DateTime(2026, 12, 7), today), 0);
      expect(documentLevel(0), StatusLevel.warning);
      expect(daysLeft(DateTime(2026, 12, 4), today), -3);
      expect(documentLevel(-3), StatusLevel.overdue);
      expect(daysLeft(null, today), isNull);
      expect(documentLevel(null), StatusLevel.unknown);
    });

    test('yozgi vaqtga o\'tish kunlarni buzmaydi', () {
      expect(daysLeft(DateTime(2026, 4, 1), DateTime(2026, 3, 1)), 31);
    });

    test('matn', () {
      expect(describeDaysLeft(12), '12 kun qoldi');
      expect(describeDaysLeft(0), 'Bugun tugaydi');
      expect(describeDaysLeft(-3), '3 kun o\'tdi');
    });
  });

  test('balon qo\'yilganiga qancha bo\'lgani', () {
    final today = DateTime(2026, 12, 7);
    expect(describeAge(DateTime(2026, 12, 7), today), 'Bugun');
    expect(describeAge(DateTime(2026, 11, 20), today), '17 kun');
    expect(describeAge(DateTime(2026, 7, 7), today), '5 oy');
    expect(describeAge(DateTime(2026, 7, 8), today), '4 oy');
    expect(describeAge(DateTime(2025, 12, 7), today), '1 yil');
    expect(describeAge(DateTime(2024, 9, 1), today), '2 yil 3 oy');
  });

  test('shu oydagi jami faqat joriy kalendar oyini qo\'shadi (US-1.4)', () {
    Expense e(DateTime d, int sum) =>
        Expense(carId: 1, category: ExpenseCategory.fuel, amount: sum, date: d);
    final list = [
      e(DateTime(2026, 12, 7), 200000),
      e(DateTime(2026, 12, 1), 50000),
      e(DateTime(2026, 11, 30), 700000),
      e(DateTime(2025, 12, 15), 900000), // o'tgan yilning dekabri
    ];
    expect(monthTotal(list, DateTime(2026, 12, 7)), 250000);
    expect(monthTotal(const [], DateTime(2026, 12, 7)), 0);
  });
}
