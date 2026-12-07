import 'package:intl/intl.dart';

import '../models/expense.dart';
import '../models/expense_category.dart';
import 'expense_list.dart';

/// Statistika bo'limi uchun sof funksiyalar. Davr filtri Xarajatlar
/// bo'limidagi `ExpenseFilter` bilan bir xil — ikki bo'limdagi jami
/// summalar doim mos keladi.

/// Statistikada tanlanadigan davrlar.
const statsPeriods = [
  ExpensePeriod.thisMonth,
  ExpensePeriod.thisYear,
  ExpensePeriod.all,
];

/// Bitta kategoriyaning ulushi.
class CategoryShare {
  const CategoryShare({
    required this.category,
    required this.total,
    required this.count,
    required this.percent,
  });

  final ExpenseCategory category;
  final int total;
  final int count;

  /// 0…100.
  final double percent;
}

/// Kategoriyalar bo'yicha taqsimot, kattasidan kichigiga.
/// Teng summalarda kategoriya tartibi saqlanadi.
List<CategoryShare> categoryBreakdown(Iterable<Expense> expenses) {
  final totals = <ExpenseCategory, int>{};
  final counts = <ExpenseCategory, int>{};
  for (final e in expenses) {
    totals[e.category] = (totals[e.category] ?? 0) + e.amount;
    counts[e.category] = (counts[e.category] ?? 0) + 1;
  }
  final sum = totals.values.fold(0, (a, b) => a + b);
  final shares = [
    for (final c in ExpenseCategory.values)
      if (totals[c] != null)
        CategoryShare(
          category: c,
          total: totals[c]!,
          count: counts[c]!,
          percent: sum == 0 ? 0 : totals[c]! * 100 / sum,
        ),
  ];
  // List.sort barqaror emas — teng summalarda kategoriya tartibi bilan.
  shares.sort((a, b) {
    final byTotal = b.total.compareTo(a.total);
    return byTotal != 0
        ? byTotal
        : a.category.index.compareTo(b.category.index);
  });
  return shares;
}

/// «42 %», 1 % dan kichik ulush — «<1 %».
String formatPercent(double percent) {
  if (percent > 0 && percent < 1) return '<1 %';
  return '${percent.round()} %';
}

/// Bitta oyning jami summasi.
class MonthTotal {
  const MonthTotal(this.month, this.total);

  /// Oyning birinchi kuni.
  final DateTime month;
  final int total;
}

/// Oxirgi [count] oy (joriy oy bilan), eskisidan yangisiga. Xarajat
/// bo'lmagan oy ham 0 bilan qatnashadi — diagrammada bo'sh joy qolmaydi.
List<MonthTotal> lastMonths(
  Iterable<Expense> expenses,
  DateTime now, {
  int count = 6,
}) {
  final months = [
    for (var i = count - 1; i >= 0; i--) DateTime(now.year, now.month - i),
  ];
  final totals = {for (final m in months) m: 0};
  for (final e in expenses) {
    final m = DateTime(e.date.year, e.date.month);
    if (totals.containsKey(m)) totals[m] = totals[m]! + e.amount;
  }
  return [for (final m in months) MonthTotal(m, totals[m]!)];
}

/// Diagramma o'qi uchun qisqa summa: 850 000 → «850 ming»,
/// 1 250 000 → «1,3 mln».
String formatCompactSum(int sum) {
  // 999 600 «1000 ming» emas, «1 mln» bo'lsin.
  if (sum >= 999500) {
    // Bir kasr xonagacha yaxlitlanadi; «1,0» emas, «1».
    final tenths = (sum / 100000).round();
    final text = tenths % 10 == 0 || tenths >= 100
        ? '${(tenths / 10).round()}'
        : '${tenths ~/ 10},${tenths % 10}';
    return '$text mln';
  }
  if (sum >= 1000) return '${(sum / 1000).round()} ming';
  return '$sum';
}

/// Oyning qisqa nomi: «Dek».
String formatShortMonth(DateTime month) {
  final s = DateFormat('LLL', 'uz').format(month);
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
