import '../models/car.dart';
import '../models/expense.dart';
import '../theme/status_colors.dart';

/// Asosiy oynadagi holat ko'rsatkichlari — sof funksiyalar.
/// Ekran faqat natijani chizadi; har funksiya unit test bilan qoplangan
/// (`test/calculations_test.dart`).

/// Moy «yaqinlashmoqda» chegarasi, km.
const oilWarningKm = 1000;

/// Moy bo'yicha qizil ogohlantirish chiqadigan chegara, km (US-1.5).
const oilAlertKm = 500;

/// Hujjat (sug'urta, texosmotr) «yaqinlashmoqda» chegarasi, kun.
const documentWarningDays = 30;

/// Moy almashtirishgacha qolgan km:
/// oxirgi almashtirilgan probeg + oraliq − hozirgi probeg.
/// Manfiy — muddat o'tgan. Elektr mashinada yoki ma'lumot kiritilmagan
/// bo'lsa `null`.
int? oilKmLeft(Car car) {
  final last = car.oilChangeMileage;
  if (!car.fuelType.hasEngineOil || last == null) return null;
  return last + car.oilChangeInterval - car.mileage;
}

StatusLevel oilLevel(int? kmLeft) {
  if (kmLeft == null) return StatusLevel.unknown;
  if (kmLeft <= 0) return StatusLevel.overdue;
  if (kmLeft <= oilWarningKm) return StatusLevel.warning;
  return StatusLevel.good;
}

/// Moy bo'yicha alohida ogohlantirish kerakmi: 500 km dan kam qolgan
/// yoki muddat o'tgan.
bool needsOilAlert(int? kmLeft) => kmLeft != null && kmLeft < oilAlertKm;

/// [until] sanasigacha qolgan to'liq kunlar. Bugun tugasa 0, o'tgan
/// bo'lsa manfiy, sana kiritilmagan bo'lsa `null`.
int? daysLeft(DateTime? until, DateTime today) {
  if (until == null) return null;
  // UTC — yozgi/qishki vaqt o'tishida kun 23 yoki 25 soat bo'lib qolmasin.
  final a = DateTime.utc(today.year, today.month, today.day);
  final b = DateTime.utc(until.year, until.month, until.day);
  return b.difference(a).inDays;
}

StatusLevel documentLevel(int? days) {
  if (days == null) return StatusLevel.unknown;
  if (days < 0) return StatusLevel.overdue;
  if (days <= documentWarningDays) return StatusLevel.warning;
  return StatusLevel.good;
}

/// «12 kun qoldi», «Bugun tugaydi», «3 kun o'tdi».
String describeDaysLeft(int days) {
  if (days == 0) return 'Bugun tugaydi';
  if (days > 0) return '$days kun qoldi';
  return '${-days} kun o\'tdi';
}

/// [from] dan [today] gacha to'liq oylar soni (kun hisobga olinadi:
/// 15-yanvardan 14-fevralgacha — 0 oy).
int fullMonthsBetween(DateTime from, DateTime today) {
  var months = (today.year - from.year) * 12 + today.month - from.month;
  if (today.day < from.day) months--;
  return months < 0 ? 0 : months;
}

/// Balon qo'yilganiga qancha bo'lgani: «2 kun», «5 oy», «1 yil 3 oy».
String describeAge(DateTime from, DateTime today) {
  final months = fullMonthsBetween(from, today);
  if (months == 0) {
    final days = daysLeft(today, from) ?? 0;
    return days <= 0 ? 'Bugun' : '$days kun';
  }
  final years = months ~/ 12;
  final rest = months % 12;
  if (years == 0) return '$rest oy';
  return rest == 0 ? '$years yil' : '$years yil $rest oy';
}

/// Joriy kalendar oyidagi xarajatlar yig'indisi (US-1.4).
int monthTotal(Iterable<Expense> expenses, DateTime now) => expenses
    .where((e) => e.date.year == now.year && e.date.month == now.month)
    .fold(0, (sum, e) => sum + e.amount);
