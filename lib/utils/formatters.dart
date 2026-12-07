import 'package:intl/intl.dart';

/// Raqam va sanalarni interfeysda ko'rsatish formatlari.

final _grouped = NumberFormat('#,##0', 'en_US');

/// Raqam ichida uzilmaydigan ingichka bo'sh joy (U+202F): «85 000» ikki
/// qatorga bo'linib ketmaydi.
const _thinSpace = '\u202F';

/// 85000 → «85 000». Minglar oddiy bo'sh joy bilan ajratiladi.
String formatNumber(num value) =>
    _grouped.format(value).replaceAll(',', _thinSpace);

/// 85000 → «85 000 km».
String formatKm(int km) => '${formatNumber(km)} km';

/// 1250000 → «1 250 000 so'm».
String formatSum(int sum) => '${formatNumber(sum)} so\'m';

/// 2026-12-07 → «07.12.2026».
String formatDate(DateTime d) => DateFormat('dd.MM.yyyy').format(d);

/// Matndagi barcha raqam bo'lmagan belgilarni olib, songa aylantiradi:
/// «85 000» → 85000. Bo'sh bo'lsa `null`.
int? parseGroupedInt(String text) {
  final digits = text.replaceAll(RegExp(r'[^0-9]'), '');
  return digits.isEmpty ? null : int.parse(digits);
}

/// «1,6» yoki «1.6» → 1.6. Noto'g'ri bo'lsa `null`.
double? parseDecimal(String text) =>
    double.tryParse(text.trim().replaceAll(',', '.'));
