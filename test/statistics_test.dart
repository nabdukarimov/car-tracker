import 'package:car_tracker/models/expense.dart';
import 'package:car_tracker/models/expense_category.dart';
import 'package:car_tracker/utils/statistics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() => initializeDateFormatting('uz'));

  Expense e(ExpenseCategory c, int sum, DateTime d) =>
      Expense(carId: 1, category: c, amount: sum, date: d);

  test('kategoriyalar bo\'yicha taqsimot: summa, soni, foiz', () {
    final list = [
      e(ExpenseCategory.fuel, 300000, DateTime(2026, 12, 5)),
      e(ExpenseCategory.fuel, 200000, DateTime(2026, 12, 1)),
      e(ExpenseCategory.repair, 400000, DateTime(2026, 11, 1)),
      e(ExpenseCategory.wash, 100000, DateTime(2026, 10, 1)),
    ];
    final shares = categoryBreakdown(list);

    expect(shares.map((s) => s.category), [
      ExpenseCategory.fuel,
      ExpenseCategory.repair,
      ExpenseCategory.wash,
    ]);
    expect(shares.first.total, 500000);
    expect(shares.first.count, 2);
    expect(shares.map((s) => s.percent), [50, 40, 10]);
    // Foizlar yig'indisi 100, summalar yig'indisi jami bilan teng.
    expect(shares.fold<double>(0, (a, s) => a + s.percent), 100);
    expect(shares.fold<int>(0, (a, s) => a + s.total), 1000000);
    expect(categoryBreakdown(const []), isEmpty);
  });

  test('teng summalarda kategoriya tartibi saqlanadi', () {
    final shares = categoryBreakdown([
      e(ExpenseCategory.wash, 100, DateTime(2026, 12, 1)),
      e(ExpenseCategory.fuel, 100, DateTime(2026, 12, 1)),
    ]);
    expect(shares.map((s) => s.category), [
      ExpenseCategory.fuel,
      ExpenseCategory.wash,
    ]);
  });

  test('foiz matni', () {
    expect(formatPercent(42.4), '42 %');
    expect(formatPercent(0.3), '<1 %');
    expect(formatPercent(100), '100 %');
  });

  test('oxirgi 6 oy: bo\'sh oylar 0, eski yozuvlar kirmaydi', () {
    final now = DateTime(2026, 3, 15);
    final months = lastMonths([
      e(ExpenseCategory.fuel, 200000, DateTime(2026, 3, 1)),
      e(ExpenseCategory.fuel, 100000, DateTime(2026, 3, 10)),
      e(ExpenseCategory.oil, 350000, DateTime(2025, 12, 31)),
      e(ExpenseCategory.oil, 999000, DateTime(2025, 9, 30)), // 7 oy oldin
    ], now);

    expect(months.map((m) => m.month), [
      DateTime(2025, 10),
      DateTime(2025, 11),
      DateTime(2025, 12),
      DateTime(2026, 1),
      DateTime(2026, 2),
      DateTime(2026, 3),
    ]);
    expect(months.map((m) => m.total), [0, 0, 350000, 0, 0, 300000]);
  });

  test('qisqa summa va oy nomi', () {
    expect(formatCompactSum(850000), '850 ming');
    expect(formatCompactSum(1250000), '1,3 mln');
    expect(formatCompactSum(2000000), '2 mln');
    expect(formatCompactSum(1030500), '1 mln');
    expect(formatCompactSum(1960000), '2 mln');
    expect(formatCompactSum(12400000), '12 mln');
    expect(formatCompactSum(999600), '1 mln');
    expect(formatCompactSum(500), '500');
    expect(formatShortMonth(DateTime(2026, 12)), isNotEmpty);
  });
}
