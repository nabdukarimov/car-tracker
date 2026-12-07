import 'package:intl/intl.dart';

import '../models/db_date.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';
import '../models/expense_fields.dart';
import '../models/fuel_type.dart';
import 'formatters.dart';

/// Xarajatlar ro'yxati uchun sof funksiyalar: filtr, oylar bo'yicha
/// guruhlash, jami va qisqa tavsif. Ekran faqat natijani chizadi.

/// Davr filtri.
enum ExpensePeriod {
  thisMonth('Shu oy'),
  last3Months('3 oy'),
  thisYear('Shu yil'),
  all('Hammasi');

  const ExpensePeriod(this.label);

  final String label;

  /// Davrning birinchi kuni ([now]ga nisbatan); `all` uchun `null`.
  DateTime? start(DateTime now) => switch (this) {
    thisMonth => DateTime(now.year, now.month),
    // Joriy oy va undan oldingi ikki oy.
    last3Months => DateTime(now.year, now.month - 2),
    thisYear => DateTime(now.year),
    all => null,
  };
}

/// Ro'yxat filtri: davr va kategoriyalar (bo'sh to'plam — barchasi).
class ExpenseFilter {
  const ExpenseFilter({
    this.period = ExpensePeriod.all,
    this.categories = const {},
  });

  final ExpensePeriod period;
  final Set<ExpenseCategory> categories;

  bool get isActive => period != ExpensePeriod.all || categories.isNotEmpty;

  bool matches(Expense e, DateTime now) {
    final from = period.start(now);
    if (from != null && e.date.isBefore(from)) return false;
    return categories.isEmpty || categories.contains(e.category);
  }

  List<Expense> apply(List<Expense> expenses, DateTime now) =>
      expenses.where((e) => matches(e, now)).toList();

  ExpenseFilter copyWith({
    ExpensePeriod? period,
    Set<ExpenseCategory>? categories,
  }) => ExpenseFilter(
    period: period ?? this.period,
    categories: categories ?? this.categories,
  );
}

/// Bir oyning xarajatlari.
class MonthGroup {
  const MonthGroup(this.month, this.expenses);

  /// Oyning birinchi kuni.
  final DateTime month;
  final List<Expense> expenses;

  int get total => totalOf(expenses);
}

int totalOf(Iterable<Expense> expenses) =>
    expenses.fold(0, (sum, e) => sum + e.amount);

/// Yangidan eskiga tartiblangan xarajatlarni oylar bo'yicha guruhlaydi;
/// tartib saqlanadi.
List<MonthGroup> groupByMonth(List<Expense> expenses) {
  final groups = <MonthGroup>[];
  for (final e in expenses) {
    final month = DateTime(e.date.year, e.date.month);
    if (groups.isEmpty || groups.last.month != month) {
      groups.add(MonthGroup(month, []));
    }
    groups.last.expenses.add(e);
  }
  return groups;
}

/// «dekabr 2026» → «Dekabr 2026».
String formatMonth(DateTime month) {
  final s = DateFormat('LLLL yyyy', 'uz').format(month);
  return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

/// Ro'yxat qatoridagi qisqa tavsif: kategoriyaga xos ma'lumot va izoh.
/// Masalan yoqilg'ida «42.5 litr × 12 600 so'm», ta'mirda bajarilgan ish.
String expenseSummary(Expense e, FuelType fuel) {
  final parts = <String>[];
  final d = e.details;

  if (e.category == ExpenseCategory.fuel) {
    final q = d[DetailKeys.quantity] as num?;
    final p = d[DetailKeys.unitPrice] as num?;
    if (q != null) {
      final qty = q == q.roundToDouble() ? '${q.toInt()}' : '$q';
      parts.add(
        p == null
            ? '$qty ${fuel.unit}'
            : '$qty ${fuel.unit} × ${formatSum(p.toInt())}',
      );
    }
  } else {
    for (final f in e.category.fields(fuel)) {
      final v = d[f.key];
      if (v == null) continue;
      parts.add(switch (f.kind) {
        DetailKind.flag => f.label,
        DetailKind.date => '${f.label}: ${formatDate(decodeDate(v as String))}',
        DetailKind.integer =>
          '${formatNumber(v as num)}${f.suffix == null ? '' : ' ${f.suffix}'}',
        _ => '$v${f.suffix == null ? '' : ' ${f.suffix}'}',
      });
    }
  }
  if (e.mileage != null) parts.add(formatKm(e.mileage!));
  if (e.note != null) parts.add(e.note!);
  return parts.join(' · ');
}
