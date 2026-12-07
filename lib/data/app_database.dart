import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Telefondagi SQLite bazasi: ochish va jadvallarni yaratish.
///
/// Sxema o'zgarsa `_version` oshiriladi va `_onUpgrade`ga migratsiya
/// yoziladi — eski ma'lumotlar o'chib ketmasligi uchun.
class AppDatabase {
  AppDatabase._(this.db);

  final Database db;

  static const _version = 1;
  static const fileName = 'car_tracker.db';

  /// [factory] va [path] faqat testlarda beriladi (xotiradagi baza).
  static Future<AppDatabase> open({
    DatabaseFactory? factory,
    String? path,
  }) async {
    final f = factory ?? databaseFactory;
    final dbPath = path ?? p.join(await f.getDatabasesPath(), fileName);
    final db = await f.openDatabase(
      dbPath,
      options: OpenDatabaseOptions(
        version: _version,
        // Mashina o'chirilganda uning xarajatlari ham o'chishi uchun
        // (ON DELETE CASCADE) SQLite'da bu sozlama har ochilishda kerak.
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: _onCreate,
      ),
    );
    return AppDatabase._(db);
  }

  static Future<void> _onCreate(Database db, int version) async {
    final batch = db.batch();
    batch.execute('''
      CREATE TABLE cars (
        id                   INTEGER PRIMARY KEY AUTOINCREMENT,
        brand                TEXT    NOT NULL,
        model                TEXT    NOT NULL,
        year                 INTEGER NOT NULL,
        plate_number         TEXT    NOT NULL,
        color                TEXT,
        engine_volume        REAL,
        vin                  TEXT,
        fuel_type            TEXT    NOT NULL,
        mileage              INTEGER NOT NULL CHECK (mileage >= 0),
        oil_change_mileage   INTEGER,
        oil_change_date      TEXT,
        oil_change_interval  INTEGER NOT NULL CHECK (oil_change_interval > 0),
        tires_installed_date TEXT,
        insurance_until      TEXT,
        inspection_until     TEXT
      )
    ''');
    batch.execute('''
      CREATE TABLE expenses (
        id       INTEGER PRIMARY KEY AUTOINCREMENT,
        car_id   INTEGER NOT NULL REFERENCES cars(id) ON DELETE CASCADE,
        category TEXT    NOT NULL,
        amount   INTEGER NOT NULL CHECK (amount > 0),
        date     TEXT    NOT NULL,
        mileage  INTEGER,
        note     TEXT,
        details  TEXT
      )
    ''');
    // Xarajatlar deyarli doim «shu mashina, sana bo'yicha» o'qiladi.
    batch.execute(
      'CREATE INDEX idx_expenses_car_date ON expenses(car_id, date DESC)',
    );
    // Kichik sozlamalar, masalan tanlangan mashina.
    batch.execute('''
      CREATE TABLE settings (
        key   TEXT PRIMARY KEY,
        value TEXT
      )
    ''');
    await batch.commit(noResult: true);
  }

  Future<void> close() => db.close();
}
