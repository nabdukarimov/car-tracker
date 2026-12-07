import 'package:car_tracker/main.dart';
import 'package:car_tracker/models/expense.dart';
import 'package:car_tracker/models/expense_category.dart';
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
  final thisMonth = DateTime(now.year, now.month, 1);
  final lastMonth = DateTime(now.year, now.month - 1, 15);
  final lastYear = DateTime(now.year - 1, 6, 1);

  /// Mashina, berilgan xarajatlar va Statistika bo'limi.
  Future<void> openStats(
    WidgetTester tester,
    List<(ExpenseCategory, int, DateTime)> expenses, {
    Size size = const Size(1206, 2622),
    double ratio = 3,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = ratio;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      final car = await state.addCar(sampleCar());
      for (final (c, sum, d) in expenses) {
        await state.addExpense(
          Expense(carId: car.id!, category: c, amount: sum, date: d),
        );
      }
    });
    await tester.pumpWidget(CarTrackerApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.pie_chart_outline_rounded));
    await tester.pumpAndSettle();
  }

  final sample = [
    (ExpenseCategory.fuel, 200000, thisMonth),
    (ExpenseCategory.wash, 50000, thisMonth),
    (ExpenseCategory.repair, 700000, lastMonth),
    (ExpenseCategory.fuel, 150000, lastYear),
  ];

  String textOf(WidgetTester tester, String key) =>
      tester.widget<Text>(find.byKey(ValueKey(key))).data!;

  Finder inShare(ExpenseCategory c, String text) => find.descendant(
    of: find.byKey(ValueKey('share-${c.name}')),
    matching: find.text(text),
  );

  testWidgets('xarajat yo\'q bo\'lsa bo\'sh holat', (tester) async {
    await openStats(tester, const []);
    expect(find.text('Statistika uchun ma\'lumot yo\'q'), findsOneWidget);

    // Amal tugmasi Asosiy oynadagi kategoriyalar to'riga olib boradi.
    await tester.tap(find.text('Xarajat qo\'shish'));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('category-fuel')), findsOneWidget);
  });

  testWidgets('shu oy: jami, soni va kategoriya ulushlari', (tester) async {
    await openStats(tester, sample);

    expect(textOf(tester, 'stats-total'), '250 000 so\'m');
    expect(textOf(tester, 'stats-count'), '2 ta xarajat');
    expect(inShare(ExpenseCategory.fuel, '80 %'), findsOneWidget);
    expect(inShare(ExpenseCategory.wash, '20 %'), findsOneWidget);
    expect(find.byKey(const ValueKey('share-repair')), findsNothing);
  });

  testWidgets('davr almashtirilsa jami Xarajatlar bo\'limi bilan mos', (
    tester,
  ) async {
    await openStats(tester, sample);

    await tester.tap(find.byKey(const ValueKey('stats-period-all')));
    await tester.pumpAndSettle();
    final statsTotal = textOf(tester, 'stats-total');
    expect(statsTotal, '1 100 000 so\'m');
    expect(textOf(tester, 'stats-count'), '4 ta xarajat');
    expect(inShare(ExpenseCategory.fuel, '2 ta'), findsOneWidget);

    // Xarajatlar bo'limida «Hammasi» jami ham xuddi shu.
    await tester.tap(find.byIcon(Icons.receipt_long_outlined));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'expenses-total'), statsTotal);
  });

  testWidgets('tanlangan davrda xarajat bo\'lmasa — izoh, diagramma bor', (
    tester,
  ) async {
    await openStats(tester, [(ExpenseCategory.oil, 350000, lastYear)]);
    expect(find.text('Bu davrda xarajat yo\'q'), findsOneWidget);
    expect(find.text('Oxirgi 6 oy'), findsOneWidget);
  });

  testWidgets('tor ekran va katta shriftda toshib chiqmaydi', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openStats(tester, sample, size: const Size(320, 640), ratio: 1);
    expect(tester.takeException(), isNull);
  });
}
