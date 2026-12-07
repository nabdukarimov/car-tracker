import 'db_date.dart';
import 'fuel_type.dart';

/// Ro'yxatdan o'tgan mashina va uning joriy holati.
class Car {
  const Car({
    this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.plateNumber,
    this.color,
    this.engineVolume,
    this.vin,
    required this.fuelType,
    required this.mileage,
    this.oilChangeMileage,
    this.oilChangeDate,
    this.oilChangeInterval = defaultOilInterval,
    this.tiresInstalledDate,
    this.insuranceUntil,
    this.inspectionUntil,
  });

  static const int defaultOilInterval = 8000;

  /// Bazadagi identifikator; hali saqlanmagan mashinada `null`.
  final int? id;

  // Asosiy ma'lumotlar
  final String brand;
  final String model;
  final int year;
  final String plateNumber;
  final String? color;

  /// Dvigatel hajmi, litr (masalan 1.5).
  final double? engineVolume;
  final String? vin;

  final FuelType fuelType;

  /// Hozirgi probeg, km.
  final int mileage;

  // Motor moyi
  /// Oxirgi marta moy almashtirilgandagi probeg, km.
  final int? oilChangeMileage;
  final DateTime? oilChangeDate;

  /// Necha km da bir moy almashtiriladi.
  final int oilChangeInterval;

  // Balonlar
  final DateTime? tiresInstalledDate;

  // Hujjatlar (tugash sanalari)
  final DateTime? insuranceUntil;
  final DateTime? inspectionUntil;

  /// Ro'yxat va kartalarda ko'rinadigan nom: «Chevrolet Cobalt».
  String get title => '$brand $model';

  Car copyWith({
    int? id,
    int? mileage,
    int? oilChangeMileage,
    DateTime? oilChangeDate,
    DateTime? tiresInstalledDate,
    DateTime? insuranceUntil,
    DateTime? inspectionUntil,
  }) => Car(
    id: id ?? this.id,
    brand: brand,
    model: model,
    year: year,
    plateNumber: plateNumber,
    color: color,
    engineVolume: engineVolume,
    vin: vin,
    fuelType: fuelType,
    mileage: mileage ?? this.mileage,
    oilChangeMileage: oilChangeMileage ?? this.oilChangeMileage,
    oilChangeDate: oilChangeDate ?? this.oilChangeDate,
    oilChangeInterval: oilChangeInterval,
    tiresInstalledDate: tiresInstalledDate ?? this.tiresInstalledDate,
    insuranceUntil: insuranceUntil ?? this.insuranceUntil,
    inspectionUntil: inspectionUntil ?? this.inspectionUntil,
  );

  Map<String, Object?> toMap() => {
    if (id != null) 'id': id,
    'brand': brand,
    'model': model,
    'year': year,
    'plate_number': plateNumber,
    'color': color,
    'engine_volume': engineVolume,
    'vin': vin,
    'fuel_type': fuelType.name,
    'mileage': mileage,
    'oil_change_mileage': oilChangeMileage,
    'oil_change_date': encodeDateOrNull(oilChangeDate),
    'oil_change_interval': oilChangeInterval,
    'tires_installed_date': encodeDateOrNull(tiresInstalledDate),
    'insurance_until': encodeDateOrNull(insuranceUntil),
    'inspection_until': encodeDateOrNull(inspectionUntil),
  };

  factory Car.fromMap(Map<String, Object?> m) => Car(
    id: m['id'] as int,
    brand: m['brand'] as String,
    model: m['model'] as String,
    year: m['year'] as int,
    plateNumber: m['plate_number'] as String,
    color: m['color'] as String?,
    engineVolume: (m['engine_volume'] as num?)?.toDouble(),
    vin: m['vin'] as String?,
    fuelType: FuelType.fromName(m['fuel_type'] as String),
    mileage: m['mileage'] as int,
    oilChangeMileage: m['oil_change_mileage'] as int?,
    oilChangeDate: decodeDateOrNull(m['oil_change_date']),
    oilChangeInterval: m['oil_change_interval'] as int,
    tiresInstalledDate: decodeDateOrNull(m['tires_installed_date']),
    insuranceUntil: decodeDateOrNull(m['insurance_until']),
    inspectionUntil: decodeDateOrNull(m['inspection_until']),
  );
}
