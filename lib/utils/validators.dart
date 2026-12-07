import 'formatters.dart';

/// Forma maydonlarini tekshirish. Har funksiya xato matnini yoki,
/// hammasi joyida bo'lsa, `null` qaytaradi (Flutter `validator` qoidasi).
abstract final class Validators {
  static const requiredMessage = 'Majburiy maydon';

  static String? required(String? value) =>
      (value == null || value.trim().isEmpty) ? requiredMessage : null;

  static String? year(String? value, {DateTime? now}) {
    final y = int.tryParse(value?.trim() ?? '');
    if (y == null) return requiredMessage;
    final max = (now ?? DateTime.now()).year + 1;
    if (y < 1950 || y > max) return '1950 dan $max gacha';
    return null;
  }

  /// Davlat raqami: kamida 6 ta harf/raqam (bo'sh joylar hisobga olinmaydi).
  static String? plate(String? value) {
    final v = value?.replaceAll(RegExp(r'\s'), '') ?? '';
    if (v.isEmpty) return requiredMessage;
    if (!RegExp(r'^[A-Z0-9]{6,10}$').hasMatch(v)) {
      return 'Faqat lotin harflari va raqamlar, 6–10 belgi';
    }
    return null;
  }

  /// VIN ixtiyoriy, lekin kiritilsa — aniq 17 belgi, I, O, Q harflarisiz.
  static String? vin(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    if (v.length != 17) return 'VIN aniq 17 belgidan iborat (${v.length} ta)';
    if (!RegExp(r'^[A-HJ-NPR-Z0-9]{17}$').hasMatch(v)) {
      return 'VIN\'da faqat lotin harflari (I, O, Q dan tashqari) va raqamlar';
    }
    return null;
  }

  /// Dvigatel hajmi ixtiyoriy: 0.1–10 litr.
  static String? engineVolume(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final v = parseDecimal(value);
    if (v == null || v < 0.1 || v > 10) return '0.1 dan 10 litrgacha';
    return null;
  }

  /// Majburiy probeg (minglar ajratilgan matn ham qabul qilinadi).
  static String? mileage(String? value) =>
      parseGroupedInt(value ?? '') == null ? requiredMessage : null;

  /// Moy almashtirish oralig'i: 1 000 – 50 000 km.
  static String? oilInterval(String? value) {
    final v = parseGroupedInt(value ?? '');
    if (v == null) return requiredMessage;
    if (v < 1000 || v > 50000) return '1 000 dan 50 000 km gacha';
    return null;
  }

  /// Oxirgi moy almashtirilgan probeg hozirgi probegdan katta bo'lmaydi.
  static String? oilChangeMileage(String? value, int? currentMileage) {
    final v = parseGroupedInt(value ?? '');
    if (v == null) return null;
    if (currentMileage != null && v > currentMileage) {
      return 'Hozirgi probegdan (${formatKm(currentMileage)}) katta bo\'lmaydi';
    }
    return null;
  }

  /// Xarajat summasi: majburiy va noldan katta (US-1.2).
  static String? amount(String? value) {
    final v = parseGroupedInt(value ?? '');
    if (v == null) return requiredMessage;
    if (v <= 0) return 'Summa noldan katta bo\'lishi kerak';
    return null;
  }

  /// Ixtiyoriy kasr son; kiritilsa noldan katta.
  static String? positiveDecimal(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final v = parseDecimal(value);
    if (v == null || v <= 0) return 'Noldan katta son kiriting';
    return null;
  }
}
