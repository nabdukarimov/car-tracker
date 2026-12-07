import 'dart:convert';

import 'db_date.dart';
import 'expense_category.dart';

/// Bitta xarajat yozuvi.
///
/// Barcha kategoriyalar uchun umumiy maydonlar alohida ustunlarda
/// (statistika va saralash shular bo'yicha), kategoriyaga xos maydonlar
/// esa `details` ichida (bazada JSON matn).
class Expense {
  const Expense({
    this.id,
    required this.carId,
    required this.category,
    required this.amount,
    required this.date,
    this.mileage,
    this.note,
    this.details = const {},
  });

  final int? id;
  final int carId;
  final ExpenseCategory category;

  /// Summa, so'mda (butun son — kasr yaxlitlash xatolari bo'lmasligi uchun).
  final int amount;

  /// Xarajat kuni (vaqtsiz).
  final DateTime date;

  /// Xarajat paytidagi probeg, km (ixtiyoriy; moyda majburiy).
  final int? mileage;
  final String? note;

  /// Kategoriyaga xos maydonlar, masalan yoqilg'ida
  /// `{'quantity': 40.0, 'unitPrice': 12500}`.
  final Map<String, Object?> details;

  Expense copyWith({int? id}) => Expense(
    id: id ?? this.id,
    carId: carId,
    category: category,
    amount: amount,
    date: date,
    mileage: mileage,
    note: note,
    details: details,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'car_id': carId,
    'category': category.name,
    'amount': amount,
    'date': encodeDate(date),
    'mileage': mileage,
    'note': note,
    'details': details.isEmpty ? null : jsonEncode(details),
  };

  factory Expense.fromMap(Map<String, Object?> m) {
    final raw = m['details'] as String?;
    return Expense(
      id: m['id'] as int,
      carId: m['car_id'] as int,
      category: ExpenseCategory.fromName(m['category'] as String),
      amount: m['amount'] as int,
      date: decodeDate(m['date'] as String),
      mileage: m['mileage'] as int?,
      note: m['note'] as String?,
      details: raw == null
          ? const {}
          : (jsonDecode(raw) as Map<String, dynamic>).cast<String, Object?>(),
    );
  }
}
