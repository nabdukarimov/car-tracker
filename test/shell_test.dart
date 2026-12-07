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
    expect(visibleText('Xarajatlar yo\'q'), findsOneWidget);
    expect(visibleText('Hali mashina yo\'q'), findsNothing);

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

  testWidgets('«Mashina qo\'shish» tugmasi Mashinalar bo\'limiga o\'tkazadi', (
    tester,
  ) async {
    await tester.pumpWidget(CarTrackerApp(state: state));

    await tester.tap(find.widgetWithText(FilledButton, 'Mashina qo\'shish'));
    await tester.pumpAndSettle();

    expect(visibleText('Mashinalar ro\'yxati bo\'sh'), findsOneWidget);
  });
}
