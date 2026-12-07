import 'package:car_tracker/models/expense.dart';
import 'package:car_tracker/models/expense_category.dart';
import 'package:car_tracker/models/fuel_type.dart';
import 'package:car_tracker/utils/expense_list.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('uz'));

  final now = DateTime(2026, 12, 7);

  Expense e(
    int y,
    int m,
    int d, {
    ExpenseCategory c = ExpenseCategory.fuel,
    int amount = 100000,
    Map<String, Object?> details = const {},
    int? mileage,
    String? note,
  }) => Expense(
    carId: 1,
    category: c,
    amount: amount,
    date: DateTime(y, m, d),
    details: details,
    mileage: mileage,
    note: note,
  );

  // Yangidan eskiga, xuddi bazadan kelgandek.
  final list = [
    e(2026, 12, 5, amount: 200000),
    e(2026, 12, 1, c: ExpenseCategory.wash, amount: 50000),
    e(2026, 11, 20, c: ExpenseCategory.oil, amount: 350000),
    e(2026, 10, 1),
    e(2026, 3, 15, c: ExpenseCategory.wash),
    e(2025, 12, 31),
  ];

  group('Davr filtri', () {
    test('shu oy — faqat dekabr 2026', () {
      final r = const ExpenseFilter(
        period: ExpensePeriod.thisMonth,
      ).apply(list, now);
      expect(r, hasLength(2));
      expect(totalOf(r), 250000);
    });

    test('3 oy — oktyabrdan boshlab', () {
      final r = const ExpenseFilter(
        period: ExpensePeriod.last3Months,
      ).apply(list, now);
      expect(r.map((x) => x.date.month), [12, 12, 11, 10]);
    });

    test('3 oy yil boshida o\'tgan yilga o\'tadi', () {
      expect(
        ExpensePeriod.last3Months.start(DateTime(2027, 1, 10)),
        DateTime(2026, 11),
      );
    });

    test('shu yil — o\'tgan yil yozuvi kirmaydi', () {
      final r = const ExpenseFilter(
        period: ExpensePeriod.thisYear,
      ).apply(list, now);
      expect(r, hasLength(5));
    });

    test('hammasi', () {
      expect(const ExpenseFilter().apply(list, now), hasLength(6));
      expect(const ExpenseFilter().isActive, isFalse);
    });
  });

  test('kategoriya filtri davr bilan birga ishlaydi', () {
    const f = ExpenseFilter(
      period: ExpensePeriod.thisYear,
      categories: {ExpenseCategory.wash, ExpenseCategory.oil},
    );
    final r = f.apply(list, now);
    expect(r.map((x) => x.category), [
      ExpenseCategory.wash,
      ExpenseCategory.oil,
      ExpenseCategory.wash,
    ]);
    expect(f.isActive, isTrue);
  });

  test('oylar bo\'yicha guruhlash tartibni va jamini saqlaydi', () {
    final groups = groupByMonth(list);
    expect(groups.map((g) => g.month), [
      DateTime(2026, 12),
      DateTime(2026, 11),
      DateTime(2026, 10),
      DateTime(2026, 3),
      DateTime(2025, 12),
    ]);
    expect(groups.first.total, 250000);
    expect(groups.first.expenses, hasLength(2));
    expect(formatMonth(DateTime(2026, 12)), 'Dekabr 2026');
  });

  test('qisqa tavsif', () {
    expect(
      expenseSummary(
        e(
          2026,
          12,
          1,
          details: {'quantity': 42.5, 'unitPrice': 12600},
          mileage: 86100,
        ),
        FuelType.petrol,
      ),
      '42.5 litr × 12 600 so\'m · 86 100 km',
    );
    expect(
      expenseSummary(
        e(
          2026,
          12,
          1,
          c: ExpenseCategory.insurance,
          details: {'insuranceType': 'OSAGO', 'until': '2027-12-07'},
        ),
        FuelType.petrol,
      ),
      'OSAGO · Sug\'urta tugash sanasi: 07.12.2027',
    );
    expect(
      expenseSummary(
        e(
          2026,
          12,
          1,
          c: ExpenseCategory.oil,
          details: {'filterChanged': true},
          note: 'Servis',
        ),
        FuelType.petrol,
      ),
      'Moy filtri ham almashtirildi · Servis',
    );
  });
}
