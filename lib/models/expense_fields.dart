import 'expense_category.dart';
import 'fuel_type.dart';

/// Kategoriyaga xos maydon turi — forma shunga qarab mos vidjet quradi.
enum DetailKind {
  /// Erkin matn.
  text,

  /// Butun son (minglar ajratiladi).
  integer,

  /// Kasr son (vergul yoki nuqta bilan).
  decimal,

  /// Bir nechta variantdan bittasini tanlash.
  choice,

  /// Ha / yo'q belgisi.
  flag,

  /// Sana (kelajak sana ham bo'lishi mumkin — masalan sug'urta tugashi).
  date,
}

/// Xarajat formasidagi bitta qo'shimcha maydon tavsifi.
///
/// 14 ta kategoriya uchun 14 ta alohida ekran yozilmaydi: har kategoriya
/// o'z maydonlari ro'yxatini beradi, bitta forma ularni chizadi.
/// Qiymat `Expense.details[key]`da saqlanadi.
class DetailField {
  const DetailField(
    this.key,
    this.label,
    this.kind, {
    this.required = false,
    this.options = const [],
    this.hint,
    this.suffix,
    this.helper,
  });

  /// `details` ichidagi kalit. Bazada saqlanadi — o'zgartirmang.
  final String key;
  final String label;
  final DetailKind kind;
  final bool required;

  /// [DetailKind.choice] uchun variantlar (shu matn saqlanadi).
  final List<String> options;
  final String? hint;
  final String? suffix;
  final String? helper;
}

/// `details` kalitlari — boshqa joylarda (mashina holatini yangilash,
/// yoqilg'i summasi) shu nomlar orqali o'qiladi.
abstract final class DetailKeys {
  static const quantity = 'quantity';
  static const unitPrice = 'unitPrice';
  static const newTires = 'newTires';
  static const insuranceUntil = 'until';
  static const inspectionNext = 'nextDate';
}

extension ExpenseCategoryFields on ExpenseCategory {
  /// Kategoriyaning qo'shimcha maydonlari. Yoqilg'i birligi mashinaning
  /// yoqilg'i turiga bog'liq (litr / m³ / kVt·soat).
  List<DetailField> fields(FuelType fuel) => switch (this) {
    ExpenseCategory.fuel => [
      DetailField(
        DetailKeys.quantity,
        'Miqdori',
        DetailKind.decimal,
        hint: '40',
        suffix: fuel.unit,
      ),
      DetailField(
        DetailKeys.unitPrice,
        'Narxi (1 ${fuel.unit})',
        DetailKind.integer,
        hint: '12 500',
        suffix: 'so\'m',
        helper: 'Ikkalasi kiritilsa summa o\'zi hisoblanadi',
      ),
    ],
    ExpenseCategory.oil => const [
      DetailField('oilName', 'Moy nomi', DetailKind.text, hint: 'Mobil 5W-30'),
      DetailField(
        'filterChanged',
        'Moy filtri ham almashtirildi',
        DetailKind.flag,
      ),
    ],
    ExpenseCategory.tires => const [
      DetailField(
        'season',
        'Mavsumi',
        DetailKind.choice,
        options: ['Yozgi', 'Qishki', 'Universal'],
      ),
      DetailField(
        'count',
        'Soni',
        DetailKind.integer,
        hint: '4',
        suffix: 'dona',
      ),
      DetailField(
        'brandSize',
        'Marka / o\'lcham',
        DetailKind.text,
        hint: 'Michelin 205/55 R16',
      ),
      DetailField(
        DetailKeys.newTires,
        'Yangi balon qo\'yildi',
        DetailKind.flag,
        helper: 'Mashinaning balon sanasi shu kunga yangilanadi',
      ),
    ],
    ExpenseCategory.repair => const [
      DetailField(
        'work',
        'Bajarilgan ish',
        DetailKind.text,
        required: true,
        hint: 'Tormoz kolodkasi almashtirildi',
      ),
      DetailField('shop', 'Ustaxona', DetailKind.text),
    ],
    ExpenseCategory.parts => const [
      DetailField(
        'partName',
        'Qism nomi',
        DetailKind.text,
        required: true,
        hint: 'Havo filtri',
      ),
      DetailField(
        'count',
        'Soni',
        DetailKind.integer,
        hint: '1',
        suffix: 'dona',
      ),
    ],
    ExpenseCategory.wash => const [
      DetailField(
        'washType',
        'Turi',
        DetailKind.choice,
        options: ['Tashqi', 'Ichki', 'Kompleks'],
      ),
    ],
    ExpenseCategory.insurance => const [
      DetailField(
        'insuranceType',
        'Turi',
        DetailKind.choice,
        options: ['OSAGO', 'KASKO'],
      ),
      DetailField(
        DetailKeys.insuranceUntil,
        'Sug\'urta tugash sanasi',
        DetailKind.date,
        required: true,
      ),
    ],
    ExpenseCategory.inspection => const [
      DetailField(
        DetailKeys.inspectionNext,
        'Keyingi texosmotr sanasi',
        DetailKind.date,
        required: true,
      ),
    ],
    ExpenseCategory.fine => const [
      DetailField(
        'reason',
        'Sababi',
        DetailKind.text,
        hint: 'Tezlik oshirildi',
      ),
    ],
    ExpenseCategory.parking => const [
      DetailField('place', 'Joyi', DetailKind.text),
    ],
    ExpenseCategory.tax => const [
      DetailField(
        'period',
        'Turi yoki davri',
        DetailKind.text,
        hint: '2026 yil',
      ),
    ],
    ExpenseCategory.battery => const [
      DetailField('brand', 'Marka', DetailKind.text),
      DetailField(
        'capacity',
        'Sig\'imi',
        DetailKind.integer,
        hint: '60',
        suffix: 'A·soat',
      ),
    ],
    ExpenseCategory.accessory => const [
      DetailField(
        'name',
        'Nomi',
        DetailKind.text,
        required: true,
        hint: 'Videoregistrator',
      ),
    ],
    ExpenseCategory.other => const [
      DetailField('name', 'Nomi', DetailKind.text, required: true),
    ],
  };

  /// Moyda probeg majburiy: moy almashtirishgacha qolgan km shundan
  /// hisoblanadi.
  bool get requiresMileage => this == ExpenseCategory.oil;

  /// Saqlanganda mashina ma'lumotiga ta'siri (formada izoh sifatida).
  String? carEffect(FuelType fuel) => switch (this) {
    ExpenseCategory.oil when fuel.hasEngineOil =>
      'Mashinaning oxirgi moy almashtirish probegi va sanasi yangilanadi',
    ExpenseCategory.tires => 'Belgi qo\'yilsa balon sanasi yangilanadi',
    ExpenseCategory.insurance => 'Mashinaning sug\'urta muddati yangilanadi',
    ExpenseCategory.inspection => 'Mashinaning texosmotr muddati yangilanadi',
    _ => null,
  };
}
