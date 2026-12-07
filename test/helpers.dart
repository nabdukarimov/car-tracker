import 'package:car_tracker/data/app_database.dart';
import 'package:car_tracker/models/car.dart';
import 'package:car_tracker/models/fuel_type.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Testlar uchun kompyuterda ishlaydigan SQLite (telefon kerak emas).
void initTestDatabase() => sqfliteFfiInit();

/// Har chaqiruvda yangi, bo'sh, xotiradagi baza.
Future<AppDatabase> openMemoryDatabase() => AppDatabase.open(
  factory: databaseFactoryFfiNoIsolate,
  path: inMemoryDatabasePath,
);

/// Fayldagi baza — «ilovani yopib qayta ochish»ni sinash uchun.
Future<AppDatabase> openFileDatabase(String path) =>
    AppDatabase.open(factory: databaseFactoryFfiNoIsolate, path: path);

Car sampleCar({
  String brand = 'Chevrolet',
  String model = 'Cobalt',
  FuelType fuel = FuelType.petrol,
  int mileage = 85000,
}) => Car(
  brand: brand,
  model: model,
  year: 2021,
  plateNumber: '01A123BC',
  fuelType: fuel,
  mileage: mileage,
);
