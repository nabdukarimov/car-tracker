/// Mashina yoqilg'i turi.
///
/// `name` bazada saqlanadi — enum qiymatlari nomini o'zgartirish
/// eski yozuvlarni buzadi.
enum FuelType {
  petrol('Benzin', 'litr'),
  diesel('Dizel', 'litr'),
  electric('Elektr', 'kVt·soat'),
  hybrid('Gibrid', 'litr'),
  methane('Metan', 'm³'),
  propane('Propan', 'litr');

  const FuelType(this.label, this.unit);

  /// Interfeysda ko'rsatiladigan nom.
  final String label;

  /// Yoqilg'i xarajatidagi miqdor birligi.
  final String unit;

  /// Elektr mashinada motor moyi va dvigatel hajmi bo'lmaydi.
  bool get hasEngineOil => this != FuelType.electric;

  static FuelType fromName(String name) =>
      values.firstWhere((e) => e.name == name, orElse: () => petrol);
}
