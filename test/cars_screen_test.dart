import 'package:car_tracker/main.dart';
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

  /// Ilovani ochib, Mashinalar bo'limiga o'tadi.
  Future<void> openCarsTab(WidgetTester tester) async {
    // Telefon o'lchami: forma uzun, test ekrani katta bo'lsin.
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(CarTrackerApp(state: state));
    await tester.tap(find.byKey(const ValueKey('nav-3')));
    await tester.pumpAndSettle();
  }

  Future<void> enter(WidgetTester tester, String key, String text) async {
    final field = find.byKey(ValueKey(key));
    await tester.ensureVisible(field);
    await tester.enterText(field, text);
  }

  /// Saqlash: bazaga yozish haqiqiy async bo'lgani uchun runAsync ichida.
  Future<void> save(WidgetTester tester) async {
    await tester.runAsync(() async {
      await tester.tap(find.byKey(const ValueKey('save')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
  }

  testWidgets('majburiy maydonlar bo\'sh bo\'lsa mashina saqlanmaydi', (
    tester,
  ) async {
    await openCarsTab(tester);
    await tester.tap(find.text('Mashina qo\'shish'));
    await tester.pumpAndSettle();

    await save(tester);

    expect(find.text('Majburiy maydon'), findsWidgets);
    expect(state.cars, isEmpty);
  });

  testWidgets('to\'ldirilgan forma mashinani qo\'shadi va tanlaydi', (
    tester,
  ) async {
    await openCarsTab(tester);
    await tester.tap(find.text('Mashina qo\'shish'));
    await tester.pumpAndSettle();

    await enter(tester, 'brand', 'Chevrolet');
    await enter(tester, 'model', 'Cobalt');
    await enter(tester, 'year', '2021');
    await enter(tester, 'plate', '01a123bc');
    await enter(tester, 'mileage', '85000');
    await save(tester);

    final car = state.selectedCar!;
    expect(car.title, 'Chevrolet Cobalt');
    expect(car.plateNumber, '01A123BC'); // katta harfga o'tgan
    expect(car.mileage, 85000);
    expect(car.oilChangeInterval, 8000); // standart qiymat
    expect(car.oilChangeMileage, 85000); // bo'sh → hozirgi probeg
    // Ro'yxatga qaytdik va karta ko'rinmoqda.
    expect(find.text('Chevrolet Cobalt'), findsWidgets);
  });

  testWidgets('elektr mashinada motor moyi bo\'limi yashiriladi', (
    tester,
  ) async {
    await openCarsTab(tester);
    await tester.tap(find.text('Mashina qo\'shish'));
    await tester.pumpAndSettle();

    expect(find.text('Motor moyi'), findsOneWidget);
    expect(find.byKey(const ValueKey('engine')), findsOneWidget);

    final electric = find.byKey(ValueKey('fuel-${FuelType.electric.name}'));
    await tester.ensureVisible(electric);
    await tester.tap(electric);
    await tester.pumpAndSettle();

    expect(find.text('Motor moyi'), findsNothing);
    expect(find.byKey(const ValueKey('engine')), findsNothing);
  });

  testWidgets('kartani bosish mashinani tanlaydi, menyu orqali o\'chiriladi', (
    tester,
  ) async {
    late int firstId;
    await tester.runAsync(() async {
      firstId = (await state.addCar(sampleCar())).id!;
      await state.addCar(sampleCar(brand: 'BYD', model: 'Song'));
    });
    await openCarsTab(tester);
    expect(state.selectedCar?.title, 'BYD Song');

    // Tanlash.
    await tester.runAsync(() async {
      await tester.tap(find.byKey(ValueKey('car-$firstId')));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(state.selectedCar?.id, firstId);

    // O'chirish: menyu → O'chirish → tasdiq.
    await tester.tap(find.byKey(ValueKey('car-menu-$firstId')));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('O\'chirish').last);
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();
    expect(find.text('Chevrolet Cobalt o\'chirilsinmi?'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(FilledButton, 'O\'chirish'));
      await Future<void>.delayed(const Duration(milliseconds: 50));
    });
    await tester.pumpAndSettle();

    expect(state.cars.map((c) => c.title), ['BYD Song']);
    expect(state.selectedCar?.title, 'BYD Song');
  });
}
