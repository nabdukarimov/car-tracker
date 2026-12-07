import 'package:car_tracker/main.dart';
import 'package:car_tracker/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers.dart';

Finder navItem(int i) => find.byKey(ValueKey('nav-$i'));

/// Faqat hozir ko'rinib turgan (Offstage bo'lmagan) matnni qidiradi.
Finder visibleText(String text) => find.text(text, skipOffstage: true);

void main() {
  late AppState state;

  setUpAll(initTestDatabase);
  setUp(() async => state = await AppState.load(await openMemoryDatabase()));
  tearDown(() => state.dispose());

  testWidgets('pastki menyu 4 bo\'lim orasida almashtiradi', (tester) async {
    await tester.pumpWidget(CarTrackerApp(state: state));

    expect(visibleText('Hali mashina yo\'q'), findsOneWidget);

    await tester.tap(navItem(1));
    await tester.pumpAndSettle();
    // Mashina yo'q — Xarajatlar bo'limi ham avval mashina qo'shishni so'raydi.
    expect(
      visibleText(
        'Xarajatlar mashinaga bog\'lanadi — avval mashina qo\'shing.',
      ),
      findsOneWidget,
    );

    await tester.tap(navItem(2));
    await tester.pumpAndSettle();
    expect(visibleText('Statistika uchun ma\'lumot yo\'q'), findsOneWidget);

    await tester.tap(navItem(3));
    await tester.pumpAndSettle();
    expect(visibleText('Mashinalar ro\'yxati bo\'sh'), findsOneWidget);
  });

  testWidgets('faqat tanlangan bandda nomi ko\'rinadi', (tester) async {
    await tester.pumpWidget(CarTrackerApp(state: state));

    Finder labelIn(int i, String label) =>
        find.descendant(of: navItem(i), matching: find.text(label));

    expect(labelIn(0, 'Asosiy'), findsOneWidget);
    expect(labelIn(1, 'Xarajatlar'), findsNothing);

    await tester.tap(navItem(1));
    await tester.pumpAndSettle();

    expect(labelIn(0, 'Asosiy'), findsNothing);
    expect(labelIn(1, 'Xarajatlar'), findsOneWidget);
  });

  testWidgets('«Mashina qo\'shish» tugmasi formani ochadi', (tester) async {
    await tester.pumpWidget(CarTrackerApp(state: state));

    await tester.tap(find.widgetWithText(FilledButton, 'Mashina qo\'shish'));
    await tester.pumpAndSettle();

    expect(find.text('Yangi mashina'), findsOneWidget);
  });

  testWidgets('tor ekran va katta shriftda menyu sig\'adi', (tester) async {
    tester.view.physicalSize = const Size(320 * 3, 640 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(CarTrackerApp(state: state));
    for (var i = 0; i < 4; i++) {
      await tester.tap(navItem(i));
      await tester.pumpAndSettle();
      // Sig'may qolsa Flutter xato tashlaydi va test yiqiladi.
      expect(tester.takeException(), isNull);
    }
  });
}
