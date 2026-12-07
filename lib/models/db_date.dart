/// Sanalarni bazada saqlash: faqat kun, `yyyy-MM-dd` matni ko'rinishida.
///
/// Bu format alifbo bo'yicha saralanganda ham sana tartibida turadi,
/// shuning uchun SQL'da `ORDER BY date` va `BETWEEN` to'g'ri ishlaydi.
String encodeDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

String? encodeDateOrNull(DateTime? d) => d == null ? null : encodeDate(d);

DateTime decodeDate(String s) => DateTime.parse(s);

DateTime? decodeDateOrNull(Object? s) =>
    s is String && s.isNotEmpty ? DateTime.parse(s) : null;

/// Vaqt qismini tashlab, faqat kunni qoldiradi.
DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
