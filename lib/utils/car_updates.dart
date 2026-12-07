import '../models/car.dart';
import '../models/db_date.dart';
import '../models/expense.dart';
import '../models/expense_category.dart';
import '../models/expense_fields.dart';

/// Xarajat saqlanganda mashina ma'lumotini yangilash qoidalari.
///
/// Sof funksiya: bazaga tegmaydi, faqat yangi [Car] qaytaradi. O'zgarish
/// bo'lmasa — aynan o'sha [car] obyekti qaytadi (`identical` bilan
/// tekshirish mumkin).
///
/// Qoidalar faqat «oldinga» ishlaydi: eski sanali xarajat kiritilsa,
/// mashinadagi yangiroq ma'lumot orqaga qaytmaydi.
Car applyExpense(Car car, Expense e) {
  var mileage = car.mileage;
  var oilMileage = car.oilChangeMileage;
  var oilDate = car.oilChangeDate;
  var tiresDate = car.tiresInstalledDate;
  var insurance = car.insuranceUntil;
  var inspection = car.inspectionUntil;

  // Probeg: xarajatdagi probeg kattaroq bo'lsa — mashina shuncha yurgan.
  final km = e.mileage;
  if (km != null && km > mileage) mileage = km;

  switch (e.category) {
    case ExpenseCategory.oil when car.fuelType.hasEngineOil && km != null:
      if (oilMileage == null || km >= oilMileage) {
        oilMileage = km;
        oilDate = e.date;
      }
    case ExpenseCategory.tires when e.details[DetailKeys.newTires] == true:
      if (tiresDate == null || !e.date.isBefore(tiresDate)) tiresDate = e.date;
    case ExpenseCategory.insurance:
      final until = decodeDateOrNull(e.details[DetailKeys.insuranceUntil]);
      if (until != null && (insurance == null || until.isAfter(insurance))) {
        insurance = until;
      }
    case ExpenseCategory.inspection:
      final next = decodeDateOrNull(e.details[DetailKeys.inspectionNext]);
      if (next != null && (inspection == null || next.isAfter(inspection))) {
        inspection = next;
      }
    default:
      break;
  }

  final changed =
      mileage != car.mileage ||
      oilMileage != car.oilChangeMileage ||
      oilDate != car.oilChangeDate ||
      tiresDate != car.tiresInstalledDate ||
      insurance != car.insuranceUntil ||
      inspection != car.inspectionUntil;
  if (!changed) return car;

  return car.copyWith(
    mileage: mileage,
    oilChangeMileage: oilMileage,
    oilChangeDate: oilDate,
    tiresInstalledDate: tiresDate,
    insuranceUntil: insurance,
    inspectionUntil: inspection,
  );
}

/// Ikki holat orasidagi farqni foydalanuvchiga tushunarli so'zlar bilan
/// qaytaradi: «probeg», «moy ma'lumoti» …
List<String> describeCarChanges(Car before, Car after) => [
  if (after.mileage != before.mileage) 'probeg',
  if (after.oilChangeMileage != before.oilChangeMileage ||
      after.oilChangeDate != before.oilChangeDate)
    'moy ma\'lumoti',
  if (after.tiresInstalledDate != before.tiresInstalledDate) 'balon sanasi',
  if (after.insuranceUntil != before.insuranceUntil) 'sug\'urta muddati',
  if (after.inspectionUntil != before.inspectionUntil) 'texosmotr muddati',
];
