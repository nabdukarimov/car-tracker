import 'package:car_tracker/main.dart';
import 'package:car_tracker/models/car.dart';
import 'package:car_tracker/models/expense.dart';
import 'package:car_tracker/models/expense_category.dart';
import 'package:car_tracker/models/fuel_type.dart';
import 'package:car_tracker/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

void main() {
  late AppState state;

  setUpAll(initTestDatabase);
  setUp(() async => state = await AppState.load(await openMemoryDatabase()));
  tearDown(() => state.dispose());

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  Car car({
    int mileage = 85000,
    FuelType fuel = FuelType.petrol,
    DateTime? insurance,
    DateTime? tires,
  }) => Car(
    brand: 'Chevrolet',
    model: 'Cobalt',
    year: 2021,
    plateNumber: '01A123BC',
    fuelType: fuel,
    mileage: mileage,
    oilChangeMileage: fuel.hasEngineOil ? 80000 : null,
    insuranceUntil: insurance,
    tiresInstalledDate: tires,
  );

  Future<Car> openHome(WidgetTester tester, Car c) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final saved = await tester.runAsync(() => state.addCar(c));
    await tester.pumpWidget(CarTrackerApp(state: state));
    await tester.pumpAndSettle();
    return saved!;
  }

  Finder inTile(String key, String text) =>
      find.descendant(of: find.byKey(ValueKey(key)), matching: find.text(text));

  testWidgets('holat ko\'rsatkichlari qo\'lda hisoblanganga mos', (
    tester,
  ) async {
    await openHome(
      tester,
      car(
        insurance: today.add(const Duration(days: 10)),
        tires: DateTime(now.year - 1, now.month, now.day),
      ),
    );

    expect(inTile('status-mileage', '85 000 km'), findsOneWidget);
    // 80 000 + 8 000 − 85 000 = 3 000 km.
    expect(inTile('status-oil', '3 000 km'), findsOneWidget);
    expect(inTile('status-oil', 'Yaxshi'), findsOneWidget);
    expect(inTile('status-insurance', '10 kun qoldi'), findsOneWidget);
    expect(inTile('status-insurance', 'Yaqinlashmoqda'), findsOneWidget);
    expect(inTile('status-inspection', 'Kiritilmagan'), findsOneWidget);
    expect(inTile('status-tires', '1 yil'), findsOneWidget);
    expect(find.byKey(const ValueKey('oil-alert')), findsNothing);
  });

  testWidgets('shu oydagi jami yangi xarajatdan keyin darhol yangilanadi', (
    tester,
  ) async {
    final c = await openHome(tester, car());
    String total() =>
        tester.widget<Text>(find.byKey(const ValueKey('month-total'))).data!;
    expect(total(), '0 so\'m');

    await tester.runAsync(() async {
      await state.addExpense(
        Expense(
          carId: c.id!,
          category: ExpenseCategory.wash,
          amount: 50000,
          date: today,
        ),
      );
      // O'tgan oy hisobga kirmaydi.
      await state.addExpense(
        Expense(
          carId: c.id!,
          category: ExpenseCategory.repair,
          amount: 700000,
          date: DateTime(now.year, now.month - 1, 10),
        ),
      );
    });
    await tester.pumpAndSettle();
    expect(total(), '50 000 so\'m');
  });

  testWidgets('moyga 500 km dan kam qolsa ogohlantirish chiqadi (US-1.5)', (
    tester,
  ) async {
    final c = await openHome(tester, car(mileage: 87700));
    expect(find.byKey(const ValueKey('oil-alert')), findsOneWidget);
    expect(find.text('Atigi 300 km qoldi.'), findsOneWidget);
    expect(inTile('status-oil', 'Yaqinlashmoqda'), findsOneWidget);

    // Moy almashtirilgach ogohlantirish yo'qoladi.
    await tester.runAsync(
      () => state.addExpense(
        Expense(
          carId: c.id!,
          category: ExpenseCategory.oil,
          amount: 350000,
          date: today,
          mileage: 87700,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('oil-alert')), findsNothing);
    expect(inTile('status-oil', '8 000 km'), findsOneWidget);
  });

  testWidgets('muddati o\'tgan moy qizil va matn bilan', (tester) async {
    await openHome(tester, car(mileage: 89000));
    expect(find.text('Moy almashtirish muddati o\'tdi'), findsOneWidget);
    expect(inTile('status-oil', '1 000 km o\'tdi'), findsOneWidget);
    expect(inTile('status-oil', 'Muddati o\'tgan'), findsOneWidget);
  });

  testWidgets('elektr mashinada moy ko\'rsatkichi yo\'q', (tester) async {
    await openHome(tester, car(fuel: FuelType.electric));
    expect(find.byKey(const ValueKey('status-oil')), findsNothing);
    expect(find.byKey(const ValueKey('status-insurance')), findsOneWidget);
  });

  testWidgets('kiritilmagan ko\'rsatkich bosilsa mashina formasi ochiladi', (
    tester,
  ) async {
    await openHome(tester, car());
    await tester.tap(find.byKey(const ValueKey('status-inspection')));
    await tester.pumpAndSettle();
    expect(find.text('Tahrirlash'), findsOneWidget);
  });

  testWidgets('tor ekran va katta shriftda toshib chiqmaydi', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.runAsync(
      () => state.addCar(
        car(mileage: 87700, insurance: today, tires: DateTime(2024, 9, 1)),
      ),
    );
    await tester.pumpWidget(CarTrackerApp(state: state));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
